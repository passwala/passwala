/** The user fields the app is allowed to see. */
export function publicUser(u) {
  return {
    id: u.id,
    phone: u.phone,
    phoneNumber: u.phone ? `+91${u.phone}` : null,
    email: u.email,
    name: u.full_name,
    displayName: u.full_name,
    avatarUrl: u.avatar_url,
    walletBalance: Number(u.wallet_balance ?? 0),
    hasPassword: Boolean(u.password_hash),
    emailVerified: Boolean(u.email && u.email_verified_at),
    createdAt: u.created_at,
  };
}
