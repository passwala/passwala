// Health check: is the server up and can it reach the vendor tables?
import express from 'express';
import { db } from '../config/supabase.js';
import { env } from '../config/env.js';
import { check, handle } from '../lib/http.js';
import { mailConfigured } from '../services/mailer.js';

const router = express.Router();
router.get('/health', handle(async (req, res) => {
  // Fails (500) until vendor_schema.sql has been run in Supabase.
  check(await db.from('app_vendors').select('id').limit(1));
  res.json({
    success: true,
    status: 'ok',
    // How codes go out (no secrets): helps check the Render settings.
    whatsapp: env.whatsappProvider,
    emailCodes: env.emailCodesVia === 'supabase' ? 'supabase' : (mailConfigured() ? 'server' : 'off'),
  });
}));

export default router;
