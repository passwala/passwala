// Sends WhatsApp / SMS messages: login OTPs and short alerts.
//
// Which provider and keys are used:
//   1. Saved in the admin panel (Settings > WhatsApp API), stored in the
//      app_settings table (key 'whatsapp'). Read again every minute.
//   2. Otherwise the server environment (Render / .env): WHATSAPP_PROVIDER
//      and the provider's keys.
// Providers and their keys:
//   fast2sms   FAST2SMS_API_KEY                          (OTP only)
//   2factor    TWOFACTOR_API_KEY                         (OTP only)
//   ultramsg   ULTRAMSG_INSTANCE_ID, ULTRAMSG_TOKEN
//   twilio     TWILIO_ACCOUNT_SID, TWILIO_AUTH_TOKEN, TWILIO_WHATSAPP_NUMBER
//   evolution  EVOLUTION_API_URL, EVOLUTION_INSTANCE, EVOLUTION_API_KEY
//   n8n        N8N_WHATSAPP_WEBHOOK_URL
//   mock       (default) nothing is sent; the text is printed in the server log
// This file is the same in the customer, vendor and admin servers.
import { db } from '../config/supabase.js';

const OTP_BRAND = 'Passwala Business';
const isProduction = process.env.NODE_ENV === 'production';

export const WHATSAPP_PROVIDERS = {
  evolution: ['EVOLUTION_API_URL', 'EVOLUTION_INSTANCE', 'EVOLUTION_API_KEY'],
  ultramsg: ['ULTRAMSG_INSTANCE_ID', 'ULTRAMSG_TOKEN'],
  twilio: ['TWILIO_ACCOUNT_SID', 'TWILIO_AUTH_TOKEN', 'TWILIO_WHATSAPP_NUMBER'],
  n8n: ['N8N_WHATSAPP_WEBHOOK_URL'],
  fast2sms: ['FAST2SMS_API_KEY'],
  '2factor': ['TWOFACTOR_API_KEY'],
  mock: [],
};

// Each call to the provider gets at most 15 s, so a stuck provider gives a
// quick "try again" instead of a long wait.
const WHATSAPP_TIMEOUT_MS = 15_000;
const fetch = (url, options = {}) =>
  globalThis.fetch(url, { signal: AbortSignal.timeout(WHATSAPP_TIMEOUT_MS), ...options });

// ------------------------------------------------------------ settings
const CACHE_MS = 60_000;
let cache = { at: 0, value: null };

/** The admin panel's saved WhatsApp settings, or null. */
export async function savedWhatsappSettings() {
  if (Date.now() - cache.at < CACHE_MS) return cache.value;
  let value = null;
  if (db) {
    try {
      const { data, error } = await db.from('app_settings').select('value').eq('key', 'whatsapp').maybeSingle();
      // No table yet (SQL not run) or nothing saved: use the environment.
      if (!error && data?.value?.provider && WHATSAPP_PROVIDERS[data.value.provider]) value = data.value;
    } catch { /* database down: use the environment */ }
  }
  cache = { at: Date.now(), value };
  return value;
}

/** Forget the cached settings (after the admin panel saves new ones). */
export function clearWhatsappCache() {
  cache = { at: 0, value: null };
}

/** The provider and keys in use right now, and where they came from. */
export async function whatsappConfig() {
  const saved = await savedWhatsappSettings();
  if (saved) {
    const keys = { ...process.env };
    for (const [k, v] of Object.entries(saved.keys || {})) if (typeof v === 'string' && v.trim()) keys[k] = v.trim();
    return { provider: saved.provider, keys, source: 'admin' };
  }
  let provider = (process.env.WHATSAPP_PROVIDER || 'mock').toLowerCase().trim();
  if (provider === 'evolution_v2') provider = 'evolution';
  return { provider: WHATSAPP_PROVIDERS[provider] ? provider : 'mock', keys: process.env, source: 'env' };
}

// ------------------------------------------------------------ sending
/** Messages "sent" in mock mode, for tests. Empty in production. */
export const mockOutbox = [];

function need(cfg, ...names) {
  const missing = names.filter((n) => !cfg.keys[n]);
  if (missing.length) throw new Error(`${cfg.provider}: missing ${missing.join(', ')}`);
}

async function ensureOk(res, name) {
  if (!res.ok) throw new Error(`${name} failed: ${res.status} ${await res.text()}`);
}

const masked = (tenDigit) => `+91 ${tenDigit.slice(0, 2)}******${tenDigit.slice(-2)}`;

async function deliver(cfg, phone, text, otp) {
  const tenDigit = String(phone).replace(/\D/g, '').slice(-10);
  const recipient = `91${tenDigit}`;
  const e = cfg.keys;
  // Which number the message goes to (masked), to check deliveries in the log.
  console.log(`${otp ? 'OTP' : 'Message'} via ${cfg.provider} (${cfg.source}) to ${masked(tenDigit)}`);

  switch (cfg.provider) {
    case 'fast2sms': {
      if (!otp) throw new Error('Fast2SMS can only send OTP codes, not messages.');
      need(cfg, 'FAST2SMS_API_KEY');
      const res = await fetch('https://www.fast2sms.com/dev/bulkV2', {
        method: 'POST',
        headers: { authorization: e.FAST2SMS_API_KEY, 'Content-Type': 'application/json' },
        body: JSON.stringify({ route: 'otp', variables_values: otp, numbers: tenDigit }),
      });
      const data = await res.json();
      if (!data.return) throw new Error(`Fast2SMS failed: ${JSON.stringify(data)}`);
      return { provider: 'fast2sms' };
    }
    case '2factor': {
      if (!otp) throw new Error('2Factor can only send OTP codes, not messages.');
      need(cfg, 'TWOFACTOR_API_KEY');
      const res = await fetch(`https://2factor.in/API/V1/${e.TWOFACTOR_API_KEY}/SMS/${tenDigit}/${otp}/OTP1`);
      const data = await res.json();
      if (data.Status !== 'Success') throw new Error(`2Factor failed: ${JSON.stringify(data)}`);
      return { provider: '2factor' };
    }
    case 'ultramsg': {
      need(cfg, 'ULTRAMSG_INSTANCE_ID', 'ULTRAMSG_TOKEN');
      const res = await fetch(`https://api.ultramsg.com/${e.ULTRAMSG_INSTANCE_ID}/messages/chat`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: new URLSearchParams({ token: e.ULTRAMSG_TOKEN, to: `+${recipient}`, body: text }),
      });
      await ensureOk(res, 'UltraMsg');
      return { provider: 'ultramsg' };
    }
    case 'twilio': {
      need(cfg, 'TWILIO_ACCOUNT_SID', 'TWILIO_AUTH_TOKEN', 'TWILIO_WHATSAPP_NUMBER');
      const auth = Buffer.from(`${e.TWILIO_ACCOUNT_SID}:${e.TWILIO_AUTH_TOKEN}`).toString('base64');
      const res = await fetch(`https://api.twilio.com/2010-04-01/Accounts/${e.TWILIO_ACCOUNT_SID}/Messages.json`, {
        method: 'POST',
        headers: { Authorization: `Basic ${auth}`, 'Content-Type': 'application/x-www-form-urlencoded' },
        body: new URLSearchParams({ From: `whatsapp:${e.TWILIO_WHATSAPP_NUMBER}`, To: `whatsapp:+${recipient}`, Body: text }),
      });
      await ensureOk(res, 'Twilio');
      return { provider: 'twilio' };
    }
    case 'evolution': {
      need(cfg, 'EVOLUTION_API_URL', 'EVOLUTION_INSTANCE', 'EVOLUTION_API_KEY');
      const base = e.EVOLUTION_API_URL.replace(/\/+$/, '');
      const headers = { apikey: e.EVOLUTION_API_KEY };
      const stateRes = await fetch(`${base}/instance/connectionState/${e.EVOLUTION_INSTANCE}`, { headers });
      const stateData = await stateRes.json().catch(() => ({}));
      const state = stateData?.instance?.state || stateData?.state || stateData?.status;
      if (state !== 'open') throw new Error(`Evolution instance is not connected (state: ${state})`);
      const res = await fetch(`${base}/message/sendText/${e.EVOLUTION_INSTANCE}`, {
        method: 'POST',
        headers: { ...headers, 'Content-Type': 'application/json' },
        body: JSON.stringify({ number: recipient, text }),
      });
      await ensureOk(res, 'Evolution');
      return { provider: 'evolution' };
    }
    case 'n8n': {
      need(cfg, 'N8N_WHATSAPP_WEBHOOK_URL');
      const res = await fetch(e.N8N_WHATSAPP_WEBHOOK_URL, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ phone: recipient, tenDigit, otp: otp ?? null, message: text }),
      });
      await ensureOk(res, 'n8n');
      return { provider: 'n8n' };
    }
    default:
      if (isProduction) {
        console.error('❌ No WhatsApp provider set: messages are NOT being sent.');
      } else {
        console.warn(`⚠️  [MOCK] to ${tenDigit}: ${text}`);
        mockOutbox.push({ phone: tenDigit, text, otp: otp ?? null });
      }
      return { provider: 'mock' };
  }
}

/** Sends a login OTP. */
export async function sendOtp(phone, otp, brand = OTP_BRAND) {
  // Test mode (OTP_TEST_MODE=true): the code is fixed, so there is nothing to send.
  if (process.env.OTP_TEST_MODE === 'true') return { provider: 'mock' };
  const text = `${otp} is your ${brand} OTP. Valid for 5 minutes. Do not share it with anyone.`;
  return deliver(await whatsappConfig(), phone, text, otp);
}

/** Sends a plain WhatsApp message (alerts, tests). */
export async function sendWhatsAppMessage(phone, text) {
  return deliver(await whatsappConfig(), phone, text, null);
}

/** Sends with the given settings (to test them before saving). */
export async function sendWithSettings(provider, keys, phone, text) {
  const merged = { ...process.env };
  for (const [k, v] of Object.entries(keys || {})) if (typeof v === 'string' && v.trim()) merged[k] = v.trim();
  return deliver({ provider, keys: merged, source: 'test' }, phone, text, null);
}
