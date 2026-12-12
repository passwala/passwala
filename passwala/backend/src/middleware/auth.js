// Checks the "Authorization: Bearer <token>" header and loads the user.
import { db } from '../config/supabase.js';
import { verifyToken } from '../lib/token.js';
import { check, fail, handle } from '../lib/http.js';
import { isUuid } from '../lib/validate.js';

export const requireUser = handle(async (req, res, next) => {
  const header = req.get('authorization') || '';
  const claims = verifyToken(header.startsWith('Bearer ') ? header.slice(7) : null);
  if (!claims || !isUuid(claims.sessionId) || !isUuid(claims.userId)) fail(401, 'Please log in again.');

  const session = check(await db.from('app_sessions').select('*, user:app_users(*)')
    .eq('id', claims.sessionId).maybeSingle());
  const user = session?.user;
  if (!session || session.revoked_at || new Date(session.expires_at) < new Date()
    || session.user_id !== claims.userId || !user?.is_active) {
    fail(401, 'Please log in again.');
  }
  // Note when the device was last used (at most once an hour).
  if (Date.now() - new Date(session.last_seen_at).getTime() > 60 * 60 * 1000) {
    db.from('app_sessions').update({ last_seen_at: new Date().toISOString() }).eq('id', session.id).then(() => {});
  }
  req.user = user;
  req.sessionId = session.id;
  next();
});
