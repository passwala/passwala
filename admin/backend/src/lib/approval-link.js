// One-tap approval links sent by WhatsApp when a business submits its profile.
// The link holds a signed token (HMAC with ADMIN_APPROVAL_SECRET). The token
// names the vendor and the exact submission time, expires after 24 hours, and
// stops working once that submission is approved or replaced.
// The vendor API has the same file (vendor/backend/src/lib/approval-link.js):
// both servers must use the same ADMIN_APPROVAL_SECRET.
import crypto from 'crypto';

const TTL_MS = 24 * 60 * 60 * 1000;

function secret() {
  const s = process.env.ADMIN_APPROVAL_SECRET || '';
  return s.length >= 32 ? s : null;
}

const b64 = (buf) => Buffer.from(buf).toString('base64url');
const sign = (body, key) => crypto.createHmac('sha256', key).update(body).digest('base64url');

/** A token for [vendorId] submitted at [submittedAt] (ISO text). Null if no secret is set. */
export function createApprovalToken(vendorId, submittedAt, now = Date.now()) {
  const key = secret();
  if (!key || !vendorId || !submittedAt) return null;
  const body = b64(JSON.stringify({ i: vendorId, s: submittedAt, e: now + TTL_MS }));
  return `${body}.${sign(body, key)}`;
}

/** The vendor and submission a valid, unexpired token names, or null. */
export function readApprovalToken(token, now = Date.now()) {
  const key = secret();
  if (!key || typeof token !== 'string' || token.length > 600) return null;
  const [body, sig] = token.split('.');
  if (!body || !sig) return null;
  const expected = Buffer.from(sign(body, key));
  const given = Buffer.from(sig);
  if (given.length !== expected.length || !crypto.timingSafeEqual(given, expected)) return null;
  try {
    const data = JSON.parse(Buffer.from(body, 'base64url').toString('utf8'));
    if (!data.i || !data.s || !(data.e > now)) return null;
    return { vendorId: String(data.i), submittedAt: String(data.s) };
  } catch {
    return null;
  }
}

/** True when the server has the secret, so links can be made. */
export const approvalLinksEnabled = () => Boolean(secret());
