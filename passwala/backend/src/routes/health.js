// Health check: is the server up and can it reach the database?
import express from 'express';
import { db } from '../config/supabase.js';
import { check, fail, handle } from '../lib/http.js';
import {
  cleanText, isUuid, money, newReference, paging, requireUuid, searchTerm, TARGET_TABLES,
} from '../lib/validate.js';
import { requireUser } from '../middleware/auth.js';
import { env } from '../config/env.js';
import { mailConfigured } from '../services/mailer.js';
import { whatsappConfig } from '../services/whatsapp.js';

const router = express.Router();
router.get('/health', handle(async (req, res) => {
  check(await db.from('app_categories').select('id').limit(1));
  // Which way email codes go (no secrets): 'supabase', 'server' or 'off'.
  const emailCodes = env.emailCodesVia === 'supabase' ? 'supabase' : (mailConfigured() ? 'server' : 'off');
  // Which WhatsApp provider is really in use (no secrets): 'mock' means OTPs are NOT sent.
  res.json({ success: true, status: 'ok', emailCodes, whatsapp: (await whatsappConfig()).provider });
}));

export default router;
