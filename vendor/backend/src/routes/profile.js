// The logged-in vendor's own account: details, password, email verification.
import crypto from 'crypto';
import express from 'express';
import { db } from '../config/supabase.js';
import { env } from '../config/env.js';
import { check, fail, handle } from '../lib/http.js';
import {
  businessName, optionalEmail, optionalGst, optionalLicence, personName, vendorType,
} from '../lib/ids.js';
import { hashPassword, passwordProblem } from '../lib/password.js';
import { hashEmailCode } from '../lib/token.js';
import { publicVendor } from '../lib/vendors.js';
import { requireVendor } from '../middleware/auth.js';
import { otpSendLimiter, otpVerifyLimiter } from '../middleware/rateLimits.js';
import { sendEmailCode } from '../services/mailer.js';
import { supabaseSendEmailCode, supabaseVerifyEmailCode } from '../services/supabaseEmailOtp.js';

const EMAIL_CODE_TTL_SECONDS = 10 * 60;
const EMAIL_CODE_RESEND_SECONDS = 60;
const EMAIL_CODE_MAX_PER_HOUR = 5;
const EMAIL_CODE_MAX_ATTEMPTS = 5;

const router = express.Router();

router.get('/me', requireVendor, (req, res) => {
  res.json({ success: true, vendor: publicVendor(req.vendor) });
});

// Only the fields sent are changed. A new email must be verified again.
router.patch('/me', requireVendor, handle(async (req, res) => {
  const b = req.body || {};
  const patch = {};
  if (b.fullName !== undefined) patch.full_name = personName(b.fullName);
  if (b.businessName !== undefined) patch.business_name = businessName(b.businessName);
  if (b.vendorType !== undefined) patch.vendor_type = vendorType(b.vendorType);
  if (b.gstNumber !== undefined) patch.gst_number = optionalGst(b.gstNumber);
  if (b.licenceNumber !== undefined) patch.licence_number = optionalLicence(b.licenceNumber);
  if (b.email !== undefined) {
    const email = optionalEmail(b.email);
    if (email !== req.vendor.email) {
      if (email) {
        const taken = check(await db.from('app_vendors').select('id').eq('email', email).neq('id', req.vendor.id).maybeSingle());
        if (taken) fail(409, 'This email is already used by another business account.');
      }
      patch.email = email;
      patch.email_verified_at = null;
    }
  }
  if (!Object.keys(patch).length) fail(400, 'Nothing to update.');

  const { data, error } = await db.from('app_vendors').update(patch).eq('id', req.vendor.id).select('*').single();
  if (error?.code === '23505') fail(409, 'This email is already used by another business account.');
  res.json({ success: true, vendor: publicVendor(check({ data, error })) });
}));

// Set or change the password used for email login.
router.post('/me/password', requireVendor, handle(async (req, res) => {
  const problem = passwordProblem(req.body?.password);
  if (problem) fail(400, problem);
  if (!req.vendor.email) fail(400, 'Add your email in Account first, then set a password.');
  // Email login stays closed until the email is verified, so this is safe early.
  const data = check(await db.from('app_vendors').update({
    password_hash: await hashPassword(req.body.password),
    password_failed: 0,
    password_locked_until: null,
  }).eq('id', req.vendor.id).select('*').single());
  res.json({ success: true, vendor: publicVendor(data) });
}));

// Mail a 6 digit code to the vendor's email.
router.post('/me/email/send-code', requireVendor, otpSendLimiter, handle(async (req, res) => {
  const email = req.vendor.email;
  if (!email) fail(400, 'Add your email in Account first.');
  if (req.vendor.email_verified_at) return res.json({ success: true, alreadyVerified: true });

  if (env.emailCodesVia === 'supabase') {
    const problem = await supabaseSendEmailCode(email);
    if (problem) fail(problem.status, problem.message);
    return res.json({ success: true, email, expiresInSeconds: EMAIL_CODE_TTL_SECONDS });
  }

  const code = String(crypto.randomInt(0, 1_000_000)).padStart(6, '0');
  const { data: status, error } = await db.rpc('app_vendor_email_code_issue', {
    p_vendor_id: req.vendor.id, p_email: email, p_hash: hashEmailCode(req.vendor.id, email, code),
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
    console.error('vendor email code send failed:', err.message);
    await db.from('app_vendor_email_codes').update({ code_hash: null, last_sent_at: new Date(0).toISOString() })
      .eq('vendor_id', req.vendor.id);
    fail(502, 'Could not send the email right now. Please try again later.');
  }
  const payload = { success: true, email, expiresInSeconds: EMAIL_CODE_TTL_SECONDS };
  if (result.provider === 'mock' && !env.isProduction) payload.code = code; // local testing only
  res.json(payload);
}));

router.post('/me/email/verify', requireVendor, otpVerifyLimiter, handle(async (req, res) => {
  const code = String(req.body?.code ?? '').trim();
  if (!/^\d{6}$/.test(code)) fail(400, 'Enter the 6 digit code from the email.');
  const email = req.vendor.email;
  if (!email) fail(400, 'Add your email in Account first.');

  if (env.emailCodesVia === 'supabase') {
    const problem = await supabaseVerifyEmailCode(email, code);
    if (problem) fail(problem.status, problem.message);
    const vendor = check(await db.from('app_vendors').update({ email_verified_at: new Date().toISOString() })
      .eq('id', req.vendor.id).eq('email', email).select('*').maybeSingle());
    if (!vendor) fail(400, 'Your email changed. Please send a new code.');
    return res.json({ success: true, vendor: publicVendor(vendor) });
  }

  const { data: status, error } = await db.rpc('app_vendor_email_code_check', {
    p_vendor_id: req.vendor.id, p_email: email, p_hash: hashEmailCode(req.vendor.id, email, code),
    p_max_attempts: EMAIL_CODE_MAX_ATTEMPTS,
  });
  check({ error });
  if (status === 'NO_CODE' || status === 'EMAIL_CHANGED') fail(400, 'No code found. Please send a new code.');
  if (status === 'EXPIRED') fail(400, 'Code expired. Please send a new code.');
  if (status === 'TOO_MANY') fail(429, 'Too many wrong codes. Please send a new code.');
  if (status !== 'OK') fail(400, 'Incorrect code. Please try again.');

  const vendor = check(await db.from('app_vendors').select('*').eq('id', req.vendor.id).single());
  res.json({ success: true, vendor: publicVendor(vendor) });
}));

export default router;
