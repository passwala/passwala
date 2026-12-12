// Support tickets.
import express from 'express';
import { db } from '../config/supabase.js';
import { check, fail, handle } from '../lib/http.js';
import {
  cleanText, isUuid, money, newReference, paging, requireUuid, searchTerm, TARGET_TABLES,
} from '../lib/validate.js';
import { requireUser } from '../middleware/auth.js';

const router = express.Router();
router.get('/support/tickets', requireUser, handle(async (req, res) => {
  const rows = check(await db.from('app_support_tickets').select('*').eq('user_id', req.user.id)
    .order('created_at', { ascending: false }));
  res.json({ success: true, tickets: rows });
}));

router.post('/support/tickets', requireUser, handle(async (req, res) => {
  const subject = cleanText(req.body?.subject, 150);
  const description = cleanText(req.body?.description, 3000);
  if (!subject || !description) fail(400, 'Subject and description are required.');
  const open = check(await db.from('app_support_tickets').select('id').eq('user_id', req.user.id).eq('status', 'open'));
  if (open.length >= 10) fail(429, 'You already have 10 open tickets. Please wait for a reply.');
  const ticket = check(await db.from('app_support_tickets').insert({
    reference: newReference('TKT'), user_id: req.user.id, subject, description,
  }).select('*').single());
  res.status(201).json({ success: true, ticket });
}));

export default router;
