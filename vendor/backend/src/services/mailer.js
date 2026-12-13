// Sends the email verification code when EMAIL_CODES_VIA=server.
//   BREVO_API_KEY (+ MAIL_FROM): HTTPS API, works on Render free.
//   SMTP_HOST, SMTP_PORT, SMTP_USER, SMTP_PASS, MAIL_FROM: plain SMTP (Gmail, ...).
// With neither: in development the code is printed in the log, in
// production sending fails with a clear error.
import nodemailer from 'nodemailer';
import { env } from '../config/env.js';

let transport;

const smtpConfigured = () => Boolean(env.smtp.host && env.smtp.user && env.smtp.pass);
export const mailConfigured = () => Boolean(env.brevoApiKey) || smtpConfigured();

function parseFrom(from) {
  const m = /^\s*(.*?)\s*<([^>]+)>\s*$/.exec(from || '');
  if (m) return { name: m[1].replace(/^"|"$/g, '') || 'Passwala Business', email: m[2].trim() };
  return { name: 'Passwala Business', email: (from || '').trim() };
}

function getTransport() {
  transport ??= nodemailer.createTransport({
    host: env.smtp.host,
    port: env.smtp.port,
    secure: env.smtp.port === 465,
    auth: { user: env.smtp.user, pass: env.smtp.pass },
    connectionTimeout: 10_000,
    greetingTimeout: 10_000,
    socketTimeout: 15_000,
  });
  return transport;
}

async function sendWithBrevo({ to, subject, text, html }) {
  const sender = parseFrom(env.smtp.from || env.smtp.user);
  if (!sender.email) throw new Error('MAIL_FROM is not set (needed for Brevo)');
  const res = await fetch('https://api.brevo.com/v3/smtp/email', {
    method: 'POST',
    headers: { 'api-key': env.brevoApiKey, 'content-type': 'application/json', accept: 'application/json' },
    body: JSON.stringify({ sender, to: [{ email: to }], subject, textContent: text, htmlContent: html }),
    signal: AbortSignal.timeout(15_000),
  });
  if (!res.ok) {
    const body = await res.text().catch(() => '');
    throw new Error(`Brevo ${res.status}: ${body.slice(0, 300)}`);
  }
}

/** Returns { provider }. Throws when the mail could not be sent. */
export async function sendEmailCode(to, code) {
  if (!mailConfigured()) {
    if (env.isProduction) throw new Error('Email is not configured (set EMAIL_CODES_VIA=supabase, BREVO_API_KEY or SMTP_*)');
    console.warn(`⚠️  [MOCK] Vendor email code for ${to}: ${code}`);
    return { provider: 'mock' };
  }
  const mail = {
    to,
    subject: `${code} is your Passwala Business email code`,
    text: `Your Passwala Business email verification code is ${code}.\n\nIt is valid for 10 minutes. If you did not ask for it, ignore this email.`,
    html: `<div style="font-family:Arial,sans-serif;max-width:420px;margin:auto;padding:24px;border:1px solid #eee;border-radius:12px">
<h2 style="color:#FF6B00;margin:0 0 12px">Passwala Business</h2>
<p style="color:#333">Your email verification code is</p>
<p style="font-size:32px;font-weight:bold;letter-spacing:6px;color:#111;margin:8px 0 16px">${code}</p>
<p style="color:#777;font-size:13px">It is valid for 10 minutes. If you did not ask for it, you can ignore this email.</p>
</div>`,
  };

  if (env.brevoApiKey) {
    await sendWithBrevo(mail);
    return { provider: 'brevo' };
  }
  await getTransport().sendMail({ from: env.smtp.from || `Passwala Business <${env.smtp.user}>`, ...mail });
  return { provider: 'smtp' };
}
