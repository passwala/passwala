// Login with WhatsApp OTP, and logout.
import express from 'express';
import { db } from '../config/supabase.js';
import { check, fail, handle, HttpError } from '../lib/http.js';
import {
  cleanText, isUuid, money, newReference, paging, requireUuid, searchTerm, TARGET_TABLES,
} from '../lib/validate.js';
import { requireUser } from '../middleware/auth.js';
import crypto from 'crypto';
import { env } from '../config/env.js';
import { cleanPhone } from '../lib/validate.js';
import { createToken, hashOtp, TOKEN_TTL_SECONDS } from '../lib/token.js';
import { publicUser } from '../lib/users.js';
import { otpSendLimiter, otpVerifyLimiter } from '../middleware/rateLimits.js';
import { notify } from '../services/notify.js';
import { sendOtp } from '../services/whatsapp.js';
import { verifyPassword } from '../lib/password.js';

const OTP_TTL_SECONDS = 5 * 60;
const OTP_RESEND_SECONDS = 60;
const OTP_MAX_PER_HOUR = 5;        // OTPs one phone can receive per hour
const OTP_MAX_ATTEMPTS = 5;        // wrong guesses before the phone is locked
const OTP_LOCK_MINUTES = 30;

const router = express.Router();

// purpose 'login': only for a number that has an account (a deleted
// account must be created again with Sign up first). purpose 'signup':
// only for a new number. No purpose (older app versions): either.
function otpPurpose(body) {
  const p = body?.purpose;
  return p === 'login' || p === 'signup' ? p : null;
}
function noAccount() {
  const err = new HttpError(404, 'No Passwala account uses this number. Please create an account first.');
  err.code = 'NO_ACCOUNT'; return err;
}
function emailExists() {
  const err = new HttpError(409, 'This email is already registered with another account. Please log in, or use a different email.');
  err.code = 'EMAIL_EXISTS'; return err;
}
function accountExists() {
  const err = new HttpError(409, 'An account with this number already exists. Please log in.');
  err.code = 'ACCOUNT_EXISTS'; return err;
}
async function checkPurpose(phone, purpose, email) {
  if (!purpose) return;
  const user = check(await db.from('app_users').select('id').eq('phone', phone).maybeSingle());
  if (purpose === 'login' && !user) throw noAccount();
  if (purpose === 'signup' && user) throw accountExists();
  // Sign up with an email: refuse before any OTP is sent if the email is taken.
  if (purpose === 'signup' && email) {
    const owner = check(await db.from('app_users').select('id').eq('email', email).maybeSingle());
    if (owner) throw emailExists();
  }
}

// Optional email sent with sign up. Stored lower-case, as the rest of the app does.
function signupEmail(body) {
  const raw = cleanText(body?.email, 120);
  if (!raw) return null;
  const email = raw.toLowerCase();
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) fail(400, 'Enter a valid email address.');
  return email;
}

router.post('/auth/send-otp', otpSendLimiter, handle(async (req, res) => {
  const phone = cleanPhone(req.body?.phone);
  if (!phone) fail(400, 'Enter a valid 10 digit mobile number.');
  await checkPurpose(phone, otpPurpose(req.body), signupEmail(req.body));

  const code = env.otpTestCode || crypto.randomInt(100000, 1000000).toString();
  const { data: status, error } = await db.rpc('app_otp_issue', {
    p_phone: phone, p_hash: hashOtp(phone, code), p_ttl_seconds: OTP_TTL_SECONDS,
    p_resend_seconds: OTP_RESEND_SECONDS, p_max_per_hour: OTP_MAX_PER_HOUR,
  });
  check({ error });
  if (status === 'WAIT') fail(429, 'Please wait a minute before asking for a new OTP.');
  if (status === 'HOURLY_LIMIT') fail(429, 'Too many OTPs for this number. Please try again after an hour.');
  if (status === 'LOCKED') fail(429, `Too many wrong OTPs. Please try again after ${OTP_LOCK_MINUTES} minutes.`);

  let result;
  try {
    result = await sendOtp(phone, code);
  } catch (err) {
    console.error('APK send-otp provider error:', err.message);
    // Drop the unsent code and let the user retry at once.
    await db.from('app_otp_codes').update({ code_hash: null, last_sent_at: new Date(0).toISOString() }).eq('phone', phone);
    fail(502, 'Could not send the OTP right now. Please try again.');
  }

  const payload = { success: true, provider: result.provider, expiresInSeconds: OTP_TTL_SECONDS };
  // Only for local testing with no WhatsApp provider configured.
  if (result.provider === 'mock' && !env.isProduction) payload.otp = code;
  res.json(payload);
}));

router.post('/auth/verify-otp', otpVerifyLimiter, handle(async (req, res) => {
  const phone = cleanPhone(req.body?.phone);
  const code = String(req.body?.otp ?? '').trim();
  if (!phone || !/^\d{6}$/.test(code)) fail(400, 'Enter the 6 digit OTP.');
  // Before the OTP is used up, so the user can still sign up with it.
  const purpose = otpPurpose(req.body);
  await checkPurpose(phone, purpose);

  const { data: status, error } = await db.rpc('app_otp_check', {
    p_phone: phone, p_hash: hashOtp(phone, code),
    p_max_attempts: OTP_MAX_ATTEMPTS, p_lock_minutes: OTP_LOCK_MINUTES,
  });
  check({ error });
  if (status === 'NO_CODE') fail(400, 'No OTP found. Please request a new one.');
  if (status === 'EXPIRED') fail(400, 'OTP expired. Please request a new one.');
  if (status === 'LOCKED') fail(429, `Too many wrong OTPs. Please try again after ${OTP_LOCK_MINUTES} minutes.`);
  if (status !== 'OK') fail(400, 'Incorrect OTP. Please try again.');

  let user = check(await db.from('app_users').select('*').eq('phone', phone).maybeSingle());
  const isNewUser = !user;
  if (purpose === 'login' && !user) throw noAccount();
  if (purpose === 'signup' && user) throw accountExists();
  if (user && !user.is_active) fail(403, 'This account has been deactivated.');
  const deviceId = user ? await claimDevice(req, user) : deviceIdOf(req);

  const fullName = cleanText(req.body?.fullName, 80);
  if (!user) {
    user = check(await db.from('app_users')
      .insert({ phone, full_name: fullName || `Passwala User ${phone.slice(-4)}`, last_login_at: new Date().toISOString() })
      .select('*').single());
    await notify(user.id, 'Welcome to Passwala', 'Your account is ready. Explore shops, services and events near you.', 'general');
  } else {
    const patch = { last_login_at: new Date().toISOString() };
    if (fullName && /^Passwala User \d{4}$/.test(user.full_name || '')) patch.full_name = fullName;
    user = check(await db.from('app_users').update(patch).eq('id', user.id).select('*').single());
  }

  const session = check(await db.from('app_sessions').insert({
    user_id: user.id,
    device: cleanText(req.get('user-agent'), 200),
    device_id: deviceId,
    expires_at: new Date(Date.now() + TOKEN_TTL_SECONDS * 1000).toISOString(),
  }).select('id').single());

  res.json({ success: true, isNewUser, token: createToken(user.id, session.id), user: publicUser(user) });
}));

// One phone per account at a time. The app sends a stable X-Device-Id. If
// another phone is logged in, the login is refused (409 DEVICE_IN_USE) unless
// the app confirms with replaceOtherDevice, which logs that phone out.
function deviceIdOf(req) {
  return cleanText(req.get('x-device-id'), 80);
}

async function claimDevice(req, user) {
  const deviceId = deviceIdOf(req);
  if (!deviceId) return null; // older app builds send no id
  const others = check(await db.from('app_sessions').select('id')
    .eq('user_id', user.id).is('revoked_at', null)
    .gt('expires_at', new Date().toISOString())
    .neq('device_id', deviceId));
  if (others.length) {
    if (req.body?.replaceOtherDevice !== true) {
      const err = new HttpError(409, 'This number is logged in on another phone. Log out there first, or continue here to log that phone out.');
      err.code = 'DEVICE_IN_USE';
      throw err;
    }
    check(await db.from('app_sessions').update({ revoked_at: new Date().toISOString() })
      .eq('user_id', user.id).is('revoked_at', null).neq('device_id', deviceId));
  }
  return deviceId;
}

// Log out this device.
const PASSWORD_MAX_ATTEMPTS = 5;
const PASSWORD_LOCK_MINUTES = 30;

async function startSession(req, user) {
  const deviceId = await claimDevice(req, user);
  const session = check(await db.from('app_sessions').insert({
    user_id: user.id,
    device: cleanText(req.get('user-agent'), 200),
    device_id: deviceId,
    expires_at: new Date(Date.now() + TOKEN_TTL_SECONDS * 1000).toISOString(),
  }).select('id').single());
  return createToken(user.id, session.id);
}

// Email + password. Works only for an existing account that has set a
// password (Profile → Set Password, after logging in with WhatsApp OTP).
router.post('/auth/login-email', otpVerifyLimiter, handle(async (req, res) => {
  const email = cleanText(req.body?.email, 120)?.toLowerCase();
  const password = typeof req.body?.password === 'string' ? req.body.password : '';
  if (!email || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) fail(400, 'Enter a valid email address.');
  if (!password) fail(400, 'Enter your password.');

  const user = check(await db.from('app_users').select('*').eq('email', email).maybeSingle());
  if (!user) fail(404, 'No Passwala account uses this email. Please create an account first.');
  if (!user.is_active) fail(403, 'This account has been deactivated.');
  if (!user.email_verified_at) {
    fail(400, 'This email is not verified yet. Log in with WhatsApp OTP and verify it in Profile.');
  }
  if (!user.password_hash) {
    fail(400, 'This account has no password yet. Log in with WhatsApp OTP, then set one in Profile → Set Password.');
  }
  if (user.password_locked_until && new Date(user.password_locked_until) > new Date()) {
    fail(429, `Too many wrong passwords. Try again after ${PASSWORD_LOCK_MINUTES} minutes, or log in with WhatsApp OTP.`);
  }

  const ok = await verifyPassword(password.slice(0, 72), user.password_hash);
  const { data: status, error } = await db.rpc('app_password_attempt', {
    p_user_id: user.id, p_ok: ok, p_max_attempts: PASSWORD_MAX_ATTEMPTS, p_lock_minutes: PASSWORD_LOCK_MINUTES,
  });
  check({ error });
  if (status === 'LOCKED') {
    fail(429, `Too many wrong passwords. Try again after ${PASSWORD_LOCK_MINUTES} minutes, or log in with WhatsApp OTP.`);
  }
  if (status !== 'OK') fail(401, 'Incorrect password.');

  res.json({ success: true, isNewUser: false, token: await startSession(req, user), user: publicUser(user) });
}));

router.post('/auth/logout', requireUser, handle(async (req, res) => {
  check(await db.from('app_sessions').update({ revoked_at: new Date().toISOString() }).eq('id', req.sessionId));
  res.json({ success: true });
}));

// Log out every device (for a lost or stolen phone).
router.post('/auth/logout-all', requireUser, handle(async (req, res) => {
  check(await db.from('app_sessions').update({ revoked_at: new Date().toISOString() })
    .eq('user_id', req.user.id).is('revoked_at', null));
  res.json({ success: true });
}));

export default router;
