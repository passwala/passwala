// Ratings and reviews.
import express from 'express';
import { db } from '../config/supabase.js';
import { check, fail, handle } from '../lib/http.js';
import {
  cleanText, isUuid, money, newReference, paging, requireUuid, searchTerm, TARGET_TABLES,
} from '../lib/validate.js';
import { requireUser } from '../middleware/auth.js';

const router = express.Router();
router.get('/reviews', handle(async (req, res) => {
  const type = req.query.targetType;
  if (!TARGET_TABLES[type]) fail(400, 'targetType must be shop, product, service or event.');
  const targetId = requireUuid(req.query.targetId, 'Target');
  const { from, to } = paging(req);
  const rows = check(await db.from('app_reviews').select('id, rating, title, comment, tags, created_at, user:app_users(full_name)')
    .eq('target_type', type).eq('target_id', targetId).order('created_at', { ascending: false }).range(from, to));
  res.json({ success: true, reviews: rows });
}));

router.post('/reviews', requireUser, handle(async (req, res) => {
  const body = req.body || {};
  const table = TARGET_TABLES[body.targetType] || fail(400, 'targetType must be shop, product, service or event.');
  const targetId = requireUuid(body.targetId, 'Target');
  const rating = parseInt(body.rating, 10);
  if (!(rating >= 1 && rating <= 5)) fail(400, 'Rating must be from 1 to 5.');
  const exists = check(await db.from(table).select('id').eq('id', targetId).maybeSingle());
  if (!exists) fail(404, 'Item not found.');
  const tags = Array.isArray(body.tags) ? body.tags.slice(0, 10).map((t) => cleanText(t, 40)).filter(Boolean) : [];
  const review = check(await db.from('app_reviews').upsert({
    user_id: req.user.id, target_type: body.targetType, target_id: targetId, rating,
    title: cleanText(body.title, 120), comment: cleanText(body.comment, 2000), tags,
  }, { onConflict: 'user_id,target_type,target_id' }).select('*').single());
  res.status(201).json({ success: true, review });
}));

export default router;
