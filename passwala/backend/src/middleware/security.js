import { isConfigured } from '../config/env.js';

/** Safe response headers for every API answer. */
export function securityHeaders(req, res, next) {
  res.set({
    'Cache-Control': 'no-store',
    'X-Content-Type-Options': 'nosniff',
    'Referrer-Policy': 'no-referrer',
    'X-Frame-Options': 'DENY',
  });
  res.removeHeader('X-Powered-By');
  next();
}

/** Answer 503 until the database and secret are set up. */
export function requireConfigured(req, res, next) {
  if (!isConfigured) {
    return res.status(503).json({ success: false, error: 'Server is not configured yet.' });
  }
  next();
}
