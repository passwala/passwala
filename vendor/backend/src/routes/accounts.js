// Several businesses under one login: for example an event account and a shop.
// The owner's own account is the first one; every extra business is a separate
// app_vendors row (its own listings, orders and admin approval, auto-approved
// after the waiting time) that points to the owner with owner_id.
import express from 'express';
import { db } from '../config/supabase.js';
import { check, fail, handle } from '../lib/http.js';
import { requireUuid, cleanText } from '../lib/validate.js';
import { businessName, vendorAddress, vendorType, isMissingColumn } from '../lib/ids.js';
import { approvalOf } from '../lib/approval.js';
import { createToken, TOKEN_TTL_SECONDS } from '../lib/token.js';
import { publicVendor } from '../lib/vendors.js';
import { requireVendor } from '../middleware/auth.js';

const MAX_BUSINESSES = 5;
const router = express.Router();

/** The owner's account (the login one) for this vendor row. */
async function ownerOf(v) {
  if (!v.owner_id) return v;
  const owner = check(await db.from('app_vendors').select('*').eq('id', v.owner_id).maybeSingle());
  return owner || v;
}

async function family(ownerId) {
  const { data, error } = await db.from('app_vendors').select('*')
    .or(`id.eq.${ownerId},owner_id.eq.${ownerId}`).order('created_at');
  if (isMissingColumn(error)) fail(503, 'Adding another business is not available yet. Please try again later.');
  return check({ data, error });
}

const summary = (v, currentId) => {
  const a = approvalOf(v);
  return {
    id: v.id,
    businessName: v.business_name,
    vendorType: v.vendor_type,
    city: v.city || null,
    photoUrl: v.photo_url || null,
    isMain: !v.owner_id,
    isCurrent: v.id === currentId,
    approval: a.state,
    autoApproveAt: a.autoApproveAt || null,
    status: v.status,
  };
};

router.get('/accounts', requireVendor, handle(async (req, res) => {
  const owner = await ownerOf(req.vendor);
  const rows = await family(owner.id);
  res.json({ success: true, maxBusinesses: MAX_BUSINESSES, accounts: rows.map((v) => summary(v, req.vendor.id)) });
}));

// Add another business. Owner details (name, mobile, email, ID) come from the
// first account; only the business itself is asked. The new account then needs
// its photo and a submit, and opens by admin approval or by itself after the wait.
router.post('/accounts', requireVendor, handle(async (req, res) => {
  const owner = await ownerOf(req.vendor);
  if (approvalOf(owner).state !== 'approved') {
    fail(403, 'Your first business must be approved before you can add another one.');
  }
  const rows = await family(owner.id);
  if (rows.length >= MAX_BUSINESSES) fail(400, `You can have up to ${MAX_BUSINESSES} businesses.`);
  const b = req.body || {};
  const row = {
    owner_id: owner.id,
    phone: owner.phone,
    email: owner.email,
    email_verified_at: owner.email_verified_at,
    full_name: owner.full_name,
    aadhaar_last4: owner.aadhaar_last4,
    business_name: businessName(b.businessName),
    vendor_type: vendorType(b.vendorType),
    ...vendorAddress(b.address ?? b),
    status: 'active',
  };
  if (rows.some((r) => r.vendor_type === row.vendor_type && r.business_name.trim().toLowerCase() === row.business_name.toLowerCase())) {
    fail(409, 'You already have a business with this name and type.');
  }
  const { data, error } = await db.from('app_vendors').insert(row).select('*').single();
  if (isMissingColumn(error)) fail(503, 'Adding another business is not available yet. Please try again later.');
  const vendor = check({ data, error });
  res.status(201).json({ success: true, vendor: publicVendor(vendor), account: summary(vendor, req.vendor.id) });
}));

// Switch to another of your businesses: a new login token for that business.
router.post('/accounts/:id/switch', requireVendor, handle(async (req, res) => {
  const id = requireUuid(req.params.id, 'Business');
  const owner = await ownerOf(req.vendor);
  const target = (await family(owner.id)).find((v) => v.id === id);
  if (!target) fail(404, 'Business not found.');
  if (target.status !== 'active') fail(403, 'This business is suspended. Please contact Passwala support.');
  const deviceId = cleanText(req.get('x-device-id'), 80);
  const safeDevice = deviceId && /^[A-Za-z0-9_-]+$/.test(deviceId) ? deviceId : null;
  const session = check(await db.from('app_vendor_sessions').insert({
    vendor_id: target.id,
    device: cleanText(req.get('user-agent'), 200),
    device_id: safeDevice,
    expires_at: new Date(Date.now() + TOKEN_TTL_SECONDS * 1000).toISOString(),
  }).select('id').single());
  res.json({ success: true, token: createToken(target.id, session.id), vendor: publicVendor(target) });
}));

export default router;
