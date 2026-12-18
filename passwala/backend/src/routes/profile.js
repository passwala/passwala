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
import { appSecretHmac, hashOtp } from '../lib/token.js';
import { cleanPhone } from '../lib/validate.js';
import { sendOtp } from '../services/whatsapp.js';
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
  // Email and mobile change only after the new one is verified with a code:
  // /me/email/send-code + /me/email/verify and /me/phone/send-otp + /me/phone/verify.
  if ('email' in body) {
    const email = cleanText(body.email, 120)?.toLowerCase() ?? null;
    if ((email || null) !== (req.user.email || null)) {
      fail(400, 'Verify the new email with the code we send to it. It changes only after that.');
    }
  }
  if ('phone' in body && cleanPhone(body.phone) !== req.user.phone) {
    fail(400, 'Verify the new mobile number with the WhatsApp OTP. It changes only after that.');
  }
  if ('avatarUrl' in body) {
    const url = cleanText(body.avatarUrl, 500);
    if (url && !/^https:\/\//.test(url)) fail(400, 'Photo link must start with https://');
    patch.avatar_url = url;
  }
  if (!Object.keys(patch).length) return res.json({ success: true, user: publicUser(req.user) });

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
// Body { email } (optional): a NEW email to move the account to. The code
// goes to that email and the profile keeps the old one until it is verified.
// Without it, the code goes to the email already on the profile.
async function targetEmail(req) {
  const asked = cleanText(req.body?.email, 120)?.toLowerCase();
  if (!asked || asked === req.user.email) {
    if (!req.user.email) fail(400, 'Enter your email address.');
    return { email: req.user.email, isChange: false };
  }
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(asked)) fail(400, 'Enter a valid email address.');
  const owner = check(await db.from('app_users').select('id').eq('email', asked).neq('id', req.user.id).maybeSingle());
  if (owner) fail(409, 'This email is already used by another account.');
  return { email: asked, isChange: true };
}

router.post('/me/email/send-code', requireUser, otpSendLimiter, handle(async (req, res) => {
  const { email, isChange } = await targetEmail(req);
  if (!isChange && req.user.email_verified_at) return res.json({ success: true, alreadyVerified: true });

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
  const { email, isChange } = await targetEmail(req);

  // Code is right: put this email on the profile, marked verified.
  const saveVerified = async () => {
    const { data, error } = await db.from('app_users')
      .update({ email, email_verified_at: new Date().toISOString() })
      .eq('id', req.user.id).select('*').single();
    if (error?.code === '23505') fail(409, 'This email is already used by another account.');
    check({ data, error });
    await notify(data.id, isChange ? 'Email changed' : 'Email verified', `${email} is now verified.`, 'general');
    return data;
  };

  if (env.emailCodesVia === 'supabase') {
    const problem = await supabaseVerifyEmailCode(email, code);
    if (problem) fail(problem.status, problem.message);
    return res.json({ success: true, user: publicUser(await saveVerified()) });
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

  res.json({ success: true, user: publicUser(await saveVerified()) });
}));

// ---- change mobile number: WhatsApp OTP to the NEW number first.
const PHONE_OTP_TTL_SECONDS = 5 * 60;
const PHONE_OTP_LOCK_MINUTES = 30;

async function newPhone(req) {
  const phone = cleanPhone(req.body?.phone);
  if (!phone) fail(400, 'Enter a valid 10 digit mobile number.');
  if (phone === req.user.phone) fail(400, 'This is already your mobile number.');
  const owner = check(await db.from('app_users').select('id').eq('phone', phone).maybeSingle());
  if (owner) fail(409, 'This mobile number is already used by another account.');
  return phone;
}

router.post('/me/phone/send-otp', requireUser, otpSendLimiter, handle(async (req, res) => {
  const phone = await newPhone(req);
  const code = env.otpTestCode || crypto.randomInt(100000, 1000000).toString();
  const { data: status, error } = await db.rpc('app_otp_issue', {
    p_phone: phone, p_hash: hashOtp(phone, code), p_ttl_seconds: PHONE_OTP_TTL_SECONDS,
    p_resend_seconds: 60, p_max_per_hour: 5,
  });
  check({ error });
  if (status === 'WAIT') fail(429, 'Please wait a minute before asking for a new OTP.');
  if (status === 'HOURLY_LIMIT') fail(429, 'Too many OTPs for this number. Please try again after an hour.');
  if (status === 'LOCKED') fail(429, `Too many wrong OTPs. Please try again after ${PHONE_OTP_LOCK_MINUTES} minutes.`);
  let result;
  try {
    result = await sendOtp(phone, code);
  } catch (err) {
    console.error('change-phone OTP provider error:', err.message);
    await db.from('app_otp_codes').update({ code_hash: null, last_sent_at: new Date(0).toISOString() }).eq('phone', phone);
    fail(502, 'Could not send the OTP right now. Please try again.');
  }
  const payload = { success: true, phone, expiresInSeconds: PHONE_OTP_TTL_SECONDS };
  if (result.provider === 'mock' && !env.isProduction) payload.otp = code; // local testing only
  res.json(payload);
}));

router.post('/me/phone/verify', requireUser, otpVerifyLimiter, handle(async (req, res) => {
  const phone = await newPhone(req);
  const code = String(req.body?.otp ?? '').trim();
  if (!/^\d{6}$/.test(code)) fail(400, 'Enter the 6 digit OTP.');
  const { data: status, error } = await db.rpc('app_otp_check', {
    p_phone: phone, p_hash: hashOtp(phone, code), p_max_attempts: 5, p_lock_minutes: PHONE_OTP_LOCK_MINUTES,
  });
  check({ error });
  if (status === 'NO_CODE') fail(400, 'No OTP found. Please request a new one.');
  if (status === 'EXPIRED') fail(400, 'OTP expired. Please request a new one.');
  if (status === 'LOCKED') fail(429, `Too many wrong OTPs. Please try again after ${PHONE_OTP_LOCK_MINUTES} minutes.`);
  if (status !== 'OK') fail(400, 'Incorrect OTP. Please try again.');

  const { data, error: upErr } = await db.from('app_users').update({ phone }).eq('id', req.user.id).select('*').single();
  if (upErr?.code === '23505') fail(409, 'This mobile number is already used by another account.');
  check({ data, error: upErr });
  await notify(data.id, 'Mobile number changed', `You now log in with ${phone}.`, 'general');
  res.json({ success: true, user: publicUser(data) });
}));

// ---- delete account: a code to the user's own WhatsApp (or, with no
// mobile on the account, to their verified email) must be entered first.
// The phone code is hashed with a "delete:" prefix, so a login OTP can
// never delete an account.
const deleteOtpHash = (phone, code) => appSecretHmac(`delete:${phone}:${code}`);
const maskPhone = (p) => `+91 ${p.slice(-10, -8)}******${p.slice(-2)}`;
const maskEmail = (e) => e.replace(/^(.)[^@]*(@.*)$/, '$1•••$2');

function deleteChannel(user) {
  if (user.phone) return { via: 'whatsapp', to: maskPhone(user.phone) };
  if (user.email && user.email_verified_at) return { via: 'email', to: maskEmail(user.email) };
  fail(400, 'Add your mobile number or verify your email first, so we can send you a code.');
}

router.post('/me/delete/send-code', requireUser, otpSendLimiter, handle(async (req, res) => {
  const channel = deleteChannel(req.user);
  const payload = { success: true, ...channel };

  if (channel.via === 'whatsapp') {
    const phone = req.user.phone;
    const code = env.otpTestCode || crypto.randomInt(100000, 1000000).toString();
    const { data: status, error } = await db.rpc('app_otp_issue', {
      p_phone: phone, p_hash: deleteOtpHash(phone, code), p_ttl_seconds: PHONE_OTP_TTL_SECONDS,
      p_resend_seconds: 60, p_max_per_hour: 5,
    });
    check({ error });
    if (status === 'WAIT') fail(429, 'Please wait a minute before asking for a new code.');
    if (status === 'HOURLY_LIMIT') fail(429, 'Too many codes for this number. Please try again after an hour.');
    if (status === 'LOCKED') fail(429, `Too many wrong codes. Please try again after ${PHONE_OTP_LOCK_MINUTES} minutes.`);
    let result;
    try {
      result = await sendOtp(phone, code);
    } catch (err) {
      console.error('delete-account OTP provider error:', err.message);
      await db.from('app_otp_codes').update({ code_hash: null, last_sent_at: new Date(0).toISOString() }).eq('phone', phone);
      fail(502, 'Could not send the code right now. Please try again.');
    }
    payload.expiresInSeconds = PHONE_OTP_TTL_SECONDS;
    if (result.provider === 'mock' && !env.isProduction) payload.otp = code; // local testing only
    return res.json(payload);
  }

  const email = req.user.email;
  payload.expiresInSeconds = EMAIL_CODE_TTL_SECONDS;
  if (env.emailCodesVia === 'supabase') {
    const problem = await supabaseSendEmailCode(email);
    if (problem) fail(problem.status, problem.message);
    return res.json(payload);
  }
  const code = String(crypto.randomInt(0, 1_000_000)).padStart(6, '0');
  const { data: status, error } = await db.rpc('app_email_code_issue', {
    p_user_id: req.user.id, p_email: email, p_hash: emailCodeHash(req.user.id, `delete:${email}`, code),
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
    console.error('delete-account email code failed:', err.message);
    await db.from('app_email_codes').update({ code_hash: null, last_sent_at: new Date(0).toISOString() }).eq('user_id', req.user.id);
    fail(502, 'Could not send the email right now. Please try again later.');
  }
  if (result.provider === 'mock' && !env.isProduction) payload.otp = code; // local testing only
  res.json(payload);
}));

async function checkDeleteCode(user, code) {
  const channel = deleteChannel(user);
  if (channel.via === 'whatsapp') {
    const { data: status, error } = await db.rpc('app_otp_check', {
      p_phone: user.phone, p_hash: deleteOtpHash(user.phone, code),
      p_max_attempts: 5, p_lock_minutes: PHONE_OTP_LOCK_MINUTES,
    });
    check({ error });
    if (status === 'NO_CODE') fail(400, 'No code found. Please send a new code.');
    if (status === 'EXPIRED') fail(400, 'Code expired. Please send a new code.');
    if (status === 'LOCKED') fail(429, `Too many wrong codes. Please try again after ${PHONE_OTP_LOCK_MINUTES} minutes.`);
    if (status !== 'OK') fail(400, 'Incorrect code. Please try again.');
    return;
  }
  if (env.emailCodesVia === 'supabase') {
    const problem = await supabaseVerifyEmailCode(user.email, code);
    if (problem) fail(problem.status, problem.message);
    return;
  }
  const { data: status, error } = await db.rpc('app_email_code_check', {
    p_user_id: user.id, p_email: user.email, p_hash: emailCodeHash(user.id, `delete:${user.email}`, code),
    p_max_attempts: EMAIL_CODE_MAX_ATTEMPTS,
  });
  check({ error });
  if (status === 'NO_CODE' || status === 'EMAIL_CHANGED') fail(400, 'No code found. Please send a new code.');
  if (status === 'EXPIRED') fail(400, 'Code expired. Please send a new code.');
  if (status === 'TOO_MANY') fail(429, 'Too many wrong codes. Please send a new code.');
  if (status !== 'OK') fail(400, 'Incorrect code. Please try again.');
}

router.delete('/me', requireUser, otpVerifyLimiter, handle(async (req, res) => {
  if (req.body?.confirm !== 'DELETE') fail(400, 'Send {"confirm": "DELETE"} to delete the account.');
  const code = String(req.body?.otp ?? '').trim();
  if (!/^\d{6}$/.test(code)) fail(400, 'Enter the 6 digit code we sent you to delete the account.');
  await checkDeleteCode(req.user, code);
  check(await db.from('app_users').delete().eq('id', req.user.id));
  res.json({ success: true });
}));

// ---------------------------------------------------------------- delete on the website
// Play Store rule: an account can also be deleted without the app. A WhatsApp
// code to the account's number proves it is the owner. Unknown numbers get
// the same answer, so the page does not tell who has an account.
const WEB_DELETE_SENT = 'If a Passwala account uses this number, we sent a code to it on WhatsApp.';

router.post('/web/delete/send-code', otpSendLimiter, handle(async (req, res) => {
  const phone = cleanPhone(req.body?.phone);
  if (!phone) fail(400, 'Enter a valid 10 digit mobile number.');
  const user = check(await db.from('app_users').select('id').eq('phone', phone).maybeSingle());
  if (!user) return res.json({ success: true, message: WEB_DELETE_SENT });
  const code = env.otpTestCode || crypto.randomInt(100000, 1000000).toString();
  const { data: status, error } = await db.rpc('app_otp_issue', {
    p_phone: phone, p_hash: deleteOtpHash(phone, code), p_ttl_seconds: PHONE_OTP_TTL_SECONDS,
    p_resend_seconds: 60, p_max_per_hour: 5,
  });
  check({ error });
  if (status === 'WAIT') fail(429, 'Please wait a minute before asking for a new code.');
  if (status === 'HOURLY_LIMIT') fail(429, 'Too many codes for this number. Please try again after an hour.');
  if (status === 'LOCKED') fail(429, `Too many wrong codes. Please try again after ${PHONE_OTP_LOCK_MINUTES} minutes.`);
  let result;
  try {
    result = await sendOtp(phone, code);
  } catch (err) {
    console.error('web delete OTP provider error:', err.message);
    await db.from('app_otp_codes').update({ code_hash: null, last_sent_at: new Date(0).toISOString() }).eq('phone', phone);
    fail(502, 'Could not send the code right now. Please try again.');
  }
  res.json({ success: true, message: WEB_DELETE_SENT, ...(result.provider === 'mock' && !env.isProduction ? { otp: code } : {}) });
}));

router.post('/web/delete/confirm', otpVerifyLimiter, handle(async (req, res) => {
  const phone = cleanPhone(req.body?.phone);
  const code = String(req.body?.otp ?? '').trim();
  if (!phone || !/^\d{6}$/.test(code)) fail(400, 'Enter the mobile number and the 6 digit code.');
  const { data: status, error } = await db.rpc('app_otp_check', {
    p_phone: phone, p_hash: deleteOtpHash(phone, code), p_max_attempts: 5, p_lock_minutes: PHONE_OTP_LOCK_MINUTES,
  });
  check({ error });
  if (status === 'EXPIRED') fail(400, 'Code expired. Please send a new code.');
  if (status === 'LOCKED') fail(429, `Too many wrong codes. Please try again after ${PHONE_OTP_LOCK_MINUTES} minutes.`);
  if (status !== 'OK') fail(400, 'Incorrect code. Please try again.');
  check(await db.from('app_users').delete().eq('phone', phone));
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
