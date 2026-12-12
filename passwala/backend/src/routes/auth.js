// Login with WhatsApp OTP, and logout.
import express from 'express';
import { db } from '../config/supabase.js';
import { check, fail, handle } from '../lib/http.js';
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

const OTP_TTL_SECONDS = 5 * 60;
const OTP_RESEND_SECONDS = 60;
const OTP_MAX_PER_HOUR = 5;        // OTPs one phone can receive per hour
const OTP_MAX_ATTEMPTS = 5;        // wrong guesses before the phone is locked
const OTP_LOCK_MINUTES = 30;

const router = express.Router();
router.post('/auth/send-otp', otpSendLimiter, handle(async (req, res) => {
  const phone = cleanPhone(req.body?.phone);
  if (!phone) fail(400, 'Enter a valid 10 digit mobile number.');

  const code = crypto.randomInt(100000, 1000000).toString();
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
  if (user && !user.is_active) fail(403, 'This account has been deactivated.');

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
    expires_at: new Date(Date.now() + TOKEN_TTL_SECONDS * 1000).toISOString(),
  }).select('id').single());

  res.json({ success: true, isNewUser, token: createToken(user.id, session.id), user: publicUser(user) });
}));

// Log out this device.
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
