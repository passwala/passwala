// Every order, service booking and event ticket, with status changes.
import express from 'express';
import { db } from '../config/supabase.js';
import { check, fail, handle } from '../lib/http.js';
import { listed, pageOf } from '../lib/query.js';
import { cleanText, requireUuid, searchTerm } from '../lib/validate.js';
import { audit } from '../services/audit.js';
import { notify } from '../services/notify.js';

const router = express.Router();

const LIST = 'id, reference, kind, status, quantity, total, payment_method, payment_status, scheduled_at, created_at, '
  + 'customer:app_users(id, full_name, phone), shop:app_shops(id, name), service:app_services(id, name), event:app_events(id, title, starts_at)';
const DETAIL = 'id, reference, kind, status, quantity, scheduled_at, notes, subtotal, delivery_fee, discount, total, '
  + 'payment_method, payment_status, cancelled_at, created_at, updated_at, '
  + 'items:app_booking_items(product_name, unit_price, quantity, line_total), '
  + 'customer:app_users(id, full_name, phone, email), '
  + 'address:app_addresses(label, full_name, mobile_number, full_address, landmark, city, postal_code), '
  + 'shop:app_shops(id, name, phone, vendor:app_vendors(id, business_name, phone)), '
  + 'service:app_services(id, name, provider_name, provider_phone, vendor:app_vendors(id, business_name, phone)), '
  + 'event:app_events(id, title, starts_at, venue, city, vendor:app_vendors(id, business_name, phone))';
const STATUSES = ['pending', 'confirmed', 'in_progress', 'completed', 'cancelled'];

router.get('/bookings', handle(async (req, res) => {
  const p = pageOf(req);
  let q = db.from('app_bookings').select(LIST, { count: 'exact' }).order('created_at', { ascending: false });
  const s = String(req.query.status || '');
  if (s === 'open') q = q.in('status', ['pending', 'confirmed', 'in_progress']);
  else if (STATUSES.includes(s)) q = q.eq('status', s);
  if (['shop_order', 'service', 'event'].includes(req.query.kind)) q = q.eq('kind', req.query.kind);
  const term = searchTerm(req.query.q).replace(/\s/g, '').toUpperCase();
  if (term) q = q.ilike('reference', `*${term}*`);
  if (/^\d{4}-\d{2}-\d{2}$/.test(req.query.from || '')) q = q.gte('created_at', `${req.query.from}T00:00:00+05:30`);
  if (/^\d{4}-\d{2}-\d{2}$/.test(req.query.to || '')) q = q.lte('created_at', `${req.query.to}T23:59:59+05:30`);
  const out = await listed(q, p);
  res.json({ success: true, bookings: out.rows, total: out.total, page: out.page, limit: out.limit });
}));

router.get('/bookings/:id', handle(async (req, res) => {
  const id = requireUuid(req.params.id, 'Booking');
  const booking = check(await db.from('app_bookings').select(DETAIL).eq('id', id).maybeSingle());
  if (!booking) fail(404, 'Booking not found.');
  res.json({ success: true, booking });
}));

// Which status an admin may move a booking to, from which statuses.
const MOVES = {
  confirmed: ['pending'],
  in_progress: ['pending', 'confirmed'],
  completed: ['confirmed', 'in_progress'],
  cancelled: ['pending', 'confirmed', 'in_progress'],
};
const TEXT = {
  confirmed: (ref) => ['Booking confirmed', `${ref} is confirmed.`],
  in_progress: (ref, kind) => [kind === 'shop_order' ? 'Order on the way' : 'Booking in progress', `${ref} is in progress.`],
  completed: (ref, kind) => [kind === 'shop_order' ? 'Order delivered' : 'Booking completed', `${ref} is complete. Thank you!`],
  cancelled: (ref, kind, reason) => ['Booking cancelled',
    `Passwala cancelled ${ref}.${reason ? ` Reason: ${reason}` : ''} Any wallet payment is refunded.`],
};

router.patch('/bookings/:id/status', handle(async (req, res) => {
  const id = requireUuid(req.params.id, 'Booking');
  const status = String(req.body?.status || '');
  if (!MOVES[status]) fail(400, 'Status must be confirmed, in_progress, completed or cancelled.');
  const reason = cleanText(req.body?.reason, 200);
  const current = check(await db.from('app_bookings').select('*').eq('id', id).maybeSingle());
  if (!current) fail(404, 'Booking not found.');

  const patch = { status };
  if (status === 'cancelled') patch.cancelled_at = new Date().toISOString();
  if (status === 'completed' && current.payment_method === 'cash' && current.payment_status === 'pending') {
    patch.payment_status = 'paid';
  }
  // Conditional update: only one request can make each move.
  const updated = check(await db.from('app_bookings').update(patch)
    .eq('id', id).in('status', MOVES[status]).select('*').maybeSingle());
  if (!updated) fail(409, `This booking is ${current.status.replace('_', ' ')} and cannot be moved to ${status.replace('_', ' ')}.`);

  let refunded = false;
  if (status === 'cancelled') {
    if (updated.kind === 'event' && updated.event_id) {
      await db.rpc('app_release_event_seats', { p_event_id: updated.event_id, p_qty: updated.quantity });
    }
    if (updated.payment_method === 'wallet' && updated.payment_status === 'paid' && Number(updated.total) > 0) {
      const { error } = await db.rpc('app_apply_wallet_change', {
        p_user_id: updated.user_id, p_amount: Number(updated.total), p_type: 'refund',
        p_description: `Refund for ${updated.reference} (cancelled by Passwala)`, p_booking_id: updated.id,
      });
      if (error) console.error('admin-cancel refund failed for', updated.reference, error.message);
      else {
        refunded = true;
        await db.from('app_bookings').update({ payment_status: 'refunded' }).eq('id', updated.id);
      }
    }
  }
  const [title, body] = TEXT[status](updated.reference, updated.kind, reason);
  await notify(updated.user_id, title, body,
    updated.kind === 'shop_order' ? 'orders' : updated.kind === 'service' ? 'services' : 'events',
    { bookingId: updated.id });
  await audit(req, `booking_${status}`, 'booking', id, { reference: updated.reference, from: current.status, reason, refunded });

  const booking = check(await db.from('app_bookings').select(DETAIL).eq('id', id).single());
  res.json({ success: true, booking, refunded });
}));

export default router;
