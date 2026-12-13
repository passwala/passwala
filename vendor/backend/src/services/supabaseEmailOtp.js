// Email codes sent and checked by Supabase Auth (Supabase → Authentication →
// Emails, with your own SMTP such as Gmail). Supabase's servers send the mail,
// so this works even where the host (Render free plan) blocks SMTP ports.
// Turn on with EMAIL_CODES_VIA=supabase.
import { createClient } from '@supabase/supabase-js';
import { env } from '../config/env.js';

// A fresh client per call: verifyOtp stores a user session on the client it
// runs on, and that must never replace the secret key on the shared `db`.
const authClient = () => createClient(env.supabaseUrl, env.supabaseSecretKey, {
  auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
});

const isRateLimit = (error) => error?.status === 429 || /rate limit|security purposes|seconds/i.test(error?.message || '');

/**
 * Make sure Supabase Auth has this email as a confirmed user. For a brand-new
 * user Supabase would otherwise mail its "Confirm signup" template (a link,
 * no code); an existing confirmed user always gets the "Magic Link" template,
 * which is the one set up to show the 6 digit {{ .Token }}.
 */
async function ensureConfirmedAuthUser(client, email) {
  const { error } = await client.auth.admin.createUser({ email, email_confirm: true });
  if (!error) return;
  if (error.status === 422 || /already|registered|exists/i.test(error.message || '')) return;
  console.warn('supabase auth user create failed:', error.status, error.code, error.message);
}

/** Returns null on success, or { status, message } for the app. */
export async function supabaseSendEmailCode(email) {
  const client = authClient();
  await ensureConfirmedAuthUser(client, email);
  const { error } = await client.auth.signInWithOtp({ email, options: { shouldCreateUser: true } });
  if (!error) return null;
  console.error('supabase email code send failed:', error.status, error.code, error.message);
  if (isRateLimit(error)) return { status: 429, message: 'Please wait a minute before asking for another code.' };
  // "Error sending ... email": Supabase could not log in to the SMTP server set
  // in Authentication → Emails → SMTP Settings. Its Auth logs have the reason.
  return { status: 502, message: 'Could not send the email right now. Please try again later.' };
}

/** Returns null when the code is right, or { status, message }. */
export async function supabaseVerifyEmailCode(email, code) {
  const { data, error } = await authClient().auth.verifyOtp({ email, token: code, type: 'email' });
  if (!error && data?.user?.email?.toLowerCase() === String(email).toLowerCase()) return null;
  if (error) console.warn('supabase email code check failed:', error.status, error.code, error.message);
  if (isRateLimit(error)) return { status: 429, message: 'Too many tries. Please wait and try again.' };
  return { status: 400, message: 'Incorrect or expired code. Please try again or send a new code.' };
}
