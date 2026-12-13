// Checks "Authorization: Bearer <token>" and loads the vendor.
import { db } from '../config/supabase.js';
import { verifyToken } from '../lib/token.js';
import { check, fail, handle } from '../lib/http.js';
import { isUuid } from '../lib/validate.js';

export const requireVendor = handle(async (req, res, next) => {
  const header = req.get('authorization') || '';
  const claims = verifyToken(header.startsWith('Bearer ') ? header.slice(7) : null);
  if (!claims || !isUuid(claims.sessionId) || !isUuid(claims.vendorId)) fail(401, 'Please log in again.');

  const session = check(await db.from('app_vendor_sessions').select('*, vendor:app_vendors(*)')
    .eq('id', claims.sessionId).maybeSingle());
  const vendor = session?.vendor;
  if (!session || session.revoked_at || new Date(session.expires_at) < new Date()
    || session.vendor_id !== claims.vendorId || !vendor) {
    fail(401, 'Please log in again.');
  }
  if (vendor.status !== 'active') fail(403, 'This business account is suspended. Please contact Passwala support.');
  // Note when the device was last used (at most once an hour).
  if (Date.now() - new Date(session.last_seen_at).getTime() > 60 * 60 * 1000) {
    db.from('app_vendor_sessions').update({ last_seen_at: new Date().toISOString() }).eq('id', session.id).then(() => {});
  }
  req.vendor = vendor;
  req.sessionId = session.id;
  next();
});
