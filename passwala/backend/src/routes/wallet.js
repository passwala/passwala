// Passwala Pay: wallet balance and history, adding money through a payment
// connector, and sending money to another Passwala user.
import crypto from 'crypto';
import express from 'express';
import { rateLimit } from 'express-rate-limit';
import { db } from '../config/supabase.js';
import { env } from '../config/env.js';
import { check, fail, handle } from '../lib/http.js';
import { cleanPhone, cleanText, money, newReference, paging, requireUuid } from '../lib/validate.js';
import { requireUser } from '../middleware/auth.js';
import { notify } from '../services/notify.js';
import { parseBankSms } from '../payments/bank-feed.js';
import {
  activeConnector, closePayment, connectorByName, LIMITS, settlePayment,
} from '../payments/index.js';

const router = express.Router();

const lookupLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, limit: 30, standardHeaders: true, legacyHeaders: false,
  handler: (req, res) => res.status(429).json({ success: false, error: 'Too many lookups. Try again in a few minutes.' }),
});
const transferLimiter = rateLimit({
  windowMs: 60 * 60 * 1000, limit: 30, standardHeaders: true, legacyHeaders: false,
  handler: (req, res) => res.status(429).json({ success: false, error: 'Too many transfers. Try again later.' }),
});

/** A positive rupee amount with at most 2 decimals, or a 400. */
function cleanAmount(raw, min, max) {
  const n = Number(raw);
  if (!Number.isFinite(n) || n <= 0) fail(400, 'Enter a valid amount.');
  if (Math.abs(n * 100 - Math.round(n * 100)) > 1e-6) fail(400, 'Amount can have at most 2 decimals.');
  if (n < min) fail(400, `Minimum amount is ₹${min}.`);
  if (n > max) fail(400, `Maximum amount is ₹${max.toLocaleString('en-IN')}.`);
  return money(n);
}

const maskName = (name) => {
  const first = String(name || '').trim().split(/\s+/)[0] || 'Passwala user';
  return first.length <= 2 ? first : `${first.slice(0, 2)}${'*'.repeat(Math.min(first.length - 2, 6))}`;
};

const PAYMENT_PUBLIC = 'id, reference, amount, currency, status, connector, redirect_url, failure_reason, expires_at, settled_at, created_at';
const UTR_RE = /^\d{12}$/;

router.get('/wallet', requireUser, handle(async (req, res) => {
  const { from, to } = paging(req);
  const transactions = check(await db.from('app_wallet_transactions').select('*').eq('user_id', req.user.id)
    .order('created_at', { ascending: false }).range(from, to));
  res.json({
    success: true,
    balance: Number(req.user.wallet_balance),
    transactions,
    // Add money only appears in the app when a gateway is really connected.
    topupAvailable: Boolean(activeConnector()),
    limits: LIMITS,
  });
}));

// ---- add money -------------------------------------------------------------

router.post('/wallet/topup', requireUser, handle(async (req, res) => {
  const connector = activeConnector();
  if (!connector) fail(503, 'Adding money is not available right now.');
  const amount = cleanAmount(req.body?.amount, LIMITS.minTopup, LIMITS.maxTopup);

  // Same Idempotency-Key = same payment: a double tap or a retry never makes two.
  const key = cleanText(req.get('idempotency-key'), 64);
  if (key) {
    const existing = check(await db.from('app_payments').select(PAYMENT_PUBLIC)
      .eq('user_id', req.user.id).eq('idempotency_key', key).maybeSingle());
    if (existing) {
      if (Number(existing.amount) !== amount) fail(409, 'This request key was already used with a different amount.');
      return res.json({ success: true, payment: existing });
    }
  }

  const fresh = check(await db.from('app_users').select('wallet_balance').eq('id', req.user.id).single());
  if (Number(fresh.wallet_balance) + amount + 1 > LIMITS.walletCap) {
    fail(400, `Your wallet can hold at most ₹${LIMITS.walletCap.toLocaleString('en-IN')}.`);
  }
  const open = check(await db.from('app_payments').select('id').eq('user_id', req.user.id)
    .in('status', ['created', 'processing']).gt('expires_at', new Date().toISOString()));
  if (open.length >= 5) fail(429, 'You have too many unfinished payments. Finish or cancel one first.');

  // Own UPI: every open payment gets its own paise (₹200.37), so the bank credit
  // of that exact amount identifies the payment. Old unpaid ones free their amount.
  const own = connector.name === 'upi';
  if (own) {
    await db.from('app_payments').update({ status: 'expired', failure_reason: 'Payment time ran out' })
      .eq('connector', 'upi').eq('status', 'created').lt('expires_at', new Date().toISOString());
  }

  let payment;
  for (let attempt = 0; attempt < 12 && !payment; attempt++) {
    const payable = own ? money(amount + (1 + Math.floor(Math.random() * 99)) / 100) : amount;
    const { data, error } = await db.from('app_payments').insert({
      reference: newReference('PAY'), user_id: req.user.id, amount: payable, connector: connector.name, idempotency_key: key,
    }).select('*').single();
    if (error?.code === '23505') {
      // Same key raced in (return that one), or a reference / amount clash (try again).
      const raced = key && check(await db.from('app_payments').select(PAYMENT_PUBLIC)
        .eq('user_id', req.user.id).eq('idempotency_key', key).maybeSingle());
      if (raced) return res.json({ success: true, payment: raced });
      continue;
    }
    payment = check({ data, error });
  }
  if (!payment) fail(500, 'Could not start the payment. Please try again.');

  try {
    const made = await connector.create({ payment, user: req.user });
    check(await db.from('app_payments').update({ connector_ref: made.connectorRef, redirect_url: made.redirectUrl })
      .eq('id', payment.id));
  } catch (err) {
    await closePayment(payment.id, 'failed', 'Could not start with the payment provider');
    console.error('payment create failed:', connector.name, err.message);
    fail(502, 'The payment provider is not reachable. Please try again.');
  }
  const out = check(await db.from('app_payments').select(PAYMENT_PUBLIC).eq('id', payment.id).single());
  res.status(201).json({ success: true, payment: out });
}));

/** The caller's own payment, or a 404. */
async function ownPayment(req) {
  const id = requireUuid(req.params.id, 'Payment');
  const row = check(await db.from('app_payments').select('*').eq('id', id).eq('user_id', req.user.id).maybeSingle());
  if (!row) fail(404, 'Payment not found.');
  return row;
}

// The app polls this while the user pays. If the webhook has not arrived yet,
// the connector is asked directly, so the wallet is credited either way.
router.get('/payments/:id', requireUser, handle(async (req, res) => {
  let row = await ownPayment(req);
  if (['created', 'processing'].includes(row.status)) {
    // A payment waiting for an admin to check its UTR never times out.
    if (row.status === 'created' && new Date(row.expires_at) < new Date() && row.connector !== 'razorpay') {
      await closePayment(row.id, 'expired', 'Payment time ran out');
    } else if (row.connector_ref) {
      const connector = connectorByName(row.connector);
      try {
        const s = await connector.fetchStatus(row);
        if (s.status === 'succeeded') {
          if (await settlePayment(row.id, s.connectorPaymentId)) {
            await notify(req.user.id, 'Money added', `₹${row.amount} was added to your wallet.`, 'wallet', { paymentId: row.id });
          }
        } else if (s.status === 'cancelled' || s.status === 'expired') {
          await closePayment(row.id, s.status);
        }
      } catch (err) {
        console.warn('payment status check failed:', row.reference, err.message);
      }
    }
    row = await ownPayment(req);
  }
  const { connector_ref, connector_payment_id, idempotency_key, user_id, utr, ...publicRow } = row;
  publicRow.utrSubmitted = Boolean(utr);
  const balance = check(await db.from('app_users').select('wallet_balance').eq('id', req.user.id).single());
  res.json({ success: true, payment: publicRow, balance: Number(balance.wallet_balance) });
}));

router.post('/payments/:id/cancel', requireUser, handle(async (req, res) => {
  const row = await ownPayment(req);
  if (row.status === 'succeeded') fail(409, 'This payment is already complete.');
  // After a UTR is sent the customer may really have paid: only an admin can close it.
  if (row.utr) fail(409, 'This payment is being verified and cannot be cancelled.');
  await closePayment(row.id, 'cancelled', 'Cancelled by you');
  res.json({ success: true });
}));

// Own UPI: the customer paid and sends the 12 digit UTR from their UPI app.
// The wallet is NOT credited here: an admin approves it after checking the bank.
router.post('/payments/:id/utr', requireUser, handle(async (req, res) => {
  const row = await ownPayment(req);
  if (row.connector !== 'upi') fail(404, 'Not found.');
  if (!['created', 'processing'].includes(row.status)) fail(409, `This payment is ${row.status}.`);
  const utr = String(req.body?.utr ?? '').replace(/\s+/g, '');
  if (!UTR_RE.test(utr)) fail(400, 'Enter the 12 digit UTR / reference number from your UPI app.');
  if (row.utr && row.utr !== utr) fail(409, 'A reference number was already sent for this payment.');
  const { error } = await db.from('app_payments')
    .update({ utr, utr_submitted_at: new Date().toISOString(), status: 'processing' }).eq('id', row.id);
  if (error?.code === '23505') fail(409, 'This reference number was already used.');
  check({ data: null, error });
  res.json({ success: true, status: 'processing' });
}));

// Your phone's SMS-forwarder app posts each bank SMS here. A credit whose exact
// amount matches one open UPI payment adds the money. Only your key can call it.
router.post('/payments/bank-feed', handle(async (req, res) => {
  const configured = env.payments.bankFeedKey;
  if (!configured) fail(404, 'Not found.');
  const sent = Buffer.from(String(req.get('x-feed-key') || ''));
  const want = Buffer.from(configured);
  if (sent.length !== want.length || !crypto.timingSafeEqual(sent, want)) fail(401, 'Invalid key.');

  const text = cleanText(req.body?.text ?? req.body?.message, 1000);
  if (!text) fail(400, 'text is required.');
  const fingerprint = crypto.createHash('sha256').update(text).digest('hex');
  const parsed = parseBankSms(text);
  const log = async (outcome, paymentId = null) => {
    const { error } = await db.from('app_bank_credits').insert({
      fingerprint, amount: parsed?.amount ?? null, utr: parsed?.utr ?? null, payment_id: paymentId, outcome,
    });
    return error?.code === '23505' ? 'duplicate' : null;
  };
  if (!parsed) { await log('not_a_credit'); return res.json({ success: true, outcome: 'not_a_credit' }); }

  // The same SMS twice (forwarder retry) is ignored.
  const seen = check(await db.from('app_bank_credits').select('id').eq('fingerprint', fingerprint).maybeSingle());
  if (seen) return res.json({ success: true, outcome: 'duplicate' });

  const payment = check(await db.from('app_payments').select('id, reference, amount, user_id, utr')
    .eq('connector', 'upi').in('status', ['created', 'processing']).eq('amount', parsed.amount).maybeSingle());
  if (!payment) { await log('no_match'); return res.json({ success: true, outcome: 'no_match' }); }
  // If the customer typed a UTR it must agree with the bank's.
  if (payment.utr && parsed.utr && payment.utr !== parsed.utr) {
    await log('utr_mismatch', payment.id);
    return res.json({ success: true, outcome: 'utr_mismatch' });
  }
  if (await settlePayment(payment.id, parsed.utr)) {
    await notify(payment.user_id, 'Money added', `₹${payment.amount} was added to your wallet.`, 'wallet', { paymentId: payment.id });
  }
  await log('credited', payment.id);
  res.json({ success: true, outcome: 'credited' });
}));

// Sandbox only: stands in for the user paying on the gateway page.
router.post('/payments/:id/sandbox-pay', requireUser, handle(async (req, res) => {
  const row = await ownPayment(req);
  if (row.connector !== 'sandbox' || env.isProduction) fail(404, 'Not found.');
  if (!['created', 'processing'].includes(row.status)) fail(409, `This payment is ${row.status}.`);
  await settlePayment(row.id, `sbx_pay_${row.reference}`);
  const balance = check(await db.from('app_users').select('wallet_balance').eq('id', req.user.id).single());
  res.json({ success: true, balance: Number(balance.wallet_balance) });
}));

// Gateway calls this (no login). Trusted only if the signature checks out.
router.post('/payments/webhook/:connector', handle(async (req, res) => {
  const connector = connectorByName(req.params.connector);
  if (!connector || connector.name === 'sandbox') fail(404, 'Not found.');
  if (!connector.verifyWebhook(req.rawBody, req.headers)) fail(401, 'Invalid signature.');
  const event = connector.parseWebhook(req.body, req.headers);
  if (!event) return res.json({ success: true, ignored: true }); // an event we do not use

  const payment = check(await db.from('app_payments').select('*')
    .eq('connector', connector.name).eq('connector_ref', event.connectorRef).maybeSingle());
  if (!payment) return res.json({ success: true, ignored: true });

  if (event.status === 'succeeded') {
    if (event.amount !== Number(payment.amount)) {
      console.error('payment amount mismatch:', payment.reference, event.amount, payment.amount);
      fail(409, 'Amount mismatch.');
    }
    if (await settlePayment(payment.id, event.connectorPaymentId)) {
      await notify(payment.user_id, 'Money added', `₹${payment.amount} was added to your wallet.`, 'wallet', { paymentId: payment.id });
    }
  } else {
    await closePayment(payment.id, event.status);
  }
  await db.from('app_payment_events').upsert(
    { connector: connector.name, event_id: event.eventId, payment_id: payment.id },
    { onConflict: 'connector,event_id', ignoreDuplicates: true },
  );
  res.json({ success: true });
}));

// ---- send money --------------------------------------------------------------

async function userByPhone(phone) {
  const p = cleanPhone(phone);
  if (!p) fail(400, 'Enter a valid 10 digit mobile number.');
  const user = check(await db.from('app_users').select('id, full_name, phone, is_active').eq('phone', p).maybeSingle());
  if (!user?.is_active) fail(404, 'No Passwala account found for this number.');
  return user;
}

// Shows a masked name so the sender can confirm the right person before paying.
router.get('/wallet/lookup', requireUser, lookupLimiter, handle(async (req, res) => {
  if (env.otpTestCode) fail(403, 'Send money is switched off while OTP test mode is on.');
  const user = await userByPhone(req.query.phone);
  if (user.id === req.user.id) fail(400, 'You cannot send money to yourself.');
  res.json({ success: true, receiver: { name: maskName(user.full_name), phone: `******${user.phone.slice(-4)}` } });
}));

router.post('/wallet/transfer', requireUser, transferLimiter, handle(async (req, res) => {
  if (env.otpTestCode) fail(403, 'Send money is switched off while OTP test mode is on.');
  const amount = cleanAmount(req.body?.amount, 1, LIMITS.maxTransfer);
  const receiver = await userByPhone(req.body?.phone);
  if (receiver.id === req.user.id) fail(400, 'You cannot send money to yourself.');
  const note = cleanText(req.body?.note, 80);

  const { data, error } = await db.rpc('app_wallet_transfer', {
    p_from: req.user.id, p_to: receiver.id, p_amount: amount, p_note: note,
    p_daily_limit: LIMITS.dailyTransfer, p_balance_cap: LIMITS.walletCap,
  });
  if (error) {
    const m = error.message || '';
    if (m.includes('INSUFFICIENT_BALANCE')) fail(400, 'Not enough wallet balance.');
    if (m.includes('DAILY_LIMIT')) fail(400, `You can send up to ₹${LIMITS.dailyTransfer.toLocaleString('en-IN')} a day.`);
    if (m.includes('RECEIVER_LIMIT')) fail(400, 'This person\'s wallet cannot receive that much.');
    if (m.includes('USER_NOT_FOUND')) fail(404, 'No Passwala account found for this number.');
    check({ error });
  }
  await notify(receiver.id, 'Money received', `${req.user.full_name || 'Someone'} sent you ₹${amount}.`, 'wallet', {});
  res.json({ success: true, balance: Number(data), receiver: { name: maskName(receiver.full_name) } });
}));

export default router;
