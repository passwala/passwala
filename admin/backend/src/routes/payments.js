// Money customers say they paid to the Passwala UPI ID. An admin checks the UTR
// against the bank, then approves (wallet is credited once) or rejects.
import express from 'express';
import { db } from '../config/supabase.js';
import { check, fail, handle } from '../lib/http.js';
import { listed, pageOf, searchFilter } from '../lib/query.js';
import { cleanText, requireUuid } from '../lib/validate.js';
import { audit } from '../services/audit.js';
import { notify } from '../services/notify.js';

const router = express.Router();

const PAYMENT = 'id, reference, amount, status, connector, utr, utr_submitted_at, failure_reason, settled_at, created_at, '
  + 'user:app_users(id, full_name, phone, email)';

router.get('/payments', handle(async (req, res) => {
  const p = pageOf(req);
  let q = db.from('app_payments').select(PAYMENT, { count: 'exact' }).eq('connector', 'upi')
    .order('created_at', { ascending: false });
  const s = String(req.query.status || '');
  if (s === 'waiting') q = q.eq('status', 'processing');
  else if (['created', 'processing', 'succeeded', 'failed', 'cancelled', 'expired'].includes(s)) q = q.eq('status', s);
  const f = searchFilter(req.query.q, ['reference', 'utr']);
  if (f) q = q.or(f);
  const out = await listed(q, p);
  res.json({ success: true, payments: out.rows, total: out.total, page: out.page, limit: out.limit });
}));

router.post('/payments/:id/approve', handle(async (req, res) => {
  const id = requireUuid(req.params.id, 'Payment');
  const row = check(await db.from('app_payments').select('id, reference, amount, status, utr, user_id')
    .eq('id', id).eq('connector', 'upi').maybeSingle());
  if (!row) fail(404, 'Payment not found.');
  if (!row.utr) fail(409, 'The customer has not sent a reference number yet.');
  if (row.status === 'succeeded') fail(409, 'This payment is already approved.');
  // The admin must retype the amount they saw in the bank, so a wrong row is not approved by habit.
  if (Number(req.body?.amount) !== Number(row.amount)) fail(400, `Type the amount you received (₹${row.amount}) to approve.`);
  const { data, error } = await db.rpc('app_payment_settle', { p_payment_id: id, p_connector_payment_id: row.utr });
  check({ data, error });
  if (data === 'CREDITED') {
    await notify(row.user_id, 'Money added', `₹${row.amount} was added to your wallet.`, 'wallet', { paymentId: id });
  }
  await audit(req, 'approve_payment', 'payment', id, { reference: row.reference, amount: row.amount, utr: row.utr });
  res.json({ success: true, credited: data === 'CREDITED' });
}));

router.post('/payments/:id/reject', handle(async (req, res) => {
  const id = requireUuid(req.params.id, 'Payment');
  const reason = cleanText(req.body?.reason, 200) || 'Payment could not be verified';
  const row = check(await db.from('app_payments').update({ status: 'failed', failure_reason: reason })
    .eq('id', id).eq('connector', 'upi').in('status', ['created', 'processing'])
    .select('id, reference, amount, user_id, utr').maybeSingle());
  if (!row) fail(409, 'This payment cannot be rejected (already approved or closed).');
  await notify(row.user_id, 'Payment not verified',
    `We could not verify your ₹${row.amount} payment (${row.reference}). ${reason}. If money was deducted, contact support.`,
    'wallet', { paymentId: id });
  await audit(req, 'reject_payment', 'payment', id, { reference: row.reference, amount: row.amount, utr: row.utr, reason });
  res.json({ success: true });
}));

export default router;
