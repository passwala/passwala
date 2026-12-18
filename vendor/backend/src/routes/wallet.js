// Vendor earnings (Passwala Pay): balance, history, and withdrawing to the
// vendor's own UPI ID. Money comes in when a wallet-paid order / booking /
// ticket is completed (database trigger); an admin sends the withdrawal.
import express from 'express';
import { db } from '../config/supabase.js';
import { check, fail, handle } from '../lib/http.js';
import { cleanText, money, newReference } from '../lib/validate.js';
import { requireApproved } from '../middleware/auth.js';
import { alertAdminsText } from '../services/admin-alerts.js';

const MIN_PAYOUT = 100;
const UPI_RE = /^[a-zA-Z0-9._-]{2,64}@[a-zA-Z]{2,32}$/;

const router = express.Router();
router.use('/wallet', requireApproved);

router.get('/wallet', handle(async (req, res) => {
  const vendor = check(await db.from('app_vendors').select('wallet_balance').eq('id', req.vendor.id).single());
  const transactions = check(await db.from('app_vendor_wallet_transactions')
    .select('id, booking_id, payout_id, type, amount, balance_after, description, created_at, booking:app_bookings(reference, kind)')
    .eq('vendor_id', req.vendor.id).order('created_at', { ascending: false }).limit(100));
  const payouts = check(await db.from('app_vendor_payouts')
    .select('id, reference, amount, upi_id, status, utr, note, created_at, processed_at')
    .eq('vendor_id', req.vendor.id).order('created_at', { ascending: false }).limit(50));
  res.json({ success: true, balance: Number(vendor.wallet_balance), minPayout: MIN_PAYOUT, transactions, payouts });
}));

router.post('/wallet/payout', handle(async (req, res) => {
  const amount = money(req.body?.amount);
  if (!(amount > 0) || Math.abs(Number(req.body?.amount) * 100 - Math.round(Number(req.body?.amount) * 100)) > 1e-6) {
    fail(400, 'Enter a valid amount.');
  }
  const upi = cleanText(req.body?.upiId, 80)?.toLowerCase();
  if (!upi || !UPI_RE.test(upi)) fail(400, 'Enter a valid UPI ID, like name@bank.');

  let id;
  for (let attempt = 0; attempt < 3 && !id; attempt++) {
    const { data, error } = await db.rpc('app_vendor_request_payout', {
      p_vendor: req.vendor.id, p_amount: amount, p_upi: upi, p_reference: newReference('PO'), p_min: MIN_PAYOUT,
    });
    if (error) {
      const m = error.message || '';
      if (m.includes('BELOW_MINIMUM')) fail(400, `The smallest withdrawal is ₹${MIN_PAYOUT}.`);
      if (m.includes('INSUFFICIENT_BALANCE')) fail(400, 'Not enough balance.');
      if (m.includes('TOO_MANY_OPEN')) fail(429, 'You already have 3 withdrawals waiting. Please wait for them to be paid.');
      if (error.code === '23505') continue; // reference clash, try another
      check({ error });
    }
    id = data;
  }
  if (!id) fail(500, 'Could not start the withdrawal. Please try again.');
  await alertAdminsText(`Withdrawal request: ${req.vendor.business_name} asked for ₹${amount} to ${upi}. Pay it, then mark it paid in the admin panel (Vendor payouts).`);
  const payout = check(await db.from('app_vendor_payouts')
    .select('id, reference, amount, upi_id, status, created_at').eq('id', id).single());
  const vendor = check(await db.from('app_vendors').select('wallet_balance').eq('id', req.vendor.id).single());
  res.status(201).json({ success: true, payout, balance: Number(vendor.wallet_balance) });
}));

export default router;
