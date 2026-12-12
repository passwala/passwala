// Sends email over SMTP (Gmail, Brevo, ...). Settings come from .env:
//   SMTP_HOST, SMTP_PORT, SMTP_USER, SMTP_PASS, MAIL_FROM
// Without SMTP_HOST, nothing is sent: in development the code is printed in
// the server log, in production sending fails with a clear error.
import nodemailer from 'nodemailer';
import { env } from '../config/env.js';

let transport;

export const mailConfigured = () => Boolean(env.smtp.host && env.smtp.user && env.smtp.pass);

function getTransport() {
  transport ??= nodemailer.createTransport({
    host: env.smtp.host,
    port: env.smtp.port,
    secure: env.smtp.port === 465,
    auth: { user: env.smtp.user, pass: env.smtp.pass },
  });
  return transport;
}

/** Returns { provider }. Throws when the mail could not be sent. */
export async function sendEmailCode(to, code) {
  if (!mailConfigured()) {
    if (env.isProduction) throw new Error('SMTP is not configured');
    console.warn(`⚠️  [MOCK] Email code for ${to}: ${code}`);
    return { provider: 'mock' };
  }
  await getTransport().sendMail({
    from: env.smtp.from || `Passwala <${env.smtp.user}>`,
    to,
    subject: `${code} is your Passwala email code`,
    text: `Your Passwala email verification code is ${code}.\n\nIt is valid for 10 minutes. If you did not ask for it, ignore this email.`,
    html: `<div style="font-family:Arial,sans-serif;max-width:420px;margin:auto;padding:24px;border:1px solid #eee;border-radius:12px">
<h2 style="color:#FF6B00;margin:0 0 12px">Passwala</h2>
<p style="color:#333">Your email verification code is</p>
<p style="font-size:32px;font-weight:bold;letter-spacing:6px;color:#111;margin:8px 0 16px">${code}</p>
<p style="color:#777;font-size:13px">It is valid for 10 minutes. If you did not ask for it, you can ignore this email.</p>
</div>`,
  });
  return { provider: 'smtp' };
}
