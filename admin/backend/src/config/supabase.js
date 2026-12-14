import { createClient } from '@supabase/supabase-js';
import { env } from './env.js';

// Server-only client with the secret key. Never send this key to the app.
export const db = env.supabaseUrl && env.supabaseSecretKey
  ? createClient(env.supabaseUrl, env.supabaseSecretKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  })
  : null;
