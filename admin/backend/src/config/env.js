// Reads and checks all settings from the environment (.env locally,
// the Render dashboard online). Import this before anything else.
import 'dotenv/config';
import crypto from 'crypto';

const isProduction = process.env.NODE_ENV === 'production';

let jwtSecret = process.env.JWT_SECRET;
if (jwtSecret && jwtSecret.length < 32) {
  console.error('JWT_SECRET is too short (need 32+ characters). Login is disabled.');
  jwtSecret = undefined;
}
if (!jwtSecret && !isProduction) {
  jwtSecret = crypto.randomBytes(48).toString('hex');
  console.warn('JWT_SECRET not set. Using a temporary one: admins must log in again after every restart.');
}

// Example values copied from .env.example count as "not set".
const real = (v) => (v && !/your-project-id|x{8,}/.test(v) ? v : undefined);

export const env = {
  isProduction,
  port: Number(process.env.PORT) || 5070,
  supabaseUrl: real(process.env.SUPABASE_URL),
  supabaseSecretKey: real(process.env.SUPABASE_SECRET_KEY),
  jwtSecret,
  // The first owner account: used only while there is no admin yet.
  bootstrapEmail: (process.env.ADMIN_EMAIL || '').trim().toLowerCase(),
  bootstrapPassword: process.env.ADMIN_PASSWORD || '',
};

export const isConfigured = Boolean(env.supabaseUrl && env.supabaseSecretKey && env.jwtSecret);

if (!env.supabaseUrl || !env.supabaseSecretKey) {
  console.warn('SUPABASE_URL / SUPABASE_SECRET_KEY not set. API routes will answer 503.');
}
if (env.supabaseSecretKey?.startsWith('sb_publishable_')) {
  console.error('SUPABASE_SECRET_KEY is a publishable (public) key. Use the sb_secret_... key.');
}
