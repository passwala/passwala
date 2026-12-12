// In-app notifications.
import express from 'express';
import { db } from '../config/supabase.js';
import { check, fail, handle } from '../lib/http.js';
import {
  cleanText, isUuid, money, newReference, paging, requireUuid, searchTerm, TARGET_TABLES,
} from '../lib/validate.js';
import { requireUser } from '../middleware/auth.js';

const router = express.Router();
router.get('/notifications', requireUser, handle(async (req, res) => {
  const { from, to } = paging(req);
  const rows = check(await db.from('app_notifications').select('*').eq('user_id', req.user.id)
    .order('created_at', { ascending: false }).range(from, to));
  const unread = check(await db.from('app_notifications').select('id').eq('user_id', req.user.id).is('read_at', null)).length;
  res.json({ success: true, unread, notifications: rows });
}));

router.post('/notifications/read-all', requireUser, handle(async (req, res) => {
  check(await db.from('app_notifications').update({ read_at: new Date().toISOString() })
    .eq('user_id', req.user.id).is('read_at', null));
  res.json({ success: true });
}));

router.post('/notifications/:id/read', requireUser, handle(async (req, res) => {
  const id = requireUuid(req.params.id, 'Notification');
  check(await db.from('app_notifications').update({ read_at: new Date().toISOString() })
    .eq('id', id).eq('user_id', req.user.id).is('read_at', null));
  res.json({ success: true });
}));

export default router;
