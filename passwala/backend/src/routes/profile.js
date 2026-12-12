// The logged-in user's profile and saved addresses.
import express from 'express';
import { db } from '../config/supabase.js';
import { env } from '../config/env.js';
import { check, fail, handle } from '../lib/http.js';
import {
  cleanText, isUuid, money, newReference, paging, requireUuid, searchTerm, TARGET_TABLES,
} from '../lib/validate.js';
import { requireUser } from '../middleware/auth.js';
import { publicUser } from '../lib/users.js';
import { hashPassword, passwordProblem } from '../lib/password.js';
import { notify } from '../services/notify.js';
import { sendEmailCode } from '../services/mailer.js';
import { supabaseSendEmailCode, supabaseVerifyEmailCode } from '../services/supabaseEmailOtp.js';
import { appSecretHmac } from '../lib/token.js';
import { otpSendLimiter, otpVerifyLimiter } from '../middleware/rateLimits.js';
import crypto from 'crypto';

const EMAIL_CODE_TTL_SECONDS = 10 * 60;
const EMAIL_CODE_RESEND_SECONDS = 60;
const EMAIL_CODE_MAX_PER_HOUR = 5;
const EMAIL_CODE_MAX_ATTEMPTS = 5;
const emailCodeHash = (userId, email, code) => appSecretHmac(`email:${userId}:${email}:${code}`);

const router = express.Router();
router.get('/me', requireUser, (req, res) => res.json({ success: true, user: publicUser(req.user) }));

router.patch('/me', requireUser, handle(async (req, res) => {
  const body = req.body || {};
  const patch = {};
  if ('fullName' in body) {
    const name = cleanText(body.fullName, 80);
    if (!name) fail(400, 'Name cannot be empty.');
    patch.full_name = name;
  }
  if ('email' in body) {
    const email = cleanText(body.email, 120)?.toLowerCase() ?? null;
    if (email && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) fail(400, 'Enter a valid email address.');
    patch.email = email;
    // A new email must be verified again before it can be used to log in.
    if (email !== req.user.email) patch.email_verified_at = null;
  }
  if ('avatarUrl' in body) {
    const url = cleanText(body.avatarUrl, 500);
    if (url && !/^https:\/\//.test(url)) fail(400, 'Photo link must start with https://');
    patch.avatar_url = url;
  }
  if (!Object.keys(patch).length) fail(400, 'Nothing to update.');

  const { data, error } = await db.from('app_users').update(patch).eq('id', req.user.id).select('*').single();
  if (error?.code === '23505') fail(409, 'This email is already used by another account.');
  check({ data, error });
  res.json({ success: true, user: publicUser(data) });
}));

// Set or change the email-login password. The user is already logged in
// (WhatsApp OTP proves the account is theirs), so no old password is needed.
router.post('/me/password', requireUser, handle(async (req, res) => {
  const problem = passwordProblem(req.body?.password);
  if (problem) fail(400, problem);
  if (!req.user.email) fail(400, 'Add your email in Edit Profile first, then set a password.');
  // An unverified email may get a password too: /auth/login-email still
  // refuses it until the email is verified, so nobody can log in with it early.
  const data = check(await db.from('app_users').update({
    password_hash: await hashPassword(req.body.password),
    password_failed: 0,
    password_locked_until: null,
  }).eq('id', req.user.id).select('*').single());
  await notify(req.user.id, 'Password set', req.user.email_verified_at
    ? 'You can now log in with your email and password.'
    : 'Verify your email in Profile to log in with your email and password.', 'general');
  res.json({ success: true, user: publicUser(data) });
}));

// Mail a 6 digit code to the email on the profile.
router.post('/me/email/send-code', requireUser, otpSendLimiter, handle(async (req, res) => {
  const email = req.user.email;
  if (!email) fail(400, 'Add your email in Edit Profile first.');
  if (req.user.email_verified_at) return res.json({ success: true, alreadyVerified: true });

  if (env.emailCodesVia === 'supabase') {
    const problem = await supabaseSendEmailCode(email);
    if (problem) fail(problem.status, problem.message);
    return res.json({ success: true, email, expiresInSeconds: EMAIL_CODE_TTL_SECONDS });
  }

  const code = String(crypto.randomInt(0, 1_000_000)).padStart(6, '0');
  const { data: status, error } = await db.rpc('app_email_code_issue', {
    p_user_id: req.user.id, p_email: email, p_hash: emailCodeHash(req.user.id, email, code),
    p_ttl_seconds: EMAIL_CODE_TTL_SECONDS, p_resend_seconds: EMAIL_CODE_RESEND_SECONDS,
    p_max_per_hour: EMAIL_CODE_MAX_PER_HOUR,
  });
  check({ error });
  if (status === 'WAIT') fail(429, 'Please wait a minute before asking for another code.');
  if (status === 'HOURLY_LIMIT') fail(429, 'Too many codes asked. Please try again in an hour.');

  let result;
  try {
    result = await sendEmailCode(email, code);
  } catch (err) {
    console.error('email code send failed:', err.message);
    await db.from('app_email_codes').update({ code_hash: null, last_sent_at: new Date(0).toISOString() }).eq('user_id', req.user.id);
    fail(502, 'Could not send the email right now. Please try again later.');
  }
  const payload = { success: true, email, expiresInSeconds: EMAIL_CODE_TTL_SECONDS };
  if (result.provider === 'mock' && !env.isProduction) payload.code = code; // local testing only
  res.json(payload);
}));

router.post('/me/email/verify', requireUser, otpVerifyLimiter, handle(async (req, res) => {
  const code = String(req.body?.code ?? '').trim();
  if (!/^\d{6}$/.test(code)) fail(400, 'Enter the 6 digit code from the email.');
  const email = req.user.email;
  if (!email) fail(400, 'Add your email in Edit Profile first.');

  if (env.emailCodesVia === 'supabase') {
    const problem = await supabaseVerifyEmailCode(email, code);
    if (problem) fail(problem.status, problem.message);
    const user = check(await db.from('app_users').update({ email_verified_at: new Date().toISOString() })
      .eq('id', req.user.id).eq('email', email).select('*').maybeSingle());
    if (!user) fail(400, 'Your email changed. Please send a new code.');
    await notify(user.id, 'Email verified', `${email} is now verified.`, 'general');
    return res.json({ success: true, user: publicUser(user) });
  }

  const { data: status, error } = await db.rpc('app_email_code_check', {
    p_user_id: req.user.id, p_email: email, p_hash: emailCodeHash(req.user.id, email, code),
    p_max_attempts: EMAIL_CODE_MAX_ATTEMPTS,
  });
  check({ error });
  if (status === 'NO_CODE' || status === 'EMAIL_CHANGED') fail(400, 'No code found. Please send a new code.');
  if (status === 'EXPIRED') fail(400, 'Code expired. Please send a new code.');
  if (status === 'TOO_MANY') fail(429, 'Too many wrong codes. Please send a new code.');
  if (status !== 'OK') fail(400, 'Incorrect code. Please try again.');

  const user = check(await db.from('app_users').select('*').eq('id', req.user.id).single());
  await notify(user.id, 'Email verified', `${email} is now verified.`, 'general');
  res.json({ success: true, user: publicUser(user) });
}));

router.delete('/me', requireUser, handle(async (req, res) => {
  if (req.body?.confirm !== 'DELETE') fail(400, 'Send {"confirm": "DELETE"} to delete the account.');
  check(await db.from('app_users').delete().eq('id', req.user.id));
  res.json({ success: true });
}));

const ADDRESS_FIELDS = {
  label: 'label', fullName: 'full_name', mobileNumber: 'mobile_number', houseFlat: 'house_flat',
  streetArea: 'street_area', fullAddress: 'full_address', landmark: 'landmark', city: 'city',
  state: 'state', postalCode: 'postal_code',
};

function addressPatch(body, creating) {
  const row = {};
  for (const [key, col] of Object.entries(ADDRESS_FIELDS)) {
    if (key in body) row[col] = cleanText(body[key], 300);
  }
  if ('latitude' in body) row.latitude = body.latitude != null && body.latitude !== '' && Number.isFinite(+body.latitude) ? +body.latitude : null;
  if ('longitude' in body) row.longitude = body.longitude != null && body.longitude !== '' && Number.isFinite(+body.longitude) ? +body.longitude : null;
  if (row.label && !['Home', 'Work', 'Other'].includes(row.label)) fail(400, 'Label must be Home, Work or Other.');
  if (creating && !row.full_address) fail(400, 'Address is required.');
  if ('full_address' in row && !row.full_address) fail(400, 'Address is required.');
  if (row.postal_code && !/^\d{6}$/.test(row.postal_code)) fail(400, 'PIN code must be 6 digits.');
  return row;
}

router.get('/me/addresses', requireUser, handle(async (req, res) => {
  const rows = check(await db.from('app_addresses').select('*').eq('user_id', req.user.id)
    .order('is_default', { ascending: false }).order('created_at', { ascending: false }));
  res.json({ success: true, addresses: rows });
}));

router.post('/me/addresses', requireUser, handle(async (req, res) => {
  const row = addressPatch(req.body || {}, true);
  const count = check(await db.from('app_addresses').select('id').eq('user_id', req.user.id)).length;
  if (count >= 20) fail(400, 'You can save up to 20 addresses.');
  const makeDefault = req.body?.isDefault === true || count === 0;
  if (makeDefault) check(await db.from('app_addresses').update({ is_default: false }).eq('user_id', req.user.id));
  const created = check(await db.from('app_addresses')
    .insert({ ...row, user_id: req.user.id, is_default: makeDefault }).select('*').single());
  res.status(201).json({ success: true, address: created });
}));

router.patch('/me/addresses/:id', requireUser, handle(async (req, res) => {
  const id = requireUuid(req.params.id, 'Address');
  const row = addressPatch(req.body || {}, false);
  if (req.body?.isDefault === true) {
    check(await db.from('app_addresses').update({ is_default: false }).eq('user_id', req.user.id));
    row.is_default = true;
  }
  if (!Object.keys(row).length) fail(400, 'Nothing to update.');
  const updated = check(await db.from('app_addresses').update(row)
    .eq('id', id).eq('user_id', req.user.id).select('*').maybeSingle());
  if (!updated) fail(404, 'Address not found.');
  res.json({ success: true, address: updated });
}));

router.delete('/me/addresses/:id', requireUser, handle(async (req, res) => {
  const id = requireUuid(req.params.id, 'Address');
  const removed = check(await db.from('app_addresses').delete()
    .eq('id', id).eq('user_id', req.user.id).select('id, is_default').maybeSingle());
  if (!removed) fail(404, 'Address not found.');
  if (removed.is_default) {
    const next = check(await db.from('app_addresses').select('id').eq('user_id', req.user.id)
      .order('created_at', { ascending: false }).limit(1));
    if (next.length) check(await db.from('app_addresses').update({ is_default: true }).eq('id', next[0].id));
  }
  res.json({ success: true });
}));

export default router;
