// Support requests, reviews, categories and messages to customers.
import express from 'express';
import { db } from '../config/supabase.js';
import { check, fail, handle } from '../lib/http.js';
import { listed, pageOf } from '../lib/query.js';
import { cleanText, isUuid, requireUuid, TARGET_TABLES } from '../lib/validate.js';
import { audit } from '../services/audit.js';
import { notify } from '../services/notify.js';

const router = express.Router();

// ------------------------------------------------------------ support tickets
const TICKET = 'id, reference, subject, description, status, admin_reply, created_at, updated_at, user:app_users(id, full_name, phone, email)';

router.get('/tickets', handle(async (req, res) => {
  const p = pageOf(req);
  let q = db.from('app_support_tickets').select(TICKET, { count: 'exact' }).order('created_at', { ascending: false });
  const s = String(req.query.status || '');
  if (s === 'unresolved') q = q.neq('status', 'resolved');
  else if (['open', 'in_progress', 'resolved'].includes(s)) q = q.eq('status', s);
  const out = await listed(q, p);
  res.json({ success: true, tickets: out.rows, total: out.total, page: out.page, limit: out.limit });
}));

router.patch('/tickets/:id', handle(async (req, res) => {
  const id = requireUuid(req.params.id, 'Request');
  const patch = {};
  const status = req.body?.status;
  if (status !== undefined) {
    if (!['open', 'in_progress', 'resolved'].includes(status)) fail(400, 'Status must be open, in_progress or resolved.');
    patch.status = status;
  }
  const reply = cleanText(req.body?.reply, 1000);
  if (reply) patch.admin_reply = reply;
  if (!Object.keys(patch).length) fail(400, 'Nothing to change.');
  const ticket = check(await db.from('app_support_tickets').update(patch).eq('id', id).select(TICKET).maybeSingle());
  if (!ticket) fail(404, 'Request not found.');
  if (reply || status === 'resolved') {
    await notify(ticket.user.id,
      status === 'resolved' ? `Request ${ticket.reference} resolved` : `Reply on ${ticket.reference}`,
      reply || 'Your support request is resolved. Thank you for your patience.',
      'general', { ticketId: ticket.id });
  }
  await audit(req, 'update_ticket', 'ticket', id, { reference: ticket.reference, ...patch });
  res.json({ success: true, ticket });
}));

// -------------------------------------------------------------------- reviews
router.get('/reviews', handle(async (req, res) => {
  const p = pageOf(req);
  let q = db.from('app_reviews').select('id, target_type, target_id, rating, title, comment, created_at, user:app_users(id, full_name, phone)',
    { count: 'exact' }).order('created_at', { ascending: false });
  const rating = parseInt(req.query.rating, 10);
  if (rating >= 1 && rating <= 5) q = q.eq('rating', rating);
  if (TARGET_TABLES[req.query.type]) q = q.eq('target_type', req.query.type);
  const out = await listed(q, p);
  // Name of what was reviewed, looked up per type.
  const names = {};
  for (const [type, table] of Object.entries(TARGET_TABLES)) {
    const ids = [...new Set(out.rows.filter((r) => r.target_type === type).map((r) => r.target_id))];
    if (!ids.length) continue;
    const col = type === 'event' ? 'title' : 'name';
    for (const row of check(await db.from(table).select(`id, ${col}`).in('id', ids))) names[row.id] = row[col];
  }
  const reviews = out.rows.map((r) => ({ ...r, targetName: names[r.target_id] ?? null }));
  res.json({ success: true, reviews, total: out.total, page: out.page, limit: out.limit });
}));

router.delete('/reviews/:id', handle(async (req, res) => {
  const id = requireUuid(req.params.id, 'Review');
  // The rating of the shop / service updates itself (database trigger).
  const row = check(await db.from('app_reviews').delete().eq('id', id).select('id, target_type, target_id, rating, comment').maybeSingle());
  if (!row) fail(404, 'Review not found.');
  await audit(req, 'delete_review', 'review', id, row);
  res.json({ success: true });
}));

// ----------------------------------------------------------------- categories
const CATEGORY = 'id, kind, name, icon, sort_order, is_active';
const ICON_RE = /^[a-z0-9_]{2,40}$/;

router.get('/categories', handle(async (req, res) => {
  let q = db.from('app_categories').select(CATEGORY).order('kind').order('sort_order').order('name');
  if (['shop', 'service', 'event'].includes(req.query.kind)) q = q.eq('kind', req.query.kind);
  res.json({ success: true, categories: check(await q) });
}));

function categoryPatch(b, creating) {
  const out = {};
  if (creating || b.kind !== undefined) {
    if (!['shop', 'service', 'event'].includes(b.kind)) fail(400, 'Type must be shop, service or event.');
    out.kind = b.kind;
  }
  if (creating || b.name !== undefined) {
    const name = cleanText(b.name, 40);
    if (!name || name.length < 2) fail(400, 'Enter a category name.');
    out.name = name;
  }
  if (b.icon !== undefined && b.icon !== null && b.icon !== '') {
    if (!ICON_RE.test(b.icon)) fail(400, 'Icon must be a Material icon name, e.g. local_grocery_store.');
    out.icon = b.icon;
  }
  if (b.sortOrder !== undefined) {
    const n = Number(b.sortOrder);
    if (!Number.isInteger(n) || n < 0 || n > 999) fail(400, 'Order must be a number from 0 to 999.');
    out.sort_order = n;
  }
  if (typeof b.isActive === 'boolean') out.is_active = b.isActive;
  return out;
}

router.post('/categories', handle(async (req, res) => {
  const row = check(await db.from('app_categories').insert(categoryPatch(req.body ?? {}, true)).select(CATEGORY).single());
  await audit(req, 'add_category', 'category', row.id, { kind: row.kind, name: row.name });
  res.json({ success: true, category: row });
}));

router.patch('/categories/:id', handle(async (req, res) => {
  const id = requireUuid(req.params.id, 'Category');
  const patch = categoryPatch(req.body ?? {}, false);
  if (!Object.keys(patch).length) fail(400, 'Nothing to change.');
  const row = check(await db.from('app_categories').update(patch).eq('id', id).select(CATEGORY).maybeSingle());
  if (!row) fail(404, 'Category not found.');
  await audit(req, 'update_category', 'category', id, patch);
  res.json({ success: true, category: row });
}));

// ------------------------------------------------------ messages to customers
router.post('/notifications', handle(async (req, res) => {
  const title = cleanText(req.body?.title, 80);
  const body = cleanText(req.body?.body, 400);
  if (!title || !body) fail(400, 'Enter a title and a message.');
  const category = ['offers', 'general'].includes(req.body?.category) ? req.body.category : 'general';
  let userIds;
  if (req.body?.to === 'all') {
    userIds = check(await db.from('app_users').select('id').eq('is_active', true).limit(10000)).map((u) => u.id);
  } else {
    if (!isUuid(req.body?.userId)) fail(400, 'Choose who gets the message.');
    userIds = [req.body.userId];
  }
  for (let i = 0; i < userIds.length; i += 500) {
    const rows = userIds.slice(i, i + 500).map((id) => ({ user_id: id, title, body, category, data: { fromAdmin: true } }));
    check(await db.from('app_notifications').insert(rows));
  }
  await audit(req, 'send_notification', 'notification', null, { to: req.body?.to === 'all' ? 'all' : req.body.userId, title, sent: userIds.length });
  res.json({ success: true, sent: userIds.length });
}));

export default router;
