// Signed admin login tokens (HS256 JWT), one per logged-in browser session.
// The audience is "passwala-admin", so a customer or vendor token never
// works here.
import crypto from 'crypto';
import { env } from '../config/env.js';

export const TOKEN_TTL_SECONDS = 12 * 60 * 60; // 12 hours
const AUDIENCE = 'passwala-admin';

const b64url = (v) => Buffer.from(v).toString('base64url');
const sign = (data) => crypto.createHmac('sha256', env.jwtSecret).update(data).digest('base64url');

export function createToken(adminId, sessionId) {
  const now = Math.floor(Date.now() / 1000);
  const header = b64url(JSON.stringify({ alg: 'HS256', typ: 'JWT' }));
  const payload = b64url(JSON.stringify({
    sub: adminId, sid: sessionId, iat: now, exp: now + TOKEN_TTL_SECONDS, aud: AUDIENCE,
  }));
  return `${header}.${payload}.${sign(`${header}.${payload}`)}`;
}

/** Returns { adminId, sessionId } from a valid token, or null. */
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
    return { adminId: body.sub, sessionId: body.sid };
  } catch {
    return null;
  }
}
