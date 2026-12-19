// Settings saved from the admin panel, in the app_settings table.
import { db } from '../config/supabase.js';
import { check, fail } from '../lib/http.js';

const tableMissing = (error) =>
  error && (error.code === '42P01' || error.code === 'PGRST205' || /app_settings/.test(error.message || ''));

/**
 * Reads one setting. Returns { ready, value, updatedAt, updatedBy }:
 * ready is false until admin_database.sql has created the table.
 */
export async function readSetting(key) {
  const { data, error } = await db.from('app_settings').select('value, updated_at, updated_by').eq('key', key).maybeSingle();
  if (tableMissing(error)) return { ready: false, value: null };
  check({ data, error });
  return { ready: true, value: data?.value ?? null, updatedAt: data?.updated_at ?? null, updatedBy: data?.updated_by ?? null };
}

export async function writeSetting(key, value, adminEmail) {
  const { error } = await db.from('app_settings').upsert({
    key, value, updated_by: adminEmail ?? null, updated_at: new Date().toISOString(),
  });
  if (tableMissing(error)) fail(503, 'Run database/admin_database.sql first.');
  check({ data: null, error });
}

const tenDigits = (list) => (Array.isArray(list) ? list : [])
  .map((p) => String(p).replace(/\D/g, '').slice(-10))
  .filter((p) => /^[6-9]\d{9}$/.test(p));

/**
 * Is the login code really asked? Only with numbers set and a WhatsApp
 * provider that sends (online, "mock" sends nothing: asking for a code that
 * never comes would lock everyone out, so the password alone is used).
 */
export function loginCodeActive(security, provider, isProduction) {
  return security.otpPhones.length > 0 && !(isProduction && provider === 'mock');
}

/** Numbers that get the admin login code and the login alerts. */
export async function securitySettings() {
  const s = await readSetting('admin_security');
  const v = s.value || {};
  return { ready: s.ready, otpPhones: tenDigits(v.otpPhones), alertPhones: tenDigits(v.alertPhones) };
}
