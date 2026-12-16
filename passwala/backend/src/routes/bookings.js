// Shop orders, service appointments and event tickets.
import express from 'express';
import { db } from '../config/supabase.js';
import { check, fail, handle } from '../lib/http.js';
import {
  cleanText, isUuid, money, newReference, paging, requireUuid, searchTerm, TARGET_TABLES,
} from '../lib/validate.js';
import { requireUser } from '../middleware/auth.js';
import { notify } from '../services/notify.js';

const MAX_ACTIVE_BOOKINGS = 20;

const router = express.Router();
async function ownAddress(userId, addressId, required) {
  if (!addressId) {
    if (required) fail(400, 'Please choose a delivery address.');
    return null;
  }
  requireUuid(addressId, 'Address');
  const row = check(await db.from('app_addresses').select('id').eq('id', addressId).eq('user_id', userId).maybeSingle());
  if (!row) fail(400, 'Address not found.');
  return row.id;
}

async function priceShopOrder(body) {
  const shopId = requireUuid(body.shopId, 'Shop');
  const shop = check(await db.from('app_shops').select('id, name, delivery_fee, is_active').eq('id', shopId).maybeSingle());
  if (!shop?.is_active) fail(404, 'Shop not found.');

  const items = Array.isArray(body.items) ? body.items : [];
  if (!items.length || items.length > 50) fail(400, 'Add at least one item to the order.');
  const qtyById = new Map();
  for (const it of items) {
    const id = requireUuid(it?.productId, 'Product');
    const qty = parseInt(it?.quantity, 10);
    if (!(qty >= 1 && qty <= 99)) fail(400, 'Quantity must be between 1 and 99.');
    qtyById.set(id, (qtyById.get(id) || 0) + qty);
  }
  const products = check(await db.from('app_products').select('id, name, price, in_stock')
    .eq('shop_id', shopId).in('id', [...qtyById.keys()]));
  if (products.length !== qtyById.size) fail(400, 'Some items are not sold by this shop.');
  const out = products.find((p) => !p.in_stock);
  if (out) fail(400, `${out.name} is out of stock.`);

  const lines = products.map((p) => ({
    product_id: p.id, product_name: p.name, unit_price: money(p.price),
    quantity: qtyById.get(p.id), line_total: money(p.price * qtyById.get(p.id)),
  }));
  const subtotal = money(lines.reduce((s, l) => s + l.line_total, 0));
  const deliveryFee = money(shop.delivery_fee);
  return {
    row: { kind: 'shop_order', shop_id: shopId, subtotal, delivery_fee: deliveryFee, total: money(subtotal + deliveryFee) },
    lines,
    title: shop.name,
  };
}

async function priceService(body) {
  const serviceId = requireUuid(body.serviceId, 'Service');
  const service = check(await db.from('app_services').select('id, name, base_price, is_active').eq('id', serviceId).maybeSingle());
  if (!service?.is_active) fail(404, 'Service not found.');
  const when = new Date(body.scheduledAt);
  if (Number.isNaN(when.getTime()) || when.getTime() < Date.now() + 30 * 60 * 1000) {
    fail(400, 'Choose a time at least 30 minutes from now.');
  }
  if (when.getTime() > Date.now() + 60 * 24 * 60 * 60 * 1000) fail(400, 'You can book up to 60 days ahead.');
  const price = money(service.base_price);
  return {
    row: { kind: 'service', service_id: serviceId, scheduled_at: when.toISOString(), subtotal: price, total: price },
    lines: [],
    title: service.name,
  };
}

async function priceEvent(body) {
  const eventId = requireUuid(body.eventId, 'Event');
  const event = check(await db.from('app_events').select('id, title, price, starts_at, is_active').eq('id', eventId).maybeSingle());
  if (!event?.is_active) fail(404, 'Event not found.');
  const qty = parseInt(body.quantity ?? 1, 10);
  if (!(qty >= 1 && qty <= 10)) fail(400, 'You can book 1 to 10 tickets at a time.');

  // Dates (multi-day / tour stops). Without any, the event's own start time is used.
  const dates = check(await db.from('app_event_dates').select('id, starts_at').eq('event_id', eventId).order('starts_at'));
  let when = event.starts_at;
  let eventDateId = null;
  if (dates.length) {
    const chosen = dates.find((d) => d.id === body.eventDateId);
    if (!chosen) fail(400, 'Choose a date for this event.');
    when = chosen.starts_at;
    eventDateId = chosen.id;
  }
  if (new Date(when).getTime() < Date.now()) fail(400, 'This event has already started.');

  // Ticket types (price + seats each). Without any, the event's own price is used.
  const tickets = check(await db.from('app_event_tickets').select('id, name, price, is_active')
    .eq('event_id', eventId).eq('is_active', true));
  let unitPrice = money(event.price);
  let ticket = null;
  if (tickets.length) {
    ticket = tickets.find((t) => t.id === body.ticketId);
    if (!ticket) fail(400, 'Choose a ticket type.');
    unitPrice = money(ticket.price);
  }

  const subtotal = money(unitPrice * qty);
  const row = { kind: 'event', event_id: eventId, quantity: qty, scheduled_at: when, subtotal, total: subtotal };
  if (ticket) { row.ticket_id = ticket.id; row.ticket_name = ticket.name; }
  if (eventDateId) row.event_date_id = eventDateId;
  return { row, lines: [], title: event.title };
}

async function releaseEventSeats(booking) {
  if (booking.ticket_id) {
    await db.rpc('app_release_ticket_seats', { p_ticket_id: booking.ticket_id, p_qty: booking.quantity });
  } else {
    await db.rpc('app_release_event_seats', { p_event_id: booking.event_id, p_qty: booking.quantity });
  }
}

const BOOKING_SELECT = '*, items:app_booking_items(*), shop:app_shops(id, name, address, phone), '
  + 'service:app_services(id, name, provider_name, provider_phone), event:app_events(*, category:app_categories(id, name, icon)), '
  + 'address:app_addresses(id, label, full_address, city, postal_code)';

router.post('/bookings', requireUser, handle(async (req, res) => {
  const body = req.body || {};
  const priced = body.kind === 'shop_order' ? await priceShopOrder(body)
    : body.kind === 'service' ? await priceService(body)
      : body.kind === 'event' ? await priceEvent(body)
        : fail(400, 'kind must be shop_order, service or event.');

  const active = check(await db.from('app_bookings').select('id').eq('user_id', req.user.id)
    .in('status', ['pending', 'confirmed', 'in_progress']));
  if (active.length >= MAX_ACTIVE_BOOKINGS) fail(429, 'You have too many active bookings. Please wait for some to finish.');

  const paymentMethod = body.paymentMethod === 'wallet' ? 'wallet' : 'cash';
  const addressId = await ownAddress(req.user.id, body.addressId, priced.row.kind !== 'event');
  if (paymentMethod === 'wallet' && Number(req.user.wallet_balance) < priced.row.total) {
    fail(400, 'Not enough wallet balance.');
  }

  // Seats are taken first so two people can never get the last seat.
  // A ticket type has its own seats; otherwise the event's seats are used.
  if (priced.row.kind === 'event') {
    const { error } = priced.row.ticket_id
      ? await db.rpc('app_reserve_ticket_seats', { p_ticket_id: priced.row.ticket_id, p_qty: priced.row.quantity })
      : await db.rpc('app_reserve_event_seats', { p_event_id: priced.row.event_id, p_qty: priced.row.quantity });
    if (error?.message?.includes('NOT_ENOUGH_SEATS')) fail(409, 'Sorry, not enough seats are left.');
    if (error?.message?.includes('TICKET_NOT_FOUND')) fail(400, 'This ticket type is no longer available.');
    if (error) check({ error });
  }

  const releaseSeats = async () => {
    if (priced.row.kind === 'event') {
      await releaseEventSeats(priced.row);
    }
  };

  let booking;
  try {
    for (let attempt = 0; attempt < 3 && !booking; attempt++) {
      const { data, error } = await db.from('app_bookings').insert({
        ...priced.row,
        reference: newReference('PW'),
        user_id: req.user.id,
        address_id: addressId,
        notes: cleanText(body.notes, 500),
        payment_method: paymentMethod,
        payment_status: priced.row.total === 0 ? 'paid' : 'pending',
      }).select('id, reference, total').single();
      if (error?.code === '23505') continue; // reference clash, try another
      booking = check({ data, error });
    }
    if (!booking) fail(500, 'Could not create the booking. Please try again.');
    if (priced.lines.length) {
      check(await db.from('app_booking_items').insert(priced.lines.map((l) => ({ ...l, booking_id: booking.id }))));
    }
  } catch (err) {
    if (booking) await db.from('app_bookings').delete().eq('id', booking.id);
    await releaseSeats();
    throw err;
  }

  if (paymentMethod === 'wallet' && booking.total > 0) {
    const { error } = await db.rpc('app_apply_wallet_change', {
      p_user_id: req.user.id, p_amount: -booking.total, p_type: 'debit',
      p_description: `Payment for ${priced.title} (${booking.reference})`, p_booking_id: booking.id,
    });
    if (error) {
      await db.from('app_bookings').delete().eq('id', booking.id);
      await releaseSeats();
      if (error.message?.includes('INSUFFICIENT_BALANCE')) fail(400, 'Not enough wallet balance.');
      check({ error });
    }
    check(await db.from('app_bookings').update({ payment_status: 'paid' }).eq('id', booking.id));
  }

  await notify(req.user.id, 'Booking confirmed', `${priced.title} • ${booking.reference}`,
    priced.row.kind === 'shop_order' ? 'orders' : priced.row.kind === 'service' ? 'services' : 'events',
    { bookingId: booking.id });

  const full = check(await db.from('app_bookings').select(BOOKING_SELECT).eq('id', booking.id).single());
  res.status(201).json({ success: true, booking: full });
}));

router.get('/bookings', requireUser, handle(async (req, res) => {
  const { from, to } = paging(req);
  let query = db.from('app_bookings').select(BOOKING_SELECT).eq('user_id', req.user.id)
    .order('created_at', { ascending: false }).range(from, to);
  if (['shop_order', 'service', 'event'].includes(req.query.kind)) query = query.eq('kind', req.query.kind);
  if (req.query.status === 'active') query = query.in('status', ['pending', 'confirmed', 'in_progress']);
  if (req.query.status === 'past') query = query.in('status', ['completed', 'cancelled']);
  res.json({ success: true, bookings: check(await query) });
}));

router.get('/bookings/:id', requireUser, handle(async (req, res) => {
  const id = requireUuid(req.params.id, 'Booking');
  const booking = check(await db.from('app_bookings').select(BOOKING_SELECT)
    .eq('id', id).eq('user_id', req.user.id).maybeSingle());
  if (!booking) fail(404, 'Booking not found.');
  res.json({ success: true, booking });
}));

router.post('/bookings/:id/cancel', requireUser, handle(async (req, res) => {
  const id = requireUuid(req.params.id, 'Booking');
  const current = check(await db.from('app_bookings').select('kind, scheduled_at')
    .eq('id', id).eq('user_id', req.user.id).maybeSingle());
  if (!current) fail(404, 'Booking not found.');
  if (current.kind !== 'shop_order' && current.scheduled_at && new Date(current.scheduled_at) < new Date()) {
    fail(409, 'This booking has already started and cannot be cancelled.');
  }
  // Conditional update: only one request can move a booking to cancelled.
  const cancelled = check(await db.from('app_bookings')
    .update({ status: 'cancelled', cancelled_at: new Date().toISOString() })
    .eq('id', id).eq('user_id', req.user.id).in('status', ['pending', 'confirmed'])
    .select('*').maybeSingle());
  if (!cancelled) {
    const exists = check(await db.from('app_bookings').select('status').eq('id', id).eq('user_id', req.user.id).maybeSingle());
    if (!exists) fail(404, 'Booking not found.');
    fail(409, `This booking is ${exists.status.replace('_', ' ')} and cannot be cancelled.`);
  }

  if (cancelled.kind === 'event') {
    await releaseEventSeats(cancelled);
  }
  if (cancelled.payment_method === 'wallet' && cancelled.payment_status === 'paid' && Number(cancelled.total) > 0) {
    const { error } = await db.rpc('app_apply_wallet_change', {
      p_user_id: req.user.id, p_amount: Number(cancelled.total), p_type: 'refund',
      p_description: `Refund for ${cancelled.reference}`, p_booking_id: cancelled.id,
    });
    if (error) console.error('APK refund failed for', cancelled.reference, error.message);
    else await db.from('app_bookings').update({ payment_status: 'refunded' }).eq('id', cancelled.id);
  }
  await notify(req.user.id, 'Booking cancelled', `${cancelled.reference} has been cancelled.`, 'orders', { bookingId: cancelled.id });

  const full = check(await db.from('app_bookings').select(BOOKING_SELECT).eq('id', id).single());
  res.json({ success: true, booking: full });
}));

export default router;
