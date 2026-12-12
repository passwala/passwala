// Health check: is the server up and can it reach the database?
import express from 'express';
import { db } from '../config/supabase.js';
import { check, fail, handle } from '../lib/http.js';
import {
  cleanText, isUuid, money, newReference, paging, requireUuid, searchTerm, TARGET_TABLES,
} from '../lib/validate.js';
import { requireUser } from '../middleware/auth.js';

const router = express.Router();
router.get('/health', handle(async (req, res) => {
  check(await db.from('app_categories').select('id').limit(1));
  res.json({ success: true, status: 'ok' });
}));

export default router;
