// Orders, appointments and tickets that customers booked on the vendor's
// shops, services and events (the customer app's app_bookings rows).
import express from 'express';
import { db } from '../config/supabase.js';
import { check, fail, handle } from '../lib/http.js';
import { cleanText, paging, requireUuid } from '../lib/validate.js';
import { requireApproved } from '../middleware/auth.js';
import { notify } from '../services/notify.js';

const router = express.Router();
router.use(['/orders', '/dashboard'], requireApproved);

// The customer's name and phone are shown so the vendor can deliver / call.
const ORDER_SELECT = 'id, reference, kind, status, quantity, scheduled_at, notes, subtotal, delivery_fee, discount, total, '
  + 'payment_method, payment_status, cancelled_at, created_at, updated_at, '
  + 'items:app_booking_items(product_id, product_name, unit_price, quantity, line_total), '
  + 'customer:app_users(full_name, phone), '
  + 'address:app_addresses(label, full_name, mobile_number, house_flat, street_area, full_address, landmark, city, postal_code, latitude, longitude), '
  + 'shop:app_shops(id, name), service:app_services(id, name), event:app_events(id, title, starts_at)';

/** Ids of everything this vendor owns (active or not, so old orders still show). */
async function ownedIds(vendorId) {
  const [shops, services, events] = await Promise.all([
    db.from('app_shops').select('id').eq('vendor_id', vendorId),
    db.from('app_services').select('id').eq('vendor_id', vendorId),
    db.from('app_events').select('id').eq('vendor_id', vendorId),
  ]);
  return {
    shops: check(shops).map((r) => r.id),
    services: check(services).map((r) => r.id),
    events: check(events).map((r) => r.id),
  };
}

/** PostgREST or() filter matching bookings on the vendor's listings, or null. */
function ownerFilter(ids) {
  const parts = [];
  if (ids.shops.length) parts.push(`shop_id.in.(${ids.shops.join(',')})`);
  if (ids.services.length) parts.push(`service_id.in.(${ids.services.join(',')})`);
  if (ids.events.length) parts.push(`event_id.in.(${ids.events.join(',')})`);
  return parts.length ? parts.join(',') : null;
}

const STATUS_GROUPS = {
  new: ['pending', 'confirmed'],
  active: ['pending', 'confirmed', 'in_progress'],
  past: ['completed', 'cancelled'],
};

router.get('/orders', handle(async (req, res) => {
  const filter = ownerFilter(await ownedIds(req.vendor.id));
  if (!filter) return res.json({ success: true, orders: [] });
  const { from, to } = paging(req);
  let query = db.from('app_bookings').select(ORDER_SELECT).or(filter)
    .order('created_at', { ascending: false }).range(from, to);
  if (['shop_order', 'service', 'event'].includes(req.query.kind)) query = query.eq('kind', req.query.kind);
  const s = String(req.query.status || '');
  if (STATUS_GROUPS[s]) query = query.in('status', STATUS_GROUPS[s]);
  else if (['pending', 'confirmed', 'in_progress', 'completed', 'cancelled'].includes(s)) query = query.eq('status', s);
  res.json({ success: true, orders: check(await query) });
}));

async function ownOrder(id, vendorId) {
  requireUuid(id, 'Order');
  const filter = ownerFilter(await ownedIds(vendorId));
  if (!filter) fail(404, 'Order not found.');
  const row = check(await db.from('app_bookings').select('*').eq('id', id).or(filter).maybeSingle());
  if (!row) fail(404, 'Order not found.');
  return row;
}

router.get('/orders/:id', handle(async (req, res) => {
  const row = await ownOrder(req.params.id, req.vendor.id);
  const order = check(await db.from('app_bookings').select(ORDER_SELECT).eq('id', row.id).single());
  res.json({ success: true, order });
}));

// Which status a vendor may move an order to, from which statuses.
const MOVES = {
  confirmed: ['pending'],
  in_progress: ['pending', 'confirmed'],
  completed: ['confirmed', 'in_progress'],
  cancelled: ['pending', 'confirmed', 'in_progress'],
};

const CUSTOMER_TEXT = {
  confirmed: (ref, name) => ['Order accepted', `${name} accepted ${ref}.`],
  in_progress: (ref, name, kind) => [
    kind === 'shop_order' ? 'Order on the way' : 'Booking in progress',
    kind === 'shop_order' ? `${name} is preparing / delivering ${ref}.` : `${name} has started ${ref}.`,
  ],
  completed: (ref, name, kind) => [
    kind === 'shop_order' ? 'Order delivered' : 'Booking completed',
    `${ref} from ${name} is complete. Thank you!`,
  ],
  cancelled: (ref, name, kind, reason) => ['Booking cancelled by seller',
    `${name} cancelled ${ref}.${reason ? ` Reason: ${reason}` : ''} Any wallet payment is refunded.`],
};

router.patch('/orders/:id/status', handle(async (req, res) => {
  const status = String(req.body?.status || '');
  if (!MOVES[status]) fail(400, 'Status must be confirmed, in_progress, completed or cancelled.');
  const reason = cleanText(req.body?.reason, 200);
  const current = await ownOrder(req.params.id, req.vendor.id);

  const patch = { status };
  if (status === 'cancelled') patch.cancelled_at = new Date().toISOString();
  // Cash orders are paid when they are completed.
  if (status === 'completed' && current.payment_method === 'cash' && current.payment_status === 'pending') {
    patch.payment_status = 'paid';
  }
  // Conditional update: only one request can make each move.
  const updated = check(await db.from('app_bookings').update(patch)
    .eq('id', current.id).in('status', MOVES[status]).select('*').maybeSingle());
  if (!updated) {
    const now = check(await db.from('app_bookings').select('status').eq('id', current.id).single());
    fail(409, `This order is ${now.status.replace('_', ' ')} and cannot be moved to ${status.replace('_', ' ')}.`);
  }

  if (status === 'cancelled') {
    if (updated.kind === 'event') {
      await db.rpc('app_release_event_seats', { p_event_id: updated.event_id, p_qty: updated.quantity });
    }
    if (updated.payment_method === 'wallet' && updated.payment_status === 'paid' && Number(updated.total) > 0) {
      const { error } = await db.rpc('app_apply_wallet_change', {
        p_user_id: updated.user_id, p_amount: Number(updated.total), p_type: 'refund',
        p_description: `Refund for ${updated.reference} (cancelled by seller)`, p_booking_id: updated.id,
      });
      if (error) console.error('vendor-cancel refund failed for', updated.reference, error.message);
      else await db.from('app_bookings').update({ payment_status: 'refunded' }).eq('id', updated.id);
    }
  }

  const [title, body] = CUSTOMER_TEXT[status](updated.reference, req.vendor.business_name, updated.kind, reason);
  await notify(updated.user_id, title, body,
    updated.kind === 'shop_order' ? 'orders' : updated.kind === 'service' ? 'services' : 'events',
    { bookingId: updated.id });

  const order = check(await db.from('app_bookings').select(ORDER_SELECT).eq('id', updated.id).single());
  res.json({ success: true, order });
}));

// Numbers for the dashboard header (today = India time).
router.get('/dashboard', handle(async (req, res) => {
  const ids = await ownedIds(req.vendor.id);
  const filter = ownerFilter(ids);
  const ist = new Date(Date.now() + 5.5 * 60 * 60 * 1000);
  const startOfDay = new Date(Date.UTC(ist.getUTCFullYear(), ist.getUTCMonth(), ist.getUTCDate()) - 5.5 * 60 * 60 * 1000).toISOString();

  let today = [], activeCount = 0;
  if (filter) {
    today = check(await db.from('app_bookings').select('status, total').or(filter).gte('created_at', startOfDay));
    const { count, error } = await db.from('app_bookings').select('id', { count: 'exact', head: true })
      .or(filter).in('status', STATUS_GROUPS.active);
    check({ data: null, error });
    activeCount = count || 0;
  }
  const productCount = ids.shops.length
    ? (await db.from('app_products').select('id', { count: 'exact', head: true }).in('shop_id', ids.shops)).count || 0
    : 0;
  const live = async (table) => {
    const { count } = await db.from(table).select('id', { count: 'exact', head: true }).eq('vendor_id', req.vendor.id).eq('is_active', true);
    return count || 0;
  };
  const [shops, services, events] = await Promise.all([live('app_shops'), live('app_services'), live('app_events')]);

  res.json({
    success: true,
    dashboard: {
      ordersToday: today.filter((o) => o.status !== 'cancelled').length,
      earnedToday: Math.round(today.filter((o) => o.status !== 'cancelled').reduce((s, o) => s + Number(o.total), 0) * 100) / 100,
      activeOrders: activeCount,
      products: productCount,
      shops, services, events,
    },
  });
}));

export default router;
