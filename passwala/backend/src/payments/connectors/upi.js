// Own payment system: the customer pays YOUR UPI ID from any UPI app, then
// sends the UTR (12 digit bank reference). An admin checks the UTR in the bank
// app / statement and approves it in the admin panel, which credits the wallet.
// No third party gateway, no fees. Nothing is credited until an admin approves.
import { env } from '../../config/env.js';

export const upi = {
  name: 'upi',
  available: () => Boolean(env.payments.upiId),
  hasWebhook: () => false,

  /** The upi:// link opens the user's UPI app with amount and note filled in. */
  async create({ payment }) {
    const params = new URLSearchParams({
      pa: env.payments.upiId,
      pn: env.payments.upiName,
      am: Number(payment.amount).toFixed(2),
      cu: 'INR',
      tn: payment.reference,
    });
    // URLSearchParams writes spaces as "+", UPI apps want %20.
    return { connectorRef: null, redirectUrl: `upi://pay?${params.toString().replace(/\+/g, '%20')}` };
  },

  // Only a human can confirm: status never changes on its own.
  async fetchStatus() {
    return { status: 'pending' };
  },
  verifyWebhook: () => false,
  parseWebhook: () => null,
};
