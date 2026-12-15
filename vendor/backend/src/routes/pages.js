// Public web pages for the Play Store listing: privacy policy, terms and
// account deletion (works without the app: WhatsApp code to the number).
// Same file in the customer and vendor servers; only SITE differs.
import express from 'express';

const SITE = {
  appName: 'This form deletes a <b>Passwala Business</b> account.',
  otherName: 'Passwala (customer)',
  otherUrl: 'https://passwala-app-api.onrender.com',
  api: '/api/vendor',
  deleted: '<li>Your business details, documents, photos and payout details.</li><li>Your shops, services and events are hidden from customers at once.</li><li>Customers keep the bills of orders they already placed.</li><li>You are logged out on every phone.</li>',
};
const UPDATED = '15 December 2026';

const PRIVACY = `
<h2>Who we are</h2>
<p>Passwala runs two mobile apps (for Android and iPhone): <b>Passwala</b> for customers, and <b>Passwala Business</b> for shops, service providers and event organisers. This policy covers both apps and this website.</p>

<h2>What we collect</h2>
<h3>Passwala (customers)</h3>
<ul>
<li>Your name, mobile number and, if you add it, your email address.</li>
<li>Delivery addresses you save, and your location while you use the app, if you allow it, to show shops, services and events near you.</li>
<li>Your orders, bookings, event tickets, saved items, reviews, wallet entries and support requests.</li>
</ul>
<h3>Passwala Business</h3>
<ul>
<li>Owner name, mobile number, email, business name, type and address.</li>
<li>GST number and licence number, if you give them. For Aadhaar we keep only the last 4 digits, to check identity; the full number is not stored.</li>
<li>Photos you upload (business, products, services, event posters) and documents you add.</li>
<li>Your shops, products, services, events, and the orders and bookings customers make with you.</li>
<li>The camera is used only when you scan a ticket QR code or take a photo. Pictures from ticket scanning are not saved.</li>
</ul>

<h2>How we use it</h2>
<ul>
<li>To log you in with a WhatsApp OTP or an email code, and to keep accounts safe.</li>
<li>To place, run and update orders, bookings and event tickets, and to send you updates about them.</li>
<li>To show customers nearby shops, services and events.</li>
<li>To check businesses before they can sell, and to handle support requests.</li>
</ul>

<h2>Who can see it</h2>
<ul>
<li>When a customer orders or books, that business sees the customer's name, mobile number and delivery address for that order.</li>
<li>Customers see a business's name, address, photos, prices and reviews.</li>
<li>Reviews show the reviewer's name.</li>
<li>Service providers that run the apps for us process data only for us: cloud hosting and database (Supabase, Render), and WhatsApp and email delivery of login codes.</li>
<li>We do not sell personal data and we do not show ads.</li>
</ul>

<h2>Security</h2>
<ul>
<li>All data is sent over encrypted connections (HTTPS).</li>
<li>Passwords are stored only as secure hashes. Login tokens are kept in the phone's encrypted storage.</li>
<li>App data is not included in phone backups.</li>
</ul>

<h2>Your choices</h2>
<ul>
<li>Edit your name, email and mobile number in the app's Profile. A new email or number is saved only after you verify it with a code.</li>
<li>Turn notifications, location and camera access off any time in your phone settings.</li>
<li>Delete your account any time, in the app or on <a href="/delete-account">this website</a>.</li>
</ul>

<h2>Children</h2>
<p>The apps are not meant for children under 13.</p>

<h2>Changes</h2>
<p>We may update this policy. The date at the top shows the latest version.</p>

<h2>Contact</h2>
<p>In the app: Profile → Help &amp; Support → Contact support.</p>
`;

const TERMS = `
<h2>Using Passwala</h2>
<p>Passwala connects customers with local shops, service providers and event organisers. Give correct details and keep your login to yourself.</p>
<h2>Orders and bookings</h2>
<ul>
<li>Prices, stock and availability are set by each business.</li>
<li>An order or booking is between the customer and that business. Passwala helps place and follow it.</li>
<li>Customers can cancel from My Bookings while the order is still open. Wallet payments for cancelled orders go back to the Passwala wallet.</li>
</ul>
<h2>Businesses</h2>
<ul>
<li>Business details must be true. Passwala checks each business before it can sell, and may suspend a business that misleads customers.</li>
<li>Each event ticket lets its holders in once.</li>
</ul>
<h2>Reviews</h2>
<p>Reviews must be honest and about your own experience. We may remove abusive or false reviews.</p>
<h2>Your account</h2>
<p>We may suspend accounts that misuse the apps. You can delete your account any time.</p>
<h2>Contact</h2>
<p>In the app: Profile → Help &amp; Support → Contact support.</p>
`;

const DELETE = `
<h2>Delete in the app</h2>
<ul>
<li><b>Passwala:</b> Profile → Delete Account. A code is sent to confirm.</li>
<li><b>Passwala Business:</b> Account → App Settings → Delete account. A code is sent on WhatsApp to confirm.</li>
</ul>
<h2>Delete here, without the app</h2>
<p>${SITE.appName} Enter the account's mobile number. We send a 6 digit code on WhatsApp to that number, and the account is deleted when you enter it.
For a <b>${SITE.otherName}</b> account, use <a href="${SITE.otherUrl}/delete-account">this page</a>.</p>
<form id="del-form" class="box" novalidate>
  <label for="del-phone">Mobile number</label>
  <div class="row"><span class="cc">+91</span><input id="del-phone" inputmode="numeric" maxlength="10" autocomplete="tel-national" placeholder="10 digit number"></div>
  <div id="del-step2" hidden>
    <label for="del-code">Code from WhatsApp</label>
    <input id="del-code" inputmode="numeric" maxlength="6" autocomplete="one-time-code" placeholder="6 digit code">
  </div>
  <p id="del-msg" class="msg" role="status"></p>
  <button id="del-btn" type="submit">Send code</button>
</form>
<h2>What is deleted</h2>
<ul>${SITE.deleted}</ul>
`;

function page(title, body) {
  return `<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>${title} · Passwala</title>
<style>
body{margin:0;font-family:system-ui,-apple-system,"Segoe UI",Roboto,sans-serif;color:#1f2937;background:#fff7f0;line-height:1.6}
header{background:linear-gradient(135deg,#ff8a1f,#ff5e00);color:#fff;padding:28px 20px}
header .in,main{max-width:760px;margin:0 auto}
header b{font-size:20px}header h1{margin:6px 0 0;font-size:28px}
main{background:#fff;padding:8px 22px 30px;margin-top:-10px;border-radius:16px 16px 0 0;box-shadow:0 4px 20px rgba(0,0,0,.05)}
h2{color:#ff5e00;margin-top:26px;font-size:19px}h3{font-size:15px;margin-bottom:4px}
a{color:#ff5e00}.updated{color:#6b7280;font-size:13px}
nav{margin:14px 0 0;font-size:14px}nav a{color:#fff;margin-right:14px}
.box{border:1px solid #fed7aa;background:#fffaf5;border-radius:14px;padding:16px;display:grid;gap:8px;max-width:380px}
.box input{font:inherit;padding:10px 12px;border:1.5px solid #e5e7eb;border-radius:10px;width:100%;box-sizing:border-box}
.row{display:flex;gap:8px;align-items:center}.cc{font-weight:600}
.box button{font:inherit;font-weight:700;padding:11px;border:0;border-radius:10px;background:#dc2626;color:#fff;cursor:pointer}
.box button:disabled{opacity:.6}.msg{margin:0;font-size:14px;min-height:20px}.msg.err{color:#dc2626}.msg.ok{color:#16a34a}
label{font-weight:600;font-size:14px}
</style></head><body>
<header><div class="in"><b>Passwala</b><h1>${title}</h1>
<nav><a href="/privacy">Privacy</a><a href="/terms">Terms</a><a href="/delete-account">Delete account</a></nav></div></header>
<main><p class="updated">Last updated: ${UPDATED}</p>${body}</main>
${title === 'Delete your account' ? '<script src="/delete-account.js"></script>' : ''}
</body></html>`;
}

const SCRIPT = `(() => {
  const f = document.getElementById('del-form');
  const phone = document.getElementById('del-phone');
  const code = document.getElementById('del-code');
  const step2 = document.getElementById('del-step2');
  const msg = document.getElementById('del-msg');
  const btn = document.getElementById('del-btn');
  let sent = false;
  const say = (t, ok) => { msg.textContent = t; msg.className = 'msg ' + (ok ? 'ok' : 'err'); };
  async function post(path, body) {
    const r = await fetch('${SITE.api}' + path, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body) });
    const j = await r.json().catch(() => ({}));
    if (!r.ok || j.success === false) throw new Error(j.error || 'Something went wrong. Please try again.');
    return j;
  }
  f.addEventListener('submit', async (e) => {
    e.preventDefault();
    const p = phone.value.replace(/\\D/g, '');
    if (!/^[6-9]\\d{9}$/.test(p)) { say('Enter a 10 digit mobile number.'); return; }
    btn.disabled = true;
    try {
      if (!sent) {
        const j = await post('/web/delete/send-code', { phone: p });
        sent = true; step2.hidden = false; phone.readOnly = true; code.focus();
        btn.textContent = 'Delete my account';
        say(j.message, true);
      } else {
        if (!/^\\d{6}$/.test(code.value)) { say('Enter the 6 digit code.'); return; }
        if (!confirm('Delete this account? This cannot be undone.')) return;
        await post('/web/delete/confirm', { phone: p, otp: code.value });
        f.replaceChildren(Object.assign(document.createElement('p'), { className: 'msg ok', textContent: 'Your account was deleted.' }));
      }
    } catch (err) { say(err.message); } finally { btn.disabled = false; }
  });
})();`;

const router = express.Router();
const send = (res, html) => {
  res.set({
    'Content-Type': 'text/html; charset=utf-8',
    'Cache-Control': 'public, max-age=600',
    'Content-Security-Policy': "default-src 'none'; style-src 'unsafe-inline'; script-src 'self'; connect-src 'self'; form-action 'none'; frame-ancestors 'none'; base-uri 'none'",
  });
  res.send(html);
};
router.get('/privacy', (req, res) => send(res, page('Privacy Policy', PRIVACY)));
router.get('/terms', (req, res) => send(res, page('Terms of Use', TERMS)));
router.get('/delete-account', (req, res) => send(res, page('Delete your account', DELETE)));
router.get('/delete-account.js', (req, res) => {
  res.set({ 'Content-Type': 'text/javascript; charset=utf-8', 'Cache-Control': 'public, max-age=600' });
  res.send(SCRIPT);
});

export default router;
