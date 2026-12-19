// Team members (staff) of a business account: list, add, change role or
// permissions, remove. Only the owner's approved account can manage them.
import express from 'express';
import { db } from '../config/supabase.js';
import { check, fail, handle } from '../lib/http.js';
import { cleanPhone, cleanText, isUuid } from '../lib/validate.js';
import { requireApproved } from '../middleware/auth.js';

const router = express.Router();
router.use('/team', requireApproved);

const ROLES = ['manager', 'cashier', 'operations', 'support', 'custom'];
const PERMISSIONS = ['dashboard', 'productsInventory', 'ordersAppointments', 'eventsTickets', 'finance', 'analytics', 'communications'];
const MAX_MEMBERS = 50;
const SELECT = 'id, name, email, phone, role, permissions, status, created_at';

function summary(row) {
  return {
    id: row.id,
    name: row.name,
    email: row.email || '',
    phone: row.phone || '',
    role: row.role,
    permissions: row.permissions || [],
    status: row.status,
    createdAt: row.created_at,
  };
}

function cleanRole(v) {
  if (!ROLES.includes(v)) fail(400, 'Choose a valid role.');
  return v;
}

function cleanPermissions(v) {
  if (!Array.isArray(v)) fail(400, 'Choose what this member can access.');
  const list = [...new Set(v)];
  if (list.some((p) => !PERMISSIONS.includes(p))) fail(400, 'One of the permissions is not valid.');
  return list;
}

function cleanEmail(v) {
  const e = cleanText(v, 120);
  if (!e) return null;
  const lower = e.toLowerCase();
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(lower)) fail(400, 'Enter a valid email address.');
  return lower;
}

const missingTable = (error) => error && (error.code === '42P01' || error.code === 'PGRST205');
function tableError(error) {
  if (missingTable(error)) fail(503, 'Team is not turned on yet. Run the team members SQL migration in your database.');
  return error;
}

router.get('/team', handle(async (req, res) => {
  const { data, error } = await db.from('app_team_members').select(SELECT)
    .eq('vendor_id', req.vendor.id).order('created_at', { ascending: true });
  tableError(error);
  res.json({ success: true, members: check({ data, error }).map(summary) });
}));

router.post('/team', handle(async (req, res) => {
  const name = cleanText(req.body?.name, 80);
  if (!name || name.length < 2) fail(400, 'Enter the staff member name.');
  const phone = cleanPhone(req.body?.phone);
  if (!phone) fail(400, 'Enter a valid 10-digit mobile number.');
  const role = cleanRole(req.body?.role);
  const permissions = cleanPermissions(req.body?.permissions);
  const email = cleanEmail(req.body?.email);

  const count = await db.from('app_team_members').select('id', { count: 'exact', head: true })
    .eq('vendor_id', req.vendor.id);
  tableError(count.error);
  if ((count.count ?? 0) >= MAX_MEMBERS) fail(400, `You can add up to ${MAX_MEMBERS} team members.`);

  const { data, error } = await db.from('app_team_members').insert({
    vendor_id: req.vendor.id, name, email, phone, role, permissions,
  }).select(SELECT).single();
  tableError(error);
  res.status(201).json({ success: true, member: summary(check({ data, error })) });
}));

router.patch('/team/:id', handle(async (req, res) => {
  const id = req.params.id;
  if (!isUuid(id)) fail(400, 'Team member is invalid.');
  const patch = { updated_at: new Date().toISOString() };
  if (req.body?.role !== undefined) patch.role = cleanRole(req.body.role);
  if (req.body?.permissions !== undefined) patch.permissions = cleanPermissions(req.body.permissions);
  const { data, error } = await db.from('app_team_members').update(patch)
    .eq('id', id).eq('vendor_id', req.vendor.id).select(SELECT).maybeSingle();
  tableError(error);
  const row = check({ data, error });
  if (!row) fail(404, 'Team member not found.');
  res.json({ success: true, member: summary(row) });
}));

router.delete('/team/:id', handle(async (req, res) => {
  const id = req.params.id;
  if (!isUuid(id)) fail(400, 'Team member is invalid.');
  const { data, error } = await db.from('app_team_members').delete()
    .eq('id', id).eq('vendor_id', req.vendor.id).select('id').maybeSingle();
  tableError(error);
  check({ data: null, error });
  if (!data) fail(404, 'Team member not found.');
  res.json({ success: true });
}));

export default router;
