import { createClient } from '@supabase/supabase-js';
import { createPgDb } from './pgdb.js';
import { env } from './env.js';

// The database client used by every route. With DATABASE_URL the backend talks
// straight to PostgreSQL (see pgdb.js); otherwise it falls back to Supabase's
// API. The credentials stay on the server and never go into a mobile app.
export const db = env.databaseUrl
  ? createPgDb(env.databaseUrl, { ssl: env.databaseSsl, max: env.databasePoolMax })
  : env.supabaseUrl && env.supabaseSecretKey
    ? createClient(env.supabaseUrl, env.supabaseSecretKey, {
      auth: { persistSession: false, autoRefreshToken: false },
    })
    : null;
