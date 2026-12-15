// Owner-only settings: who gets the login code and alerts, and the WhatsApp
// API used by all three servers (customer, vendor and admin).
import express from 'express';
import { check, fail, handle } from '../lib/http.js';
import { loginCodeActive, readSetting, securitySettings, writeSetting } from '../lib/settings.js';
import { env } from '../config/env.js';
import { requireOwner } from '../middleware/auth.js';
import { audit } from '../services/audit.js';
import {
  WHATSAPP_PROVIDERS, clearWhatsappCache, sendWhatsAppMessage, sendWithSettings, whatsappConfig,
} from '../services/whatsapp.js';
import { db } from '../config/supabase.js';

const router = express.Router();
router.use('/settings', requireOwner);

const MAX_PHONES = 5;
const isSecret = (key) => /KEY|TOKEN|SID|AUTH/.test(key);
const hint = (value) => (value.length > 4 ? `••••${value.slice(-4)}` : '••••');

function phoneList(raw, label) {
  if (!Array.isArray(raw)) fail(400, `${label}: send a list of numbers.`);
  const out = [];
  for (const item of raw) {
    const p = String(item ?? '').replace(/\D/g, '').replace(/^91(?=\d{10}$)/, '');
    if (!/^[6-9]\d{9}$/.test(p)) fail(400, `${label}: "${item}" is not a valid 10 digit mobile number.`);
    if (!out.includes(p)) out.push(p);
  }
  if (out.length > MAX_PHONES) fail(400, `${label}: at most ${MAX_PHONES} numbers.`);
  return out;
}

async function whatsappView() {
  const saved = (await readSetting('whatsapp')).value;
  const current = await whatsappConfig();
  const envProvider = (process.env.WHATSAPP_PROVIDER || 'mock').toLowerCase().trim();
  const fields = {};
  for (const keys of Object.values(WHATSAPP_PROVIDERS)) {
    for (const key of keys) {
      const value = saved?.keys?.[key] || '';
      fields[key] = {
        saved: Boolean(value),
        // Secrets never go back to the browser in full.
        value: value && !isSecret(key) ? value : '',
        hint: value && isSecret(key) ? hint(value) : '',
        secret: isSecret(key),
        inServerSettings: Boolean(process.env[key]),
      };
    }
  }
  return {
    provider: current.provider,
    source: current.source, // 'admin' = saved here, 'env' = Render settings
    savedProvider: saved?.provider ?? null,
    envProvider,
    providers: WHATSAPP_PROVIDERS,
    fields,
  };
}

router.get('/settings', handle(async (req, res) => {
  const security = await securitySettings();
  const whatsapp = await whatsappView();
  res.json({
    success: true,
    ready: security.ready,
    security: {
      otpPhones: security.otpPhones,
      alertPhones: security.alertPhones,
      codeActive: loginCodeActive(security, whatsapp.provider, env.isProduction),
    },
    whatsapp,
  });
}));

router.put('/settings/security', handle(async (req, res) => {
  const otpPhones = phoneList(req.body?.otpPhones, 'Login code numbers');
  const alertPhones = phoneList(req.body?.alertPhones, 'Alert numbers');
  await writeSetting('admin_security', { otpPhones, alertPhones }, req.admin.email);
  await audit(req, 'update_login_security', 'settings', 'admin_security', { otpPhones: otpPhones.length, alertPhones: alertPhones.length });
  res.json({ success: true, security: { otpPhones, alertPhones } });
}));

/** Keys for one provider from the request, keeping saved ones left blank. */
function mergeKeys(provider, given, savedKeys) {
  const keys = {};
  for (const key of WHATSAPP_PROVIDERS[provider]) {
    const v = given?.[key];
    if (typeof v === 'string' && v.trim()) {
      if (v.trim().length > 500) fail(400, `${key} is too long.`);
      keys[key] = v.trim();
    } else if (savedKeys?.[key]) {
      keys[key] = savedKeys[key];
    }
  }
  return keys;
}

router.put('/settings/whatsapp', handle(async (req, res) => {
  const provider = String(req.body?.provider ?? '').toLowerCase();
  if (!WHATSAPP_PROVIDERS[provider]) fail(400, 'Choose a WhatsApp provider.');
  const saved = (await readSetting('whatsapp')).value;
  const keys = mergeKeys(provider, req.body?.keys, saved?.provider === provider ? saved.keys : null);
  const missing = WHATSAPP_PROVIDERS[provider].filter((k) => !keys[k] && !process.env[k]);
  if (missing.length) fail(400, `Fill in ${missing.join(', ')}.`);
  await writeSetting('whatsapp', { provider, keys }, req.admin.email);
  clearWhatsappCache();
  await audit(req, 'update_whatsapp_api', 'settings', 'whatsapp', { provider });
  res.json({ success: true, whatsapp: await whatsappView() });
}));

// Back to the server (Render) settings.
router.delete('/settings/whatsapp', handle(async (req, res) => {
  check(await db.from('app_settings').delete().eq('key', 'whatsapp'));
  clearWhatsappCache();
  await audit(req, 'reset_whatsapp_api', 'settings', 'whatsapp');
  res.json({ success: true, whatsapp: await whatsappView() });
}));

// Sends a test message, with the saved settings or with the ones on screen.
router.post('/settings/whatsapp/test', handle(async (req, res) => {
  const [phone] = phoneList([req.body?.phone], 'Test number');
  if (!phone) fail(400, 'Enter a mobile number for the test.');
  const text = `Passwala test message: the WhatsApp API works (${new Date().toLocaleString('en-IN', { timeZone: 'Asia/Kolkata', timeStyle: 'short', dateStyle: 'medium' })}).`;
  const provider = req.body?.provider ? String(req.body.provider).toLowerCase() : null;
  let sent;
  try {
    if (provider) {
      if (!WHATSAPP_PROVIDERS[provider]) fail(400, 'Choose a WhatsApp provider.');
      const saved = (await readSetting('whatsapp')).value;
      sent = await sendWithSettings(provider, mergeKeys(provider, req.body?.keys, saved?.provider === provider ? saved.keys : null), phone, text);
    } else {
      sent = await sendWhatsAppMessage(phone, text);
    }
  } catch (err) {
    if (err.status) throw err;
    fail(502, `Not sent: ${String(err.message).slice(0, 240)}`);
  }
  if (sent.provider === 'mock' && process.env.NODE_ENV === 'production') {
    fail(400, 'Mock sends nothing. Choose a real provider.');
  }
  res.json({ success: true, provider: sent.provider });
}));

export default router;
