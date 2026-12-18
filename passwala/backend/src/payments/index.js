// Payment switch: picks a connector and runs the payment life cycle.
// Same idea as Hyperswitch: routes talk to this layer, never to a gateway
// directly, so adding another gateway means adding one file in connectors/.
import { db } from '../config/supabase.js';
import { check } from '../lib/http.js';
import { upi } from './connectors/upi.js';
import { razorpay } from './connectors/razorpay.js';
import { sandbox } from './connectors/sandbox.js';

const CONNECTORS = { upi, razorpay, sandbox };

export const LIMITS = {
  minTopup: 10,
  maxTopup: 50000,
  walletCap: 100000,   // most a wallet may hold
  maxTransfer: 10000,  // one transfer
  dailyTransfer: 25000, // per 24 hours
};

/** The connector to use for new payments, or null when none is set up. */
export function activeConnector() {
  // Own UPI (no fees) wins when set; Razorpay is used only without a UPI ID.
  if (upi.available()) return upi;
  if (razorpay.available()) return razorpay;
  if (sandbox.available()) return sandbox;
  return null;
}

export const connectorByName = (name) => CONNECTORS[name] || null;

/**
 * Credit a payment the connector confirmed. Idempotent: the database function
 * only credits once, however many times webhook / polling / retries call this.
 * Returns true when this call added the money.
 */
export async function settlePayment(paymentId, connectorPaymentId) {
  const result = check(await db.rpc('app_payment_settle', {
    p_payment_id: paymentId, p_connector_payment_id: connectorPaymentId || null,
  }));
  return result === 'CREDITED';
}

/** Mark a payment failed / cancelled / expired (never touches one that already succeeded). */
export async function closePayment(paymentId, status, reason = null) {
  check(await db.from('app_payments').update({ status, failure_reason: reason })
    .eq('id', paymentId).in('status', ['created', 'processing']));
}
