import { db } from '../config/supabase.js';

/** Records a change made in the admin panel. Never fails the request. */
export async function audit(req, action, targetType, targetId, details = {}) {
  const { error } = await db.from('app_admin_audit').insert({
    admin_id: req.admin?.id ?? null,
    admin_email: req.admin?.email ?? null,
    action,
    target_type: targetType,
    target_id: targetId == null ? null : String(targetId),
    details,
  });
  if (error) console.warn('audit failed:', error.message);
}
