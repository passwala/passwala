// Checks "Authorization: Bearer <token>" and loads the admin.
import { db } from '../config/supabase.js';
import { verifyToken } from '../lib/token.js';
import { check, fail, handle } from '../lib/http.js';
import { isUuid } from '../lib/validate.js';

export const requireAdmin = handle(async (req, res, next) => {
  const header = req.get('authorization') || '';
  const claims = verifyToken(header.startsWith('Bearer ') ? header.slice(7) : null);
  if (!claims || !isUuid(claims.sessionId) || !isUuid(claims.adminId)) fail(401, 'Please log in again.');

  const session = check(await db.from('app_admin_sessions').select('*, admin:app_admins(*)')
    .eq('id', claims.sessionId).maybeSingle());
  const admin = session?.admin;
  if (!session || session.revoked_at || new Date(session.expires_at) < new Date()
    || session.admin_id !== claims.adminId || !admin?.is_active) {
    fail(401, 'Please log in again.');
  }
  if (Date.now() - new Date(session.last_seen_at).getTime() > 10 * 60 * 1000) {
    db.from('app_admin_sessions').update({ last_seen_at: new Date().toISOString() }).eq('id', session.id).then(() => {});
  }
  req.admin = admin;
  req.sessionId = session.id;
  next();
});

/** Only the owner may manage other admins. */
export function requireOwner(req, res, next) {
  if (req.admin?.role !== 'owner') return res.status(403).json({ success: false, error: 'Only the owner can do this.' });
  next();
}
