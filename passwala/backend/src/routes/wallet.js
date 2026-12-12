// Wallet balance and history (read only: adding money needs a payment gateway first).
import express from 'express';
import { db } from '../config/supabase.js';
import { check, fail, handle } from '../lib/http.js';
import {
  cleanText, isUuid, money, newReference, paging, requireUuid, searchTerm, TARGET_TABLES,
} from '../lib/validate.js';
import { requireUser } from '../middleware/auth.js';

const router = express.Router();
router.get('/wallet', requireUser, handle(async (req, res) => {
  const { from, to } = paging(req);
  const transactions = check(await db.from('app_wallet_transactions').select('*').eq('user_id', req.user.id)
    .order('created_at', { ascending: false }).range(from, to));
  res.json({ success: true, balance: Number(req.user.wallet_balance), transactions });
}));

export default router;
