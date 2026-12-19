// Health check: is the server up and can it reach the vendor tables?
import express from 'express';
import { db } from '../config/supabase.js';
import { env } from '../config/env.js';
import { check, handle } from '../lib/http.js';
import { mailConfigured } from '../services/mailer.js';
import { whatsappConfig } from '../services/whatsapp.js';

const router = express.Router();
router.get('/health', handle(async (req, res) => {
  // Fails (500) until vendor_database.sql has been run in your database.
  check(await db.from('app_vendors').select('id').limit(1));
  res.json({
    success: true,
    status: 'ok',
    // How codes go out (no secrets): helps check the Render settings.
    whatsapp: (await whatsappConfig()).provider,
    emailCodes: env.emailCodesVia === 'supabase' ? 'supabase' : (mailConfigured() ? 'server' : 'off'),
  });
}));

export default router;
