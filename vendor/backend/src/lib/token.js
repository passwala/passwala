// Signed vendor login tokens (HS256 JWT), one per logged-in device session.
// The audience is "passwala-vendor", so a customer app token never works here
// (and a vendor token never works in the customer API).
import crypto from 'crypto';
import { env } from '../config/env.js';

export const TOKEN_TTL_SECONDS = 30 * 24 * 60 * 60; // 30 days
const AUDIENCE = 'passwala-vendor';

const b64url = (v) => Buffer.from(v).toString('base64url');
const sign = (data) => crypto.createHmac('sha256', env.jwtSecret).update(data).digest('base64url');

export function createToken(vendorId, sessionId) {
  const now = Math.floor(Date.now() / 1000);
  const header = b64url(JSON.stringify({ alg: 'HS256', typ: 'JWT' }));
  const payload = b64url(JSON.stringify({
    sub: vendorId, sid: sessionId, iat: now, exp: now + TOKEN_TTL_SECONDS, aud: AUDIENCE,
  }));
  return `${header}.${payload}.${sign(`${header}.${payload}`)}`;
}

/** Returns { vendorId, sessionId } from a valid token, or null. */
export function verifyToken(token) {
  if (!env.jwtSecret || typeof token !== 'string') return null;
  const parts = token.split('.');
  if (parts.length !== 3) return null;
  const [header, payload, signature] = parts;

  const expected = Buffer.from(sign(`${header}.${payload}`));
  const given = Buffer.from(signature);
  if (expected.length !== given.length || !crypto.timingSafeEqual(expected, given)) return null;

  try {
    const head = JSON.parse(Buffer.from(header, 'base64url').toString());
    const body = JSON.parse(Buffer.from(payload, 'base64url').toString());
    if (head.alg !== 'HS256' || body.aud !== AUDIENCE) return null;
    if (typeof body.exp !== 'number' || body.exp < Math.floor(Date.now() / 1000)) return null;
    if (typeof body.sub !== 'string' || typeof body.sid !== 'string') return null;
    return { vendorId: body.sub, sessionId: body.sid };
  } catch {
    return null;
  }
}

/** HMAC with the server secret, for codes that must never be stored as-is. */
export const secretHmac = (text) =>
  crypto.createHmac('sha256', env.jwtSecret).update(text).digest('hex');

/** Hash of a WhatsApp OTP, so the code itself is never stored. */
export const hashOtp = (phone, code) => secretHmac(`vendor-otp:${phone}:${code}`);

/** Hash of an email code. */
export const hashEmailCode = (vendorId, email, code) => secretHmac(`vendor-email:${vendorId}:${email}:${code}`);
