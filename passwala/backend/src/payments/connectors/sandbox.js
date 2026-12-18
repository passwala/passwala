// Sandbox connector for development and tests: no real money moves.
// It is refused when NODE_ENV=production (see payments/index.js), so a live
// server can never hand out free wallet balance.
import crypto from 'crypto';
import { env } from '../../config/env.js';

export const sandbox = {
  name: 'sandbox',
  available: () => env.payments.sandbox && !env.isProduction,
  hasWebhook: () => false,

  async create({ payment }) {
    return { connectorRef: `sbx_${crypto.randomBytes(8).toString('hex')}`, redirectUrl: null, payment };
  },

  // The "customer" pays by calling the sandbox-pay route; nothing to ask here.
  async fetchStatus() {
    return { status: 'pending' };
  },

  verifyWebhook: () => false,
  parseWebhook: () => null,
};
