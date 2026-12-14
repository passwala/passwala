// Customers (app_users) and businesses (app_vendors).
import express from 'express';
import { db } from '../config/supabase.js';
import { check, fail, handle } from '../lib/http.js';
import { boolParam, listed, pageOf, searchFilter } from '../lib/query.js';
import { requireUuid } from '../lib/validate.js';
import { audit } from '../services/audit.js';

const router = express.Router();

// ------------------------------------------------------------------ customers
const USER_COLS = 'id, phone, email, full_name, avatar_url, wallet_balance, is_active, last_login_at, created_at';

router.get('/users', handle(async (req, res) => {
  const p = pageOf(req);
  let q = db.from('app_users').select(USER_COLS, { count: 'exact' }).order('created_at', { ascending: false });
  const f = searchFilter(req.query.q, ['full_name', 'phone', 'email']);
  if (f) q = q.or(f);
  const active = boolParam(req.query.active);
  if (active !== undefined) q = q.eq('is_active', active);
  const out = await listed(q, p);
  res.json({ success: true, users: out.rows, total: out.total, page: out.page, limit: out.limit });
}));

router.get('/users/:id', handle(async (req, res) => {
  const id = requireUuid(req.params.id, 'Customer');
  const user = check(await db.from('app_users').select(USER_COLS).eq('id', id).maybeSingle());
  if (!user) fail(404, 'Customer not found.');
  const [bookings, addresses, wallet, tickets] = await Promise.all([
    db.from('app_bookings').select('id, reference, kind, status, total, created_at, shop:app_shops(name), service:app_services(name), event:app_events(title)')
      .eq('user_id', id).order('created_at', { ascending: false }).limit(20),
    db.from('app_addresses').select('id, label, full_address, city, postal_code, is_default').eq('user_id', id),
    db.from('app_wallet_transactions').select('id, type, amount, balance_after, description, created_at')
      .eq('user_id', id).order('created_at', { ascending: false }).limit(20),
    db.from('app_support_tickets').select('id, reference, subject, status, created_at').eq('user_id', id)
      .order('created_at', { ascending: false }).limit(10),
  ]);
  res.json({
    success: true,
    user,
    bookings: check(bookings),
    addresses: check(addresses),
    wallet: check(wallet),
    tickets: check(tickets),
  });
}));

router.patch('/users/:id', handle(async (req, res) => {
  const id = requireUuid(req.params.id, 'Customer');
  if (typeof req.body?.isActive !== 'boolean') fail(400, 'Say if the customer is active (isActive: true/false).');
  const user = check(await db.from('app_users').update({ is_active: req.body.isActive }).eq('id', id)
    .select(USER_COLS).maybeSingle());
  if (!user) fail(404, 'Customer not found.');
  if (!req.body.isActive) {
    // Blocked: every phone is logged out at once.
    await db.from('app_sessions').update({ revoked_at: new Date().toISOString() }).eq('user_id', id).is('revoked_at', null);
  }
  await audit(req, req.body.isActive ? 'unblock_user' : 'block_user', 'user', id, { phone: user.phone });
  res.json({ success: true, user });
}));

// ----------------------------------------------------------------- businesses
const VENDOR_COLS = 'id, phone, email, full_name, business_name, vendor_type, gst_number, licence_number, '
  + 'aadhaar_last4, status, email_verified_at, address_line, city, state, pincode, last_login_at, created_at';

router.get('/vendors', handle(async (req, res) => {
  const p = pageOf(req);
  let q = db.from('app_vendors').select(VENDOR_COLS, { count: 'exact' }).order('created_at', { ascending: false });
  const f = searchFilter(req.query.q, ['business_name', 'full_name', 'phone', 'email']);
  if (f) q = q.or(f);
  if (['active', 'suspended'].includes(req.query.status)) q = q.eq('status', req.query.status);
  if (['shop', 'service', 'event'].includes(req.query.type)) q = q.eq('vendor_type', req.query.type);
  const out = await listed(q, p);
  res.json({ success: true, vendors: out.rows, total: out.total, page: out.page, limit: out.limit });
}));

router.get('/vendors/:id', handle(async (req, res) => {
  const id = requireUuid(req.params.id, 'Business');
  const vendor = check(await db.from('app_vendors').select(VENDOR_COLS).eq('id', id).maybeSingle());
  if (!vendor) fail(404, 'Business not found.');
  const [shops, services, events] = await Promise.all([
    db.from('app_shops').select('id, name, city, is_active, rating, rating_count, created_at').eq('vendor_id', id),
    db.from('app_services').select('id, name, city, base_price, is_active, created_at').eq('vendor_id', id),
    db.from('app_events').select('id, title, city, starts_at, price, available_seats, total_seats, is_active').eq('vendor_id', id),
  ]);
  res.json({ success: true, vendor, shops: check(shops), services: check(services), events: check(events) });
}));

router.patch('/vendors/:id', handle(async (req, res) => {
  const id = requireUuid(req.params.id, 'Business');
  const status = req.body?.status;
  if (!['active', 'suspended'].includes(status)) fail(400, 'Status must be active or suspended.');
  const vendor = check(await db.from('app_vendors').update({ status }).eq('id', id).select(VENDOR_COLS).maybeSingle());
  if (!vendor) fail(404, 'Business not found.');
  let hidden = 0;
  if (status === 'suspended') {
    await db.from('app_vendor_sessions').update({ revoked_at: new Date().toISOString() }).eq('vendor_id', id).is('revoked_at', null);
    if (req.body?.hideListings !== false) {
      // Customers stop seeing this business at once.
      for (const t of ['app_shops', 'app_services', 'app_events']) {
        const rows = check(await db.from(t).update({ is_active: false }).eq('vendor_id', id).eq('is_active', true).select('id'));
        hidden += rows.length;
      }
    }
  }
  await audit(req, status === 'suspended' ? 'suspend_vendor' : 'activate_vendor', 'vendor', id,
    { business: vendor.business_name, hiddenListings: hidden });
  res.json({ success: true, vendor, hiddenListings: hidden });
}));

export default router;
