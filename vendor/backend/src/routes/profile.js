// The logged-in vendor's own account: details, password, email verification.
import crypto from 'crypto';
import express from 'express';
import { db } from '../config/supabase.js';
import { env } from '../config/env.js';
import { check, fail, handle } from '../lib/http.js';
import {
  aadhaar, businessName, optionalEmail, optionalGst, optionalLicence, isMissingColumn, personName, vendorAddress, vendorType,
} from '../lib/ids.js';
import { hashPassword, passwordProblem } from '../lib/password.js';
import { hashEmailCode, hashOtp } from '../lib/token.js';
import { cleanPhone } from '../lib/validate.js';
import { sendOtp } from '../services/whatsapp.js';
import { publicVendor } from '../lib/vendors.js';
import { approvalOf, hasApprovalColumns, missingSteps } from '../lib/approval.js';
import { requireVendor } from '../middleware/auth.js';
import { otpSendLimiter, otpVerifyLimiter } from '../middleware/rateLimits.js';
import { sendEmailCode } from '../services/mailer.js';
import { supabaseSendEmailCode, supabaseVerifyEmailCode } from '../services/supabaseEmailOtp.js';
import { alertAdminsOfSubmission } from '../services/admin-alerts.js';

const EMAIL_CODE_TTL_SECONDS = 10 * 60;
const EMAIL_CODE_RESEND_SECONDS = 60;
const EMAIL_CODE_MAX_PER_HOUR = 5;
const EMAIL_CODE_MAX_ATTEMPTS = 5;

const router = express.Router();

router.get('/me', requireVendor, (req, res) => {
  res.json({ success: true, vendor: publicVendor(req.vendor) });
});

// Only the fields sent are changed. Email and mobile change only after the
// new one is verified: /me/email/send-code + verify, /me/phone/send-otp + verify.
router.patch('/me', requireVendor, handle(async (req, res) => {
  const b = req.body || {};
  const patch = {};
  if (b.fullName !== undefined) patch.full_name = personName(b.fullName);
  if (b.businessName !== undefined) patch.business_name = businessName(b.businessName);
  if (b.vendorType !== undefined) patch.vendor_type = vendorType(b.vendorType);
  if (b.gstNumber !== undefined) patch.gst_number = optionalGst(b.gstNumber);
  if (b.licenceNumber !== undefined) patch.licence_number = optionalLicence(b.licenceNumber);
  if (b.address !== undefined) Object.assign(patch, vendorAddress(b.address));
  if (b.aadhaarNumber !== undefined) patch.aadhaar_last4 = aadhaar(b.aadhaarNumber).slice(-4); // only the last 4 are kept
  if (b.photoUrl !== undefined) {
    // Only a photo this vendor uploaded through POST /uploads.
    const mine = `${env.supabaseUrl}/storage/v1/object/public/${env.mediaBucket}/${req.vendor.id}/`;
    const url = typeof b.photoUrl === 'string' ? b.photoUrl.trim() : '';
    if (url && (!url.startsWith(mine) || url.length > 500 || /[\s"'<>]/.test(url))) fail(400, 'Please upload the business photo again.');
    patch.photo_url = url || null;
  }
  if (b.email !== undefined && (optionalEmail(b.email) || null) !== (req.vendor.email || null)) {
    fail(400, 'Verify the new email with the code we send to it. It changes only after that.');
  }
  if (b.phone !== undefined && cleanPhone(b.phone) !== req.vendor.phone) {
    fail(400, 'Verify the new mobile number with the WhatsApp OTP. It changes only after that.');
  }
  if (!Object.keys(patch).length) return res.json({ success: true, vendor: publicVendor(req.vendor) });

  const { data, error } = await db.from('app_vendors').update(patch).eq('id', req.vendor.id).select('*').single();
  if (isMissingColumn(error)) fail(503, 'Saving this is not available yet. Please try again later.');
  if (error?.code === '23505') fail(409, 'This email is already used by another business account.');
  res.json({ success: true, vendor: publicVendor(check({ data, error })) });
}));

// The vendor sends the finished profile to Passwala. An admin approves it, or
// it opens by itself after the waiting time (lib/approval.js).
router.post('/me/submit', requireVendor, handle(async (req, res) => {
  const v = req.vendor;
  if (!hasApprovalColumns(v)) return res.json({ success: true, vendor: publicVendor(v) });
  const missing = missingSteps(v);
  if (missing.length) fail(400, 'Please complete every step of your profile first.');
  if (approvalOf(v).state !== 'incomplete') return res.json({ success: true, vendor: publicVendor(v) });
  const data = check(await db.from('app_vendors').update({ submitted_at: new Date().toISOString() })
    .eq('id', v.id).select('*').single());
  // Tell the admins on WhatsApp (one-tap approve). Never delays or fails the submit.
  alertAdminsOfSubmission(data);
  res.json({ success: true, vendor: publicVendor(data) });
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

// Body { email } (optional): a NEW email. The code goes there and the account
// keeps the old email until it is verified. Without it: the email on the account.
async function targetEmail(req) {
  const asked = optionalEmail(req.body?.email);
  if (!asked || asked === req.vendor.email) {
    if (!req.vendor.email) fail(400, 'Enter your email address.');
    return { email: req.vendor.email, isChange: false };
  }
  const taken = check(await db.from('app_vendors').select('id').eq('email', asked).neq('id', req.vendor.id).is('owner_id', null).maybeSingle());
  if (taken) fail(409, 'This email is already used by another business account.');
  return { email: asked, isChange: true };
}

// Mail a 6 digit code.
router.post('/me/email/send-code', requireVendor, otpSendLimiter, handle(async (req, res) => {
  const { email, isChange } = await targetEmail(req);
  if (!isChange && req.vendor.email_verified_at) return res.json({ success: true, alreadyVerified: true });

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
  const { email } = await targetEmail(req);

  // Code is right: this email goes on the account, verified.
  const saveVerified = async () => {
    const { data, error } = await db.from('app_vendors')
      .update({ email, email_verified_at: new Date().toISOString() })
      .eq('id', req.vendor.id).select('*').single();
    if (error?.code === '23505') fail(409, 'This email is already used by another business account.');
    return check({ data, error });
  };

  if (env.emailCodesVia === 'supabase') {
    const problem = await supabaseVerifyEmailCode(email, code);
    if (problem) fail(problem.status, problem.message);
    return res.json({ success: true, vendor: publicVendor(await saveVerified()) });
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

  res.json({ success: true, vendor: publicVendor(await saveVerified()) });
}));

// ---- change mobile number: WhatsApp OTP to the NEW number first.
const PHONE_OTP_TTL_SECONDS = 5 * 60;
const PHONE_OTP_LOCK_MINUTES = 30;

async function newPhone(req) {
  const phone = cleanPhone(req.body?.phone);
  if (!phone) fail(400, 'Enter a valid 10 digit mobile number.');
  if (phone === req.vendor.phone) fail(400, 'This is already your mobile number.');
  const taken = check(await db.from('app_vendors').select('id').eq('phone', phone).is('owner_id', null).maybeSingle());
  if (taken) fail(409, 'This mobile number already has a business account.');
  return phone;
}

router.post('/me/phone/send-otp', requireVendor, otpSendLimiter, handle(async (req, res) => {
  const phone = await newPhone(req);
  const code = env.otpTestCode || crypto.randomInt(100000, 1000000).toString();
  const { data: status, error } = await db.rpc('app_vendor_otp_issue', {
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
    console.error('vendor change-phone OTP error:', err.message);
    await db.from('app_vendor_otp_codes').update({ code_hash: null, last_sent_at: new Date(0).toISOString() }).eq('phone', phone);
    fail(502, 'Could not send the OTP right now. Please try again.');
  }
  const payload = { success: true, phone, expiresInSeconds: PHONE_OTP_TTL_SECONDS };
  if (result.provider === 'mock' && !env.isProduction) payload.otp = code; // local testing only
  res.json(payload);
}));

router.post('/me/phone/verify', requireVendor, otpVerifyLimiter, handle(async (req, res) => {
  const phone = await newPhone(req);
  const code = String(req.body?.otp ?? '').trim();
  if (!/^\d{6}$/.test(code)) fail(400, 'Enter the 6 digit OTP.');
  const { data: status, error } = await db.rpc('app_vendor_otp_check', {
    p_phone: phone, p_hash: hashOtp(phone, code), p_max_attempts: 5, p_lock_minutes: PHONE_OTP_LOCK_MINUTES,
  });
  check({ error });
  if (status === 'NO_CODE') fail(400, 'No OTP found. Please request a new one.');
  if (status === 'EXPIRED') fail(400, 'OTP expired. Please request a new one.');
  if (status === 'LOCKED') fail(429, `Too many wrong OTPs. Please try again after ${PHONE_OTP_LOCK_MINUTES} minutes.`);
  if (status !== 'OK') fail(400, 'Incorrect OTP. Please try again.');

  const { data, error: upErr } = await db.from('app_vendors').update({ phone }).eq('id', req.vendor.id).select('*').single();
  if (upErr?.code === '23505') fail(409, 'This mobile number already has a business account.');
  res.json({ success: true, vendor: publicVendor(check({ data, error: upErr })) });
}));

// ---------------------------------------------------------------- delete account
// Play Store rule: an account made in the app can be deleted in the app.
// A WhatsApp code to the business's own number confirms it.
const deleteHash = (phone, code) => hashOtp(phone, `delete:${code}`);

router.post('/me/delete/send-code', requireVendor, otpSendLimiter, handle(async (req, res) => {
  const phone = req.vendor.phone;
  if (!phone) fail(400, 'Add a mobile number first.');
  const code = env.otpTestCode || crypto.randomInt(100000, 1000000).toString();
  const { data: status, error } = await db.rpc('app_vendor_otp_issue', {
    p_phone: phone, p_hash: deleteHash(phone, code), p_ttl_seconds: PHONE_OTP_TTL_SECONDS,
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
    console.error('vendor delete-account OTP error:', err.message);
    await db.from('app_vendor_otp_codes').update({ code_hash: null, last_sent_at: new Date(0).toISOString() }).eq('phone', phone);
    fail(502, 'Could not send the code right now. Please try again.');
  }
  const payload = { success: true, via: 'whatsapp', to: `+91 ${phone.slice(-10, -8)}******${phone.slice(-2)}`, expiresInSeconds: PHONE_OTP_TTL_SECONDS };
  if (result.provider === 'mock' && !env.isProduction) payload.otp = code; // local testing only
  res.json(payload);
}));

router.delete('/me', requireVendor, otpVerifyLimiter, handle(async (req, res) => {
  const v = req.vendor;
  const code = String(req.body?.otp ?? '').trim();
  if (!/^\d{6}$/.test(code)) fail(400, 'Enter the 6 digit code.');
  const { data: status, error } = await db.rpc('app_vendor_otp_check', {
    p_phone: v.phone, p_hash: deleteHash(v.phone, code), p_max_attempts: 5, p_lock_minutes: PHONE_OTP_LOCK_MINUTES,
  });
  check({ error });
  if (status === 'NO_CODE') fail(400, 'No code found. Please send a new code.');
  if (status === 'EXPIRED') fail(400, 'Code expired. Please send a new code.');
  if (status === 'LOCKED') fail(429, `Too many wrong codes. Please try again after ${PHONE_OTP_LOCK_MINUTES} minutes.`);
  if (status !== 'OK') fail(400, 'Incorrect code. Please try again.');

  await removeVendor(v.id);
  res.json({ success: true });
}));

/** Deletes a business account. */
async function removeVendor(vendorId) {
  // Customers stop seeing the business at once. Past orders stay with the
  // customers who placed them, without the business's personal details.
  for (const table of ['app_shops', 'app_services', 'app_events']) {
    check(await db.from(table).update({ is_active: false }).eq('vendor_id', vendorId));
  }
  // Removes the account, its sessions, documents and payout details.
  check(await db.from('app_vendors').delete().eq('id', vendorId));
}

// Delete on the website, without the app (Play Store rule). Unknown numbers
// get the same answer, so the page does not tell who has an account.
const WEB_DELETE_SENT = 'If a Passwala Business account uses this number, we sent a code to it on WhatsApp.';

router.post('/web/delete/send-code', otpSendLimiter, handle(async (req, res) => {
  const phone = cleanPhone(req.body?.phone);
  if (!phone) fail(400, 'Enter a valid 10 digit mobile number.');
  const vendor = check(await db.from('app_vendors').select('id').eq('phone', phone).is('owner_id', null).maybeSingle());
  if (!vendor) return res.json({ success: true, message: WEB_DELETE_SENT });
  const code = env.otpTestCode || crypto.randomInt(100000, 1000000).toString();
  const { data: status, error } = await db.rpc('app_vendor_otp_issue', {
    p_phone: phone, p_hash: deleteHash(phone, code), p_ttl_seconds: PHONE_OTP_TTL_SECONDS,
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
    console.error('vendor web delete OTP error:', err.message);
    await db.from('app_vendor_otp_codes').update({ code_hash: null, last_sent_at: new Date(0).toISOString() }).eq('phone', phone);
    fail(502, 'Could not send the code right now. Please try again.');
  }
  res.json({ success: true, message: WEB_DELETE_SENT, ...(result.provider === 'mock' && !env.isProduction ? { otp: code } : {}) });
}));

router.post('/web/delete/confirm', otpVerifyLimiter, handle(async (req, res) => {
  const phone = cleanPhone(req.body?.phone);
  const code = String(req.body?.otp ?? '').trim();
  if (!phone || !/^\d{6}$/.test(code)) fail(400, 'Enter the mobile number and the 6 digit code.');
  const { data: status, error } = await db.rpc('app_vendor_otp_check', {
    p_phone: phone, p_hash: deleteHash(phone, code), p_max_attempts: 5, p_lock_minutes: PHONE_OTP_LOCK_MINUTES,
  });
  check({ error });
  if (status === 'EXPIRED') fail(400, 'Code expired. Please send a new code.');
  if (status === 'LOCKED') fail(429, `Too many wrong codes. Please try again after ${PHONE_OTP_LOCK_MINUTES} minutes.`);
  if (status !== 'OK') fail(400, 'Incorrect code. Please try again.');
  const vendor = check(await db.from('app_vendors').select('id').eq('phone', phone).maybeSingle());
  if (vendor) await removeVendor(vendor.id);
  res.json({ success: true });
}));

export default router;
