// Customers (app_users) and businesses (app_vendors).
import express from 'express';
import { db } from '../config/supabase.js';
import { check, fail, handle } from '../lib/http.js';
import { boolParam, listed, pageOf, searchFilter } from '../lib/query.js';
import { requireUuid } from '../lib/validate.js';
import { audit } from '../services/audit.js';
import { AUTO_APPROVE_MINUTES, approvalOf, missingSteps } from '../lib/approval.js';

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
// Added by the newer vendor_schema.sql; the panel still works without them.
const APPROVAL_COLS = `${VENDOR_COLS}, photo_url, submitted_at, approved_at, approved_by`;
const isMissingColumn = (e) => Boolean(e) && ['42703', 'PGRST204'].includes(e.code);

/**
 * Several businesses under one login: which rows are "added" businesses and of
 * whom. Quietly returns nothing when the database has no owner_id column yet.
 */
async function ownerInfo(ids) {
  if (!ids.length) return new Map();
  const { data, error } = await db.from('app_vendors').select('id, owner_id').in('id', ids);
  if (error || !data) return new Map();
  const ownerIds = [...new Set(data.map((r) => r.owner_id).filter(Boolean))];
  const names = new Map();
  if (ownerIds.length) {
    const { data: owners } = await db.from('app_vendors').select('id, business_name').in('id', ownerIds);
    for (const o of owners || []) names.set(o.id, o.business_name);
  }
  return new Map(data.map((r) => [r.id, r.owner_id ? { owner_id: r.owner_id, owner_business: names.get(r.owner_id) || null } : {}]));
}

/** A business row plus its approval state and profile progress. */
function withApproval(v) {
  const a = approvalOf(v);
  const missing = missingSteps(v);
  return {
    ...v,
    approval: a.state,
    auto_approve_at: a.autoApproveAt || null,
    approved_at: a.approvedAt || v.approved_at || null,
    approved_by: a.approvedBy === 'auto' ? 'auto' : a.approvedBy ? 'admin' : null,
    profile_percent: Math.round(((6 - missing.length) / 6) * 100),
    profile_missing: missing,
  };
}

router.get('/vendors', handle(async (req, res) => {
  const p = pageOf(req);
  const build = (cols) => {
    let q = db.from('app_vendors').select(cols, { count: 'exact' }).order('created_at', { ascending: false });
    const f = searchFilter(req.query.q, ['business_name', 'full_name', 'phone', 'email']);
    if (f) q = q.or(f);
    if (['active', 'suspended'].includes(req.query.status)) q = q.eq('status', req.query.status);
    if (['shop', 'service', 'event'].includes(req.query.type)) q = q.eq('vendor_type', req.query.type);
    if (cols === APPROVAL_COLS) {
      const cutoff = new Date(Date.now() - AUTO_APPROVE_MINUTES * 60 * 1000).toISOString();
      if (req.query.status === 'pending') q = q.is('approved_at', null).gt('submitted_at', cutoff);
      if (req.query.status === 'incomplete') q = q.is('approved_at', null).is('submitted_at', null);
    }
    return q;
  };
  let out;
  try { out = await listed(build(APPROVAL_COLS), p); } catch (e) {
    if (!isMissingColumn(e.cause)) throw e;
    out = await listed(build(VENDOR_COLS), p);
  }
  const owners = await ownerInfo(out.rows.map((r) => r.id));
  res.json({
    success: true,
    vendors: out.rows.map((r) => ({ ...withApproval(r), ...(owners.get(r.id) || {}) })),
    total: out.total, page: out.page, limit: out.limit,
  });
}));

async function oneVendor(id) {
  let r = await db.from('app_vendors').select(APPROVAL_COLS).eq('id', id).maybeSingle();
  if (isMissingColumn(r.error)) r = await db.from('app_vendors').select(VENDOR_COLS).eq('id', id).maybeSingle();
  const vendor = check(r);
  if (!vendor) fail(404, 'Business not found.');
  return vendor;
}

router.get('/vendors/:id', handle(async (req, res) => {
  const id = requireUuid(req.params.id, 'Business');
  const vendor = await oneVendor(id);
  const [shops, services, events] = await Promise.all([
    db.from('app_shops').select('id, name, city, is_active, rating, rating_count, created_at').eq('vendor_id', id),
    db.from('app_services').select('id, name, city, base_price, is_active, created_at').eq('vendor_id', id),
    db.from('app_events').select('id, title, city, starts_at, price, available_seats, total_seats, is_active').eq('vendor_id', id),
  ]);
  // The owner's other businesses (an owner has the login, the rest were added in the app).
  const info = (await ownerInfo([id])).get(id) || {};
  const ownerRootId = info.owner_id || id;
  let others = [];
  const fam = await db.from('app_vendors').select(`${APPROVAL_COLS}`).or(`id.eq.${ownerRootId},owner_id.eq.${ownerRootId}`).neq('id', id);
  if (!fam.error) others = (fam.data || []).map((o) => ({ ...withApproval(o), isMain: o.id === ownerRootId }));
  res.json({ success: true, vendor: { ...withApproval(vendor), ...info }, shops: check(shops), services: check(services), events: check(events),
    otherBusinesses: others, autoApproveMinutes: AUTO_APPROVE_MINUTES });
}));

// Approve a business that sent its full profile. Without this, it opens by
// itself AUTO_APPROVE_MINUTES after it was sent.
router.post('/vendors/:id/approve', handle(async (req, res) => {
  const id = requireUuid(req.params.id, 'Business');
  const vendor = await oneVendor(id);
  if (!('submitted_at' in vendor)) fail(503, 'Approvals need the new vendor_schema.sql. Run vendor/backend/database/vendor_schema.sql in Supabase.');
  const state = approvalOf(vendor).state;
  if (state === 'approved') return res.json({ success: true, vendor: withApproval(vendor), already: true });
  if (state === 'incomplete') fail(400, 'This business has not finished its profile yet.');
  const data = check(await db.from('app_vendors').update({ approved_at: new Date().toISOString(), approved_by: req.admin.id })
    .eq('id', id).is('approved_at', null).select(APPROVAL_COLS).maybeSingle()) || await oneVendor(id);
  await audit(req, 'approve_vendor', 'vendor', id, { business: vendor.business_name });
  res.json({ success: true, vendor: withApproval(data) });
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
