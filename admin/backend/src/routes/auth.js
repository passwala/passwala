// Admin login (email + password), logout, own profile and the admin team.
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
  if (!good) fail(401, 'Email or password is not right.');

  const session = check(await db.from('app_admin_sessions').insert({
    admin_id: admin.id,
    device: cleanText(req.get('user-agent'), 200),
    expires_at: new Date(Date.now() + TOKEN_TTL_SECONDS * 1000).toISOString(),
  }).select('id').single());
  req.admin = admin;
  await audit(req, 'login', 'admin', admin.id);
  res.json({ success: true, token: createToken(admin.id, session.id), admin: publicAdmin(admin) });
}));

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
