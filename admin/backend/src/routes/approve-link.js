// Public one-tap approval page, opened from the WhatsApp message.
//   GET  /approve/vendor?t=...  shows the business and an "Approve" button
//   POST /approve/vendor        approves it (the token is checked again)
// The page is not behind the admin login: the signed token is the proof.
// A link preview that fetches the GET does NOT approve anything.
import express from 'express';
import { db } from '../config/supabase.js';
import { approvalLinksEnabled, readApprovalToken } from '../lib/approval-link.js';

const router = express.Router();

const SAFE_HEADERS = {
  'Cache-Control': 'no-store',
  'Content-Security-Policy': "default-src 'none'; style-src 'unsafe-inline'; form-action 'self'; frame-ancestors 'none'",
  'X-Content-Type-Options': 'nosniff',
  'Referrer-Policy': 'no-referrer',
  'X-Frame-Options': 'DENY',
  'X-Robots-Tag': 'noindex, nofollow',
};

const esc = (v) => String(v ?? '').replace(/[&<>"']/g, (c) => (
  { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]
));

function page(res, status, title, bodyHtml) {
  res.status(status).set(SAFE_HEADERS).type('html').send(`<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>${esc(title)}</title>
<style>
body{font-family:system-ui,Arial,sans-serif;background:#fff7f0;color:#1f1f1f;margin:0;padding:24px;display:flex;justify-content:center}
.card{background:#fff;border:1px solid #f1d9c4;border-radius:16px;max-width:420px;width:100%;padding:24px;box-sizing:border-box}
h1{font-size:20px;margin:0 0 12px}p{font-size:14px;line-height:1.5;color:#555;margin:6px 0}
dl{margin:14px 0;font-size:14px}dt{color:#888;font-size:12px;margin-top:8px}dd{margin:0;font-weight:600}
button{width:100%;margin-top:16px;padding:14px;border:0;border-radius:12px;background:#ff6b00;color:#fff;font-size:16px;font-weight:700}
</style></head><body><div class="card">${bodyHtml}</div></body></html>`);
}

async function vendorFor(token) {
  const link = readApprovalToken(token);
  if (!link) return { error: 'This link is invalid or has expired. Ask Passwala admin to approve from the admin panel.' };
  const { data, error } = await db.from('app_vendors')
    .select('id, business_name, city, vendor_type, submitted_at, approved_at')
    .eq('id', link.vendorId).maybeSingle();
  if (error || !data) return { error: 'This business could not be found.' };
  if (data.approved_at) return { done: 'This business is already approved.' };
  if (!data.submitted_at || data.submitted_at !== link.submittedAt) {
    return { error: 'This request was replaced by a newer submission. Use the newer WhatsApp message.' };
  }
  return { vendor: data, link };
}

router.get('/approve/vendor', async (req, res) => {
  if (!approvalLinksEnabled()) return page(res, 503, 'Not set up', '<h1>Not set up</h1><p>Approval links are not turned on yet.</p>');
  const found = await vendorFor(req.query.t);
  if (found.error) return page(res, 400, 'Approval', `<h1>Cannot approve</h1><p>${esc(found.error)}</p>`);
  if (found.done) return page(res, 200, 'Approved', `<h1>Approved</h1><p>${esc(found.done)}</p>`);
  const v = found.vendor;
  return page(res, 200, 'Approve business', `
    <h1>Approve this business?</h1>
    <p>Confirm to open the Passwala app for this business.</p>
    <dl>
      <dt>Business</dt><dd>${esc(v.business_name)}</dd>
      <dt>Type</dt><dd>${esc(v.vendor_type)}</dd>
      <dt>City</dt><dd>${esc(v.city)}</dd>
    </dl>
    <form method="post" action="/approve/vendor">
      <input type="hidden" name="t" value="${esc(req.query.t)}">
      <button type="submit">Approve</button>
    </form>`);
});

router.post('/approve/vendor', express.urlencoded({ extended: false, limit: '4kb' }), async (req, res) => {
  if (!approvalLinksEnabled()) return page(res, 503, 'Not set up', '<h1>Not set up</h1><p>Approval links are not turned on yet.</p>');
  const found = await vendorFor(req.body?.t);
  if (found.error) return page(res, 400, 'Approval', `<h1>Cannot approve</h1><p>${esc(found.error)}</p>`);
  if (found.done) return page(res, 200, 'Approved', `<h1>Approved</h1><p>${esc(found.done)}</p>`);
  const { data, error } = await db.from('app_vendors')
    .update({ approved_at: new Date().toISOString(), approved_by: 'whatsapp' })
    .eq('id', found.link.vendorId).is('approved_at', null)
    .eq('submitted_at', found.link.submittedAt)
    .select('business_name').maybeSingle();
  if (error) return page(res, 500, 'Error', '<h1>Could not approve</h1><p>Please try again in a minute.</p>');
  if (!data) return page(res, 200, 'Approved', '<h1>Approved</h1><p>This business is already approved.</p>');
  return page(res, 200, 'Approved', `<h1>Approved</h1><p>${esc(data.business_name)} is approved. The app opens its dashboard on the next check.</p>`);
});

export default router;
