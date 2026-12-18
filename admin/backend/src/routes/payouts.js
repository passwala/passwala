// Withdrawals vendors asked for. The admin sends the money to the vendor's UPI ID
// from their own bank app, then marks it paid here (with the UTR), or rejects it
// and the amount goes back to the vendor's balance.
import express from 'express';
import { db } from '../config/supabase.js';
import { check, fail, handle } from '../lib/http.js';
import { listed, pageOf, searchFilter } from '../lib/query.js';
import { cleanText, requireUuid } from '../lib/validate.js';
import { audit } from '../services/audit.js';

const router = express.Router();

const PAYOUT = 'id, reference, amount, upi_id, status, utr, note, created_at, processed_at, '
  + 'vendor:app_vendors(id, business_name, full_name, phone)';

router.get('/payouts', handle(async (req, res) => {
  const p = pageOf(req);
  let q = db.from('app_vendor_payouts').select(PAYOUT, { count: 'exact' }).order('created_at', { ascending: false });
  const s = String(req.query.status || '');
  if (['requested', 'paid', 'rejected'].includes(s)) q = q.eq('status', s);
  const f = searchFilter(req.query.q, ['reference', 'upi_id']);
  if (f) q = q.or(f);
  const out = await listed(q, p);
  res.json({ success: true, payouts: out.rows, total: out.total, page: out.page, limit: out.limit });
}));

async function resolve(req, res, status) {
  const id = requireUuid(req.params.id, 'Withdrawal');
  const utr = cleanText(req.body?.utr, 30);
  const note = cleanText(req.body?.note, 200);
  if (status === 'paid' && !/^\d{12}$/.test(String(utr || ''))) fail(400, 'Enter the 12 digit UTR of the transfer you made.');
  const { error } = await db.rpc('app_vendor_resolve_payout', {
    p_payout: id, p_status: status, p_utr: status === 'paid' ? utr : null, p_note: note,
  });
  if (error) {
    const m = error.message || '';
    if (m.includes('ALREADY_DONE')) fail(409, 'This withdrawal is already settled.');
    if (m.includes('PAYOUT_NOT_FOUND')) fail(404, 'Withdrawal not found.');
    check({ error });
  }
  const row = check(await db.from('app_vendor_payouts').select(PAYOUT).eq('id', id).single());
  await audit(req, `payout_${status}`, 'payout', id, { reference: row.reference, amount: row.amount, upi: row.upi_id, utr, note });
  res.json({ success: true, payout: row });
}

router.post('/payouts/:id/paid', handle((req, res) => resolve(req, res, 'paid')));
router.post('/payouts/:id/reject', handle((req, res) => resolve(req, res, 'rejected')));

export default router;
