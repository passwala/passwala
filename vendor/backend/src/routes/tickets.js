// Entry at the event gate: the vendor scans the QR code on the customer's
// ticket (or types its Booking ID) and the ticket is marked as used.
// A ticket can be used once; tickets of other vendors' events are refused.
import express from 'express';
import { db } from '../config/supabase.js';
import { check, fail, handle, HttpError } from '../lib/http.js';
import { cleanText, isUuid } from '../lib/validate.js';
import { requireApproved } from '../middleware/auth.js';
import { notify } from '../services/notify.js';

const router = express.Router();
router.use('/tickets', requireApproved);

const TICKET_SELECT = 'id, reference, kind, status, quantity, notes, checked_in_at, created_at, '
  + 'customer:app_users(full_name, phone), event:app_events(id, title, starts_at, venue, vendor_id)';

/** What the QR (or typed text) holds: "PASSWALA-TICKET:PW-7K2Q9X", the
 *  Booking ID alone, or the booking's id. */
export function parseTicketCode(raw) {
  let s = cleanText(raw, 120)?.trim() ?? '';
  s = s.replace(/^PASSWALA-TICKET:/i, '').trim();
  if (isUuid(s)) return { column: 'id', value: s.toLowerCase() };
  if (/^[A-Z]{2,4}-[A-Z0-9]{4,16}$/i.test(s)) return { column: 'reference', value: s.toUpperCase() };
  fail(400, 'This is not a Passwala ticket.');
}

function ticketError(status, message, code, extra = {}) {
  const err = new HttpError(status, message);
  err.code = code;
  err.extra = extra;
  return err;
}

const missingColumn = (error) => error && (error.code === '42703' || error.code === 'PGRST204'
  || /checked_in_at/.test(error.message || ''));

function summary(row) {
  return {
    id: row.id,
    reference: row.reference,
    quantity: row.quantity,
    status: row.status,
    checkedInAt: row.checked_in_at,
    customerName: row.customer?.full_name || 'Customer',
    customerPhone: row.customer?.phone || null,
    eventTitle: row.event?.title || 'Event',
    eventStartsAt: row.event?.starts_at || null,
  };
}

async function findTicket(code, vendorId) {
  const { column, value } = parseTicketCode(code);
  const { data, error } = await db.from('app_bookings').select(TICKET_SELECT)
    .eq(column, value).eq('kind', 'event').maybeSingle();
  if (missingColumn(error)) fail(503, 'Ticket scanning is not turned on yet. Run vendor_schema.sql in Supabase.');
  const row = check({ data, error });
  if (!row || row.event?.vendor_id !== vendorId) {
    throw ticketError(404, 'No ticket with this code for your events.', 'NOT_FOUND');
  }
  return row;
}

// Look at a ticket without using it.
router.post('/tickets/lookup', handle(async (req, res) => {
  const row = await findTicket(req.body?.code, req.vendor.id);
  res.json({ success: true, ticket: summary(row) });
}));

// Let the ticket holder in: marks the ticket as used, once.
router.post('/tickets/check-in', handle(async (req, res) => {
  const row = await findTicket(req.body?.code, req.vendor.id);
  if (row.status === 'cancelled') {
    throw ticketError(400, 'This ticket was cancelled. Do not allow entry.', 'CANCELLED', { ticket: summary(row) });
  }
  if (row.checked_in_at) {
    throw ticketError(409, 'This ticket was already used.', 'ALREADY_USED', { ticket: summary(row) });
  }
  // Only the first scan wins, even if two gates scan at the same moment.
  const { data, error } = await db.from('app_bookings')
    .update({ checked_in_at: new Date().toISOString(), checked_in_by: req.vendor.id })
    .eq('id', row.id).is('checked_in_at', null).select(TICKET_SELECT).maybeSingle();
  if (missingColumn(error)) fail(503, 'Ticket scanning is not turned on yet. Run vendor_schema.sql in Supabase.');
  const updated = check({ data, error });
  if (!updated) {
    const now = check(await db.from('app_bookings').select(TICKET_SELECT).eq('id', row.id).single());
    throw ticketError(409, 'This ticket was already used.', 'ALREADY_USED', { ticket: summary(now) });
  }
  const { data: buyer } = await db.from('app_bookings').select('user_id').eq('id', row.id).single();
  if (buyer?.user_id) {
    await notify(buyer.user_id, 'Entry confirmed',
      `Welcome to ${updated.event?.title || 'the event'}! Your ticket ${updated.reference} was scanned at the entry.`, 'events');
  }
  res.json({ success: true, ticket: summary(updated) });
}));

export default router;
