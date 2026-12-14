// Checks "Authorization: Bearer <token>" and loads the vendor.
import { db } from '../config/supabase.js';
import { verifyToken } from '../lib/token.js';
import { check, fail, handle } from '../lib/http.js';
import { isUuid } from '../lib/validate.js';
import { approvalOf } from '../lib/approval.js';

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
  // Waiting time over and no admin answered: the account opens by itself.
  const approval = approvalOf(vendor);
  if (approval.autoApprovedNow) {
    const { data } = await db.from('app_vendors')
      .update({ approved_at: approval.approvedAt, approved_by: 'auto' })
      .eq('id', vendor.id).is('approved_at', null).select('*').maybeSingle();
    Object.assign(vendor, data || { approved_at: approval.approvedAt, approved_by: 'auto' });
  }
  req.vendor = vendor;
  req.sessionId = session.id;
  next();
});

/** Shops, products, services, events and orders open only after approval. */
export const requireApproved = [requireVendor, (req, res, next) => {
  const { state } = approvalOf(req.vendor);
  if (state === 'approved') return next();
  res.status(403).json({
    success: false,
    error: state === 'pending'
      ? 'Your business profile is being checked by Passwala. It opens soon.'
      : 'Complete your business profile first.',
    approval: state,
  });
}];
