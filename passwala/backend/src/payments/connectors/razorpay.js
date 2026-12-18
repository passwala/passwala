// Razorpay connector, using hosted Payment Links (no mobile SDK needed):
// the app opens the link, the user pays by UPI / card / netbanking, and
// Razorpay tells us through a signed webhook (or we ask it when the app polls).
import crypto from 'crypto';
import { env } from '../../config/env.js';

const API = 'https://api.razorpay.com/v1';
const authHeader = () => `Basic ${Buffer.from(`${env.payments.razorpayKeyId}:${env.payments.razorpayKeySecret}`).toString('base64')}`;

async function call(method, path, body) {
  const res = await fetch(`${API}${path}`, {
    method,
    headers: { Authorization: authHeader(), 'Content-Type': 'application/json' },
    body: body ? JSON.stringify(body) : undefined,
    signal: AbortSignal.timeout(15000),
  });
  const json = await res.json().catch(() => ({}));
  if (!res.ok) {
    const err = new Error(json?.error?.description || `Razorpay HTTP ${res.status}`);
    err.status = res.status;
    throw err;
  }
  return json;
}

/** Constant time compare of two hex strings. */
function safeEqual(a, b) {
  const x = Buffer.from(String(a || ''));
  const y = Buffer.from(String(b || ''));
  return x.length === y.length && crypto.timingSafeEqual(x, y);
}

export const razorpay = {
  name: 'razorpay',
  available: () => Boolean(env.payments.razorpayKeyId && env.payments.razorpayKeySecret),
  hasWebhook: () => Boolean(env.payments.razorpayWebhookSecret),

  /** Start a payment. Returns the connector's id and the page the user pays on. */
  async create({ payment, user }) {
    const link = await call('POST', '/payment_links', {
      amount: Math.round(Number(payment.amount) * 100), // paise
      currency: payment.currency,
      accept_partial: false,
      reference_id: payment.reference,
      description: 'Add money to Passwala wallet',
      customer: user.phone ? { contact: `+91${user.phone}` } : undefined,
      notify: { sms: false, email: false },
      expire_by: Math.floor(new Date(payment.expires_at).getTime() / 1000),
      notes: { payment_id: payment.id, user_id: user.id },
    });
    return { connectorRef: link.id, redirectUrl: link.short_url };
  },

  /** Ask Razorpay what happened (used when the webhook is slow or missing). */
  async fetchStatus(payment) {
    const link = await call('GET', `/payment_links/${encodeURIComponent(payment.connector_ref)}`);
    const paidAmount = Number(link.amount_paid || 0) / 100;
    if (link.status === 'paid' && paidAmount === Number(payment.amount)) {
      return { status: 'succeeded', connectorPaymentId: link.payments?.[0]?.payment_id || null };
    }
    if (link.status === 'cancelled') return { status: 'cancelled' };
    if (link.status === 'expired') return { status: 'expired' };
    return { status: 'pending' };
  },

  /** Webhook signature = HMAC-SHA256 of the raw body with the webhook secret. */
  verifyWebhook(rawBody, headers) {
    if (!env.payments.razorpayWebhookSecret || !rawBody) return false;
    const expected = crypto.createHmac('sha256', env.payments.razorpayWebhookSecret).update(rawBody).digest('hex');
    return safeEqual(expected, headers['x-razorpay-signature']);
  },

  /** Turn a webhook body into { eventId, connectorRef, status, amount, connectorPaymentId } or null. */
  parseWebhook(body, headers) {
    const link = body?.payload?.payment_link?.entity;
    if (!link?.id) return null;
    const map = {
      'payment_link.paid': 'succeeded',
      'payment_link.cancelled': 'cancelled',
      'payment_link.expired': 'expired',
    };
    const status = map[body.event];
    if (!status) return null;
    return {
      eventId: String(headers['x-razorpay-event-id'] || `${body.event}:${link.id}`),
      connectorRef: link.id,
      status,
      amount: Number(link.amount_paid ?? link.amount) / 100,
      connectorPaymentId: body.payload?.payment?.entity?.id || null,
    };
  },
};
