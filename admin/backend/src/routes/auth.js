// Admin login (email + password, then a WhatsApp code), logout, own profile
// and the admin team.
import crypto from 'crypto';
import express from 'express';
import { rateLimit } from 'express-rate-limit';
import { db } from '../config/supabase.js';
import { env } from '../config/env.js';
import { check, fail, handle } from '../lib/http.js';
import { hashPassword, passwordProblem, verifyPassword } from '../lib/password.js';
import { createToken, TOKEN_TTL_SECONDS } from '../lib/token.js';
import { cleanText, requireUuid } from '../lib/validate.js';
import { requireAdmin, requireOwner } from '../middleware/auth.js';
import { audit } from '../services/audit.js';
import { loginCodeActive, securitySettings } from '../lib/settings.js';
import { sendOtp, sendWhatsAppMessage, whatsappConfig } from '../services/whatsapp.js';

const router = express.Router();
const MAX_ATTEMPTS = 5;
const LOCK_MINUTES = 15;
const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;

const loginLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 20,
  standardHeaders: true,
  legacyHeaders: false,
  handler: (req, res) => res.status(429).json({ success: false, error: 'Too many login attempts. Try again in 15 minutes.' }),
});

export const publicAdmin = (a) => ({
  id: a.id,
  email: a.email,
  name: a.full_name,
  role: a.role,
  isActive: a.is_active,
  lastLoginAt: a.last_login_at,
  createdAt: a.created_at,
});

const cleanEmail = (v) => {
  const e = String(v ?? '').trim().toLowerCase();
  return EMAIL_RE.test(e) && e.length <= 120 ? e : null;
};

/** Creates the first owner from ADMIN_EMAIL / ADMIN_PASSWORD, once. */
async function bootstrapOwner(email, password) {
  if (!env.bootstrapEmail || !env.bootstrapPassword || email !== env.bootstrapEmail) return null;
  const { count, error } = await db.from('app_admins').select('id', { count: 'exact', head: true });
  check({ data: null, error });
  if (count > 0 || password !== env.bootstrapPassword || passwordProblem(password)) return null;
  const row = check(await db.from('app_admins').insert({
    email, full_name: 'Passwala Owner', role: 'owner', password_hash: await hashPassword(password),
  }).select('*').single());
  return row;
}

router.post('/auth/login', loginLimiter, handle(async (req, res) => {
  const email = cleanEmail(req.body?.email);
  const password = typeof req.body?.password === 'string' ? req.body.password : '';
  if (!email || !password) fail(400, 'Enter your email and password.');

  let admin = check(await db.from('app_admins').select('*').eq('email', email).maybeSingle());
  if (!admin) admin = await bootstrapOwner(email, password);
  if (!admin || !admin.is_active) fail(401, 'Email or password is not right.');
  if (admin.password_locked_until && new Date(admin.password_locked_until) > new Date()) {
    fail(429, 'Too many wrong passwords. Try again in 15 minutes.');
  }
  const good = await verifyPassword(password, admin.password_hash);
  await db.rpc('app_admin_password_attempt', {
    p_admin_id: admin.id, p_ok: good, p_max_attempts: MAX_ATTEMPTS, p_lock_minutes: LOCK_MINUTES,
  });
  if (!good) {
    if ((admin.password_failed ?? 0) + 1 >= MAX_ATTEMPTS) {
      alertOwner(`Passwala Admin: ${MAX_ATTEMPTS} wrong passwords for ${admin.email}. Login is locked for ${LOCK_MINUTES} minutes.`);
    }
    fail(401, 'Email or password is not right.');
  }

  // Second step: a code on WhatsApp, when login code numbers are set.
  const security = await securitySettings();
  const provider = (await whatsappConfig()).provider;
  // Test mode still asks for the (fixed) code, even if no WhatsApp provider is set.
  if (!loginCodeActive(security, env.otpTestCode ? 'test' : provider, env.isProduction)) return res.json(await openSession(req, admin));

  const code = env.otpTestCode || String(crypto.randomInt(0, 1_000_000)).padStart(6, '0');
  const id = crypto.randomUUID();
  check(await db.from('app_admin_login_codes').insert({
    id,
    admin_id: admin.id,
    code_hash: hashCode(id, code),
    device: cleanText(req.get('user-agent'), 200),
    expires_at: new Date(Date.now() + CODE_MINUTES * 60 * 1000).toISOString(),
  }));
  const sentTo = [];
  for (const phone of security.otpPhones) {
    try {
      await sendOtp(phone, code, 'Passwala Admin login');
      sentTo.push(maskPhone(phone));
    } catch (err) {
      console.error('admin login code not sent:', err.message);
    }
  }
  if (!sentTo.length) fail(502, 'Could not send the login code on WhatsApp. Try again in a minute.');
  const mock = !env.isProduction && provider === 'mock' && !env.otpTestCode;
  res.json({ success: true, needCode: true, challengeId: id, sentTo, ...(mock ? { devCode: code } : {}) });
}));

// Second step of the login: the 6 digit code from WhatsApp.
router.post('/auth/verify-code', loginLimiter, handle(async (req, res) => {
  const id = String(req.body?.challengeId ?? '');
  const code = String(req.body?.code ?? '').replace(/\D/g, '');
  if (!/^[0-9a-f-]{36}$/i.test(id) || code.length !== 6) fail(400, 'Enter the 6 digit code.');
  const row = check(await db.from('app_admin_login_codes').select('*').eq('id', id).maybeSingle());
  const expired = 'This code has expired. Log in again to get a new code.';
  if (!row || row.used_at || new Date(row.expires_at) < new Date() || row.attempts >= CODE_TRIES) fail(400, expired);

  const given = Buffer.from(hashCode(id, code));
  const saved = Buffer.from(row.code_hash);
  if (given.length !== saved.length || !crypto.timingSafeEqual(given, saved)) {
    await db.from('app_admin_login_codes').update({ attempts: row.attempts + 1 }).eq('id', id);
    fail(400, row.attempts + 1 >= CODE_TRIES ? 'Too many wrong codes. Log in again.' : 'Wrong code. Check WhatsApp and try again.');
  }
  // Each code works once, also when two tabs send it together.
  const used = check(await db.from('app_admin_login_codes').update({ used_at: new Date().toISOString() })
    .eq('id', id).is('used_at', null).select('id'));
  if (!used.length) fail(400, expired);

  const admin = check(await db.from('app_admins').select('*').eq('id', row.admin_id).maybeSingle());
  if (!admin || !admin.is_active) fail(401, 'Email or password is not right.');
  res.json(await openSession(req, admin));
}));

const CODE_MINUTES = 5;
const CODE_TRIES = 5;
const hashCode = (id, code) => crypto.createHmac('sha256', env.jwtSecret).update(`${id}:${code}`).digest('hex');
const maskPhone = (p) => `+91 ${p.slice(0, 2)}******${p.slice(-2)}`;

/** "Chrome on Windows" from a browser's user-agent. */
function deviceName(ua = '') {
  const browser = /Edg\//.test(ua) ? 'Edge' : /OPR\/|Opera/.test(ua) ? 'Opera' : /Chrome\//.test(ua) ? 'Chrome'
    : /Firefox\//.test(ua) ? 'Firefox' : /Safari\//.test(ua) ? 'Safari' : 'a browser';
  const os = /Android/.test(ua) ? 'Android' : /iPhone|iPad/.test(ua) ? 'iPhone' : /Windows/.test(ua) ? 'Windows'
    : /Mac OS X/.test(ua) ? 'Mac' : /Linux/.test(ua) ? 'Linux' : 'unknown device';
  return `${browser} on ${os}`;
}

const nowInIndia = () => new Date().toLocaleString('en-IN', { timeZone: 'Asia/Kolkata', dateStyle: 'medium', timeStyle: 'short' });

/** WhatsApp alert to the alert numbers. Never fails or slows the request. */
function alertOwner(text) {
  securitySettings()
    .then((s) => Promise.all(s.alertPhones.map((phone) => sendWhatsAppMessage(phone, text)
      .catch((err) => console.error('admin alert not sent:', err.message)))))
    .catch((err) => console.error('admin alert not sent:', err.message));
}

/** Logs the admin in: a new session and token, plus a login alert. */
async function openSession(req, admin) {
  const session = check(await db.from('app_admin_sessions').insert({
    admin_id: admin.id,
    device: cleanText(req.get('user-agent'), 200),
    expires_at: new Date(Date.now() + TOKEN_TTL_SECONDS * 1000).toISOString(),
  }).select('id').single());
  req.admin = admin;
  await audit(req, 'login', 'admin', admin.id);
  alertOwner(`Passwala Admin login: ${admin.email} logged in on ${nowInIndia()} from ${deviceName(req.get('user-agent'))}. `
    + 'Not you? Open the admin panel and change the password now.');
  return { success: true, token: createToken(admin.id, session.id), admin: publicAdmin(admin) };
}

router.post('/auth/logout', requireAdmin, handle(async (req, res) => {
  await db.from('app_admin_sessions').update({ revoked_at: new Date().toISOString() }).eq('id', req.sessionId);
  res.json({ success: true });
}));

router.get('/me', requireAdmin, (req, res) => res.json({ success: true, admin: publicAdmin(req.admin) }));

router.patch('/me/password', requireAdmin, handle(async (req, res) => {
  const { currentPassword, newPassword } = req.body ?? {};
  if (!(await verifyPassword(String(currentPassword ?? ''), req.admin.password_hash))) fail(400, 'Current password is not right.');
  const problem = passwordProblem(newPassword);
  if (problem) fail(400, problem);
  check(await db.from('app_admins').update({ password_hash: await hashPassword(newPassword) }).eq('id', req.admin.id));
  // Log out every other browser.
  await db.from('app_admin_sessions').update({ revoked_at: new Date().toISOString() })
    .eq('admin_id', req.admin.id).neq('id', req.sessionId).is('revoked_at', null);
  await audit(req, 'change_password', 'admin', req.admin.id);
  res.json({ success: true });
}));

// ---------------------------------------------------------------- admin team
router.get('/admins', requireAdmin, requireOwner, handle(async (req, res) => {
  const rows = check(await db.from('app_admins').select('*').order('created_at'));
  res.json({ success: true, admins: rows.map(publicAdmin) });
}));

router.post('/admins', requireAdmin, requireOwner, handle(async (req, res) => {
  const email = cleanEmail(req.body?.email);
  const name = cleanText(req.body?.name, 80);
  const role = req.body?.role === 'owner' ? 'owner' : 'staff';
  if (!email) fail(400, 'Enter a valid email.');
  if (!name || name.length < 2) fail(400, 'Enter a name.');
  const problem = passwordProblem(req.body?.password);
  if (problem) fail(400, problem);
  const { data, error } = await db.from('app_admins').insert({
    email, full_name: name, role, password_hash: await hashPassword(req.body.password),
  }).select('*').single();
  if (error?.code === '23505') fail(409, 'An admin with this email already exists.');
  const row = check({ data, error });
  await audit(req, 'add_admin', 'admin', row.id, { email, role });
  res.json({ success: true, admin: publicAdmin(row) });
}));

router.patch('/admins/:id', requireAdmin, requireOwner, handle(async (req, res) => {
  const id = requireUuid(req.params.id, 'Admin');
  if (id === req.admin.id) fail(400, 'You cannot change your own access here.');
  const patch = {};
  if (typeof req.body?.isActive === 'boolean') patch.is_active = req.body.isActive;
  if (['owner', 'staff'].includes(req.body?.role)) patch.role = req.body.role;
  if (!Object.keys(patch).length) fail(400, 'Nothing to change.');
  const row = check(await db.from('app_admins').update(patch).eq('id', id).select('*').maybeSingle());
  if (!row) fail(404, 'Admin not found.');
  if (patch.is_active === false) {
    await db.from('app_admin_sessions').update({ revoked_at: new Date().toISOString() }).eq('admin_id', id).is('revoked_at', null);
  }
  await audit(req, 'update_admin', 'admin', id, patch);
  res.json({ success: true, admin: publicAdmin(row) });
}));

router.get('/audit', requireAdmin, handle(async (req, res) => {
  const rows = check(await db.from('app_admin_audit').select('*').order('created_at', { ascending: false }).limit(100));
  res.json({ success: true, entries: rows });
}));

export default router;
