// Sends the vendor login OTP. Same providers and keys as the customer API,
// chosen with WHATSAPP_PROVIDER:
//   fast2sms   FAST2SMS_API_KEY
//   2factor    TWOFACTOR_API_KEY
//   ultramsg   ULTRAMSG_INSTANCE_ID, ULTRAMSG_TOKEN
//   twilio     TWILIO_ACCOUNT_SID, TWILIO_AUTH_TOKEN, TWILIO_WHATSAPP_NUMBER
//   evolution  EVOLUTION_API_URL, EVOLUTION_INSTANCE, EVOLUTION_API_KEY
//   n8n        N8N_WHATSAPP_WEBHOOK_URL
//   mock       (default) nothing is sent; the OTP is printed in the server log
// All keys come from the environment; none are written in code.
import { env } from '../config/env.js';

// Each call to the WhatsApp provider gets at most 15 s. If the provider
// hangs, the user gets a clear "try again" quickly instead of a long wait.
const WHATSAPP_TIMEOUT_MS = 15_000;
const fetch = (url, options = {}) =>
  globalThis.fetch(url, { signal: AbortSignal.timeout(WHATSAPP_TIMEOUT_MS), ...options });
function need(...names) {
  const missing = names.filter((n) => !process.env[n]);
  if (missing.length) throw new Error(`${env.whatsappProvider}: missing ${missing.join(', ')}`);
}

async function ensureOk(res, name) {
  if (!res.ok) throw new Error(`${name} failed: ${res.status} ${await res.text()}`);
}

const timeout = () => AbortSignal.timeout(15_000);

export async function sendOtp(phone, otp) {
  const tenDigit = phone.slice(-10);
  const recipient = `91${tenDigit}`;
  const text = `${otp} is your Passwala Business OTP. Valid for 5 minutes. Do not share it with anyone.`;
  const e = process.env;
  console.log(`Vendor OTP via ${env.whatsappProvider} to +91 ${tenDigit.slice(0, 2)}******${tenDigit.slice(-2)}`);

  switch (env.whatsappProvider) {
    case 'fast2sms': {
      need('FAST2SMS_API_KEY');
      const res = await fetch('https://www.fast2sms.com/dev/bulkV2', {
        method: 'POST',
        headers: { authorization: e.FAST2SMS_API_KEY, 'Content-Type': 'application/json' },
        body: JSON.stringify({ route: 'otp', variables_values: otp, numbers: tenDigit }),
        signal: timeout(),
      });
      const data = await res.json();
      if (!data.return) throw new Error(`Fast2SMS failed: ${JSON.stringify(data)}`);
      return { provider: 'fast2sms' };
    }
    case '2factor': {
      need('TWOFACTOR_API_KEY');
      const res = await fetch(`https://2factor.in/API/V1/${e.TWOFACTOR_API_KEY}/SMS/${tenDigit}/${otp}/OTP1`, { signal: timeout() });
      const data = await res.json();
      if (data.Status !== 'Success') throw new Error(`2Factor failed: ${JSON.stringify(data)}`);
      return { provider: '2factor' };
    }
    case 'ultramsg': {
      need('ULTRAMSG_INSTANCE_ID', 'ULTRAMSG_TOKEN');
      const res = await fetch(`https://api.ultramsg.com/${e.ULTRAMSG_INSTANCE_ID}/messages/chat`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: new URLSearchParams({ token: e.ULTRAMSG_TOKEN, to: `+${recipient}`, body: text }),
        signal: timeout(),
      });
      await ensureOk(res, 'UltraMsg');
      return { provider: 'ultramsg' };
    }
    case 'twilio': {
      need('TWILIO_ACCOUNT_SID', 'TWILIO_AUTH_TOKEN', 'TWILIO_WHATSAPP_NUMBER');
      const auth = Buffer.from(`${e.TWILIO_ACCOUNT_SID}:${e.TWILIO_AUTH_TOKEN}`).toString('base64');
      const res = await fetch(`https://api.twilio.com/2010-04-01/Accounts/${e.TWILIO_ACCOUNT_SID}/Messages.json`, {
        method: 'POST',
        headers: { Authorization: `Basic ${auth}`, 'Content-Type': 'application/x-www-form-urlencoded' },
        body: new URLSearchParams({ From: `whatsapp:${e.TWILIO_WHATSAPP_NUMBER}`, To: `whatsapp:+${recipient}`, Body: text }),
        signal: timeout(),
      });
      await ensureOk(res, 'Twilio');
      return { provider: 'twilio' };
    }
    case 'evolution':
    case 'evolution_v2': {
      need('EVOLUTION_API_URL', 'EVOLUTION_INSTANCE', 'EVOLUTION_API_KEY');
      const base = e.EVOLUTION_API_URL.replace(/\/+$/, '');
      const headers = { apikey: e.EVOLUTION_API_KEY };
      const stateRes = await fetch(`${base}/instance/connectionState/${e.EVOLUTION_INSTANCE}`, { headers, signal: timeout() });
      const stateData = await stateRes.json().catch(() => ({}));
      const state = stateData?.instance?.state || stateData?.state || stateData?.status;
      if (state !== 'open') throw new Error(`Evolution instance is not connected (state: ${state})`);
      const res = await fetch(`${base}/message/sendText/${e.EVOLUTION_INSTANCE}`, {
        method: 'POST',
        headers: { ...headers, 'Content-Type': 'application/json' },
        body: JSON.stringify({ number: recipient, text }),
        signal: timeout(),
      });
      await ensureOk(res, 'Evolution');
      return { provider: 'evolution' };
    }
    case 'n8n': {
      need('N8N_WHATSAPP_WEBHOOK_URL');
      const res = await fetch(e.N8N_WHATSAPP_WEBHOOK_URL, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ phone: recipient, tenDigit, otp, message: text, app: 'vendor' }),
        signal: timeout(),
      });
      await ensureOk(res, 'n8n');
      return { provider: 'n8n' };
    }
    default:
      if (env.isProduction) {
        console.error('❌ WHATSAPP_PROVIDER is not set: vendor OTP messages are NOT being sent.');
      } else {
        console.warn(`⚠️  [MOCK] Vendor OTP for ${tenDigit}: ${otp}`);
      }
      return { provider: 'mock' };
  }
}
