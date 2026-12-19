// A new business account opens in three steps:
//   1. "incomplete": the vendor fills the whole profile (100%) and submits it.
//   2. "pending":    Passwala checks it. An admin can approve it at once in the
//                    admin panel; if nobody does, it is approved by itself after
//                    AUTO_APPROVE_MINUTES.
//   3. "approved":   the app opens the dashboard; shops, products and orders work.
// The admin panel (admin/backend/src/lib/approval.js) uses the same rule.

const minutes = Number(process.env.VENDOR_AUTO_APPROVE_MINUTES);
export const AUTO_APPROVE_MINUTES = minutes > 0 ? minutes : 30;

/** Steps of the profile, in the order the app shows them. */
export const PROFILE_STEPS = ['owner', 'business', 'address', 'identity', 'email', 'photo'];

/** Which profile steps are still missing. */
export function missingSteps(v) {
  const has = (x) => typeof x === 'string' && x.trim().length > 0;
  const done = {
    owner: has(v.full_name) && has(v.phone),
    business: has(v.business_name) && has(v.vendor_type),
    address: has(v.address_line) && has(v.city) && has(v.state) && has(v.pincode),
    identity: has(v.aadhaar_last4),
    email: has(v.email) && Boolean(v.email_verified_at),
    photo: has(v.photo_url),
  };
  return PROFILE_STEPS.filter((s) => !done[s]);
}

/** True when the database has the approval columns (vendor_database.sql was run). */
export const hasApprovalColumns = (v) => Object.prototype.hasOwnProperty.call(v, 'submitted_at');

/**
 * The account's approval state right now.
 * `autoApprovedNow` is set when the waiting time has just run out, so the
 * caller can save it.
 */
export function approvalOf(v, now = Date.now()) {
  // Old database without the columns: nothing to wait for.
  if (!hasApprovalColumns(v)) return { state: 'approved', approvedAt: null, approvedBy: null };
  if (v.approved_at) return { state: 'approved', approvedAt: v.approved_at, approvedBy: v.approved_by || null };
  if (!v.submitted_at) return { state: 'incomplete' };
  const autoAt = new Date(new Date(v.submitted_at).getTime() + AUTO_APPROVE_MINUTES * 60 * 1000);
  if (now >= autoAt.getTime()) {
    return { state: 'approved', approvedAt: autoAt.toISOString(), approvedBy: 'auto', autoApprovedNow: true };
  }
  return { state: 'pending', submittedAt: v.submitted_at, autoApproveAt: autoAt.toISOString() };
}
