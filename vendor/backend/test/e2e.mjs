// End-to-end test of the vendor API against a real Postgres + PostgREST (the
// stack Supabase runs), with the customer API running on the same database,
// so it proves that what a vendor adds really shows up in the customer app.
//
//   npm test                       backends talk to PostgreSQL directly
//                                  (DATABASE_URL); loads database/*.sql
//   POSTGREST_BIN=C:/tools/postgrest.exe npm test
//                                  the old Supabase path
// Postgres itself comes from the embedded-postgres dev dependency.
// Supabase Storage is stood in for by the proxy below (records uploads).
import EmbeddedPostgres from 'embedded-postgres';
import { spawn } from 'child_process';
import http from 'http';
import fs from 'fs';
import path from 'path';
import crypto from 'crypto';
import { fileURLToPath, pathToFileURL } from 'url';

const HERE = path.dirname(fileURLToPath(import.meta.url));
const BACKEND = path.dirname(HERE);
const CUSTOMER_BACKEND = path.resolve(BACKEND, '../../passwala/backend');
const POSTGREST_BIN = process.env.POSTGREST_BIN;
const DIRECT = !POSTGREST_BIN || !fs.existsSync(POSTGREST_BIN);
const JWT_SECRET = 'test-secret-test-secret-test-secret-1234';
const PG_PORT = 54339, REST_PORT = 54340, PROXY_PORT = 54341, VENDOR_PORT = 54342, CUSTOMER_PORT = 54343;

const results = [];
const ok = (name, cond, extra = '') => {
  results.push([cond, name]);
  console.log(`${cond ? 'PASS' : 'FAIL'}  ${name}${cond ? '' : '  ' + String(extra).slice(0, 600)}`);
};
const show = (r) => JSON.stringify(r?.json ?? r);

function jwt(payload) {
  const h = Buffer.from(JSON.stringify({ alg: 'HS256', typ: 'JWT' })).toString('base64url');
  const p = Buffer.from(JSON.stringify(payload)).toString('base64url');
  const s = crypto.createHmac('sha256', JWT_SECRET).update(`${h}.${p}`).digest('base64url');
  return `${h}.${p}.${s}`;
}

// ------------------------------------------------------------------ database
const dataDir = path.join(HERE, '.data');
fs.rmSync(dataDir, { recursive: true, force: true });
const pg = new EmbeddedPostgres({ databaseDir: dataDir, user: 'postgres', password: 'pw', port: PG_PORT, persistent: false, initdbFlags: ['--encoding=UTF8', '--locale=C'] });
await pg.initialise();
await pg.start();
await pg.createDatabase('app');
const client = pg.getPgClient('app');
await client.connect();
if (!DIRECT) await client.query(`
  create role anon nologin; create role authenticated nologin;
  create role service_role nologin bypassrls;
  create role authenticator login password 'pw' noinherit;
  grant anon, authenticated, service_role to authenticator;
  grant usage on schema public to anon, authenticated, service_role;
  alter default privileges in schema public grant all on tables to anon, authenticated, service_role;
  alter default privileges in schema public grant all on functions to anon, authenticated, service_role;
  alter default privileges in schema public grant all on sequences to anon, authenticated, service_role;
`);
const ROOT_DB = path.resolve(BACKEND, '../../database');
await client.query(fs.readFileSync(path.join(ROOT_DB, 'main_database.sql'), 'utf8'));
await client.query(fs.readFileSync(path.join(CUSTOMER_BACKEND, 'test/sql/test_seed.sql'), 'utf8')); // test-only listings
const vendorSchema = fs.readFileSync(path.join(ROOT_DB, 'vendor_database.sql'), 'utf8');
let schemaError = null;
try {
  await client.query(vendorSchema);
  await client.query(vendorSchema); // must be safe to run twice
} catch (err) { schemaError = err.message; }
ok('vendor schema runs (twice) on top of the customer schema', !schemaError, schemaError);
const seeded = (await client.query('select (select count(*) from app_shops) s, (select count(*) from app_products) p')).rows[0];
ok('customer data untouched by the vendor schema', seeded.s == 3 && seeded.p == 6, JSON.stringify(seeded));

// ------------------------------------------- PostgREST + Supabase-like proxy
const uploads = []; const buckets = [];
let rest = { kill() {} }, proxy = { close() {} };
if (!DIRECT) {
fs.writeFileSync(path.join(dataDir, 'pgrst.conf'), `db-uri = "postgres://authenticator:pw@127.0.0.1:${PG_PORT}/app"
db-schemas = "public"
db-anon-role = "anon"
jwt-secret = "${JWT_SECRET}"
server-port = ${REST_PORT}
`);
rest = spawn(POSTGREST_BIN, [path.join(dataDir, 'pgrst.conf')], { stdio: 'ignore' });
proxy = http.createServer((req, res) => {
  if (req.url.startsWith('/storage/v1/')) {
    const chunks = [];
    req.on('data', (c) => chunks.push(c));
    req.on('end', () => {
      const body = Buffer.concat(chunks);
      res.setHeader('content-type', 'application/json');
      if (req.method === 'POST' && req.url === '/storage/v1/bucket') {
        const b = JSON.parse(body.toString() || '{}');
        if (buckets.includes(b.name)) { res.writeHead(400); return res.end(JSON.stringify({ statusCode: '409', error: 'Duplicate', message: 'The resource already exists' })); }
        buckets.push(b.name); res.writeHead(200); return res.end(JSON.stringify({ name: b.name }));
      }
      const m = /^\/storage\/v1\/object\/([^/]+)\/(.+)$/.exec(req.url);
      if (req.method === 'POST' && m) {
        uploads.push({ bucket: m[1], path: m[2], size: body.length, type: req.headers['content-type'] });
        res.writeHead(200); return res.end(JSON.stringify({ Key: `${m[1]}/${m[2]}` }));
      }
      res.writeHead(404); res.end('{}');
    });
    return;
  }
  const p = http.request({ host: '127.0.0.1', port: REST_PORT, method: req.method, headers: req.headers,
    path: req.url.replace(/^\/rest\/v1/, '') }, (r) => { res.writeHead(r.statusCode, r.headers); r.pipe(res); });
  p.on('error', () => { res.writeHead(502); res.end(); });
  req.pipe(p);
}).listen(PROXY_PORT);
for (let i = 0; i < 50; i++) {
  try { await fetch(`http://127.0.0.1:${REST_PORT}/`); break; } catch { await new Promise((r) => setTimeout(r, 200)); }
}
}

if (DIRECT) {
  process.env.DATABASE_URL = `postgres://postgres:pw@127.0.0.1:${PG_PORT}/app`;
  process.env.SUPABASE_URL = '';
  process.env.SUPABASE_SECRET_KEY = '';
} else {
  process.env.SUPABASE_URL = `http://127.0.0.1:${PROXY_PORT}`;
  process.env.SUPABASE_SECRET_KEY = jwt({ role: 'service_role' });
}
process.env.JWT_SECRET = 'vendor-token-secret-for-tests-only-0123456789';
process.env.WHATSAPP_PROVIDER = 'mock';
process.env.EMAIL_CODES_VIA = 'server';
process.env.SMTP_HOST = ''; // never send real email from tests
process.env.BREVO_API_KEY = '';
process.env.NODE_ENV = 'test';

// App tests (SERVE=1) do not wait 30 minutes: accounts open 3 seconds after they are sent.
if (process.env.SERVE) process.env.VENDOR_AUTO_APPROVE_MINUTES ||= '0.05';
// Both real apps, exactly as their server.js files build them.
const vendorApp = (await import('../src/app.js')).createApp().listen(VENDOR_PORT);
const customerApp = (await import(pathToFileURL(path.join(CUSTOMER_BACKEND, 'src/app.js')).href)).createApp().listen(CUSTOMER_PORT);

const V = `http://127.0.0.1:${VENDOR_PORT}/api/vendor`;
const C = `http://127.0.0.1:${CUSTOMER_PORT}/api/app`;
const randomIp = () => `10.${crypto.randomInt(255)}.${crypto.randomInt(255)}.${crypto.randomInt(255)}`;
async function call(base, method, url, body, token) {
  const r = await fetch(base + url, {
    method,
    headers: { 'Content-Type': 'application/json', 'X-Forwarded-For': randomIp(), ...(token ? { Authorization: `Bearer ${token}` } : {}) },
    body: body ? JSON.stringify(body) : undefined,
  });
  return { status: r.status, json: await r.json().catch(() => null), headers: r.headers };
}
const v = (m, u, b, t) => call(V, m, u, b, t);
const c = (m, u, b, t) => call(C, m, u, b, t);

// Test numbers that pass the same checks as real ones.
function validAadhaar(prefix = '23456789012') {
  const { verhoeffValid } = AADHAAR;
  for (let d = 0; d <= 9; d++) if (verhoeffValid(`${prefix}${d}`)) return `${prefix}${d}`;
  throw new Error('no aadhaar');
}
const AADHAAR = await import('../src/lib/ids.js');
const GOOD_GST = '27AAPFU0939F1ZV'; // published sample GSTIN with a correct check character

async function vendorOtp(phone, purpose, registration) {
  await client.query(`update app_vendor_otp_codes set last_sent_at = now() - interval '2 minutes' where phone = $1`, [phone]);
  return v('POST', '/auth/send-otp', { phone, purpose, registration });
}
const registration = (over = {}) => ({
  fullName: 'Karan Patel', businessName: 'Patel Kirana Store', vendorType: 'retailShop',
  email: 'karan.shop@example.com', gstNumber: GOOD_GST, licenceNumber: 'GJ/AMD/12345',
  aadhaarNumber: validAadhaar(), acceptedTerms: true,
  address: { addressLine: 'Shop 4, Sahjanand Complex, CG Road', city: 'Ahmedabad', state: 'Gujarat', pincode: '380009' },
  ...over,
});
async function signUp(phone, over) {
  const reg = registration(over);
  const r = await vendorOtp(phone, 'register', reg);
  return v('POST', '/auth/verify-otp', { phone, otp: r.json?.otp, registration: reg });
}
async function customerLogin(phone) {
  await client.query(`update app_otp_codes set last_sent_at = now() - interval '2 minutes' where phone = $1`, [phone]);
  const r = await c('POST', '/auth/send-otp', { phone });
  return (await c('POST', '/auth/verify-otp', { phone, otp: r.json.otp, fullName: 'Asha Customer' })).json.token;
}

// SERVE=1: keep both servers running for app tests (no checks run).
if (process.env.SERVE) {
  console.log(`READY vendor=${V} customer=${C}`);
  await new Promise(() => {});
}

try {
  // ------------------------------------------------------------- health
  let r = await v('GET', '/health');
  ok('health', r.status === 200 && r.json.status === 'ok' && r.json.whatsapp === 'mock', show(r));
  ok('security headers', r.headers.get('cache-control') === 'no-store' && r.headers.get('x-content-type-options') === 'nosniff');
  if (!DIRECT) {
    const anon = await fetch(`http://127.0.0.1:${PROXY_PORT}/rest/v1/app_vendors?select=*`);
    ok('vendor table closed to the public (anon) key', anon.status === 401 || anon.status === 403, anon.status);
  }

  // ------------------------------------------------------------- sign up
  const PHONE = '9876501234';
  r = await v('POST', '/auth/send-otp', { phone: PHONE });
  ok('login OTP for an unknown number is refused (create account first)', r.status === 404, show(r));
  r = await v('POST', '/auth/send-otp', { phone: '12345', purpose: 'register' });
  ok('bad phone refused', r.status === 400);
  r = await v('POST', '/auth/send-otp', { phone: PHONE, purpose: 'register', registration: registration({ aadhaarNumber: '234567890123' === validAadhaar() ? '234567890124' : '234567890123' }) });
  ok('wrong Aadhaar check digit refused before any OTP', r.status === 400 && /Aadhaar/.test(r.json.error), show(r));
  r = await v('POST', '/auth/send-otp', { phone: PHONE, purpose: 'register', registration: registration({ aadhaarNumber: '123456789012' }) });
  ok('Aadhaar starting with 1 refused', r.status === 400, show(r));
  r = await v('POST', '/auth/send-otp', { phone: PHONE, purpose: 'register', registration: registration({ gstNumber: '27AAPFU0939F1ZA' }) });
  ok('GST with a wrong check character refused', r.status === 400 && /GST/.test(r.json.error), show(r));
  r = await v('POST', '/auth/send-otp', { phone: PHONE, purpose: 'register', registration: registration({ gstNumber: '99AAPFU0939F1ZV' }) });
  ok('GST with a wrong state code refused', r.status === 400, show(r));
  r = await v('POST', '/auth/send-otp', { phone: PHONE, purpose: 'register', registration: registration({ licenceNumber: 'ABCDEF' }) });
  ok('licence without a digit refused', r.status === 400, show(r));
  r = await v('POST', '/auth/send-otp', { phone: PHONE, purpose: 'register', registration: registration({ fullName: 'K4r4n' }) });
  ok('name with digits refused', r.status === 400, show(r));
  r = await v('POST', '/auth/send-otp', { phone: PHONE, purpose: 'register', registration: registration({ address: { addressLine: 'Shop 4, CG Road', city: 'Ahmedabad', pincode: '012345' } }) });
  ok('PIN code starting with 0 refused', r.status === 400 && /PIN/.test(r.json.error), show(r));
  r = await v('POST', '/auth/send-otp', { phone: PHONE, purpose: 'register', registration: registration({ address: undefined }) });
  ok('sign-up without an address refused', r.status === 400 && /address/i.test(r.json.error), show(r));
  const none = (await client.query(`select count(*) n from app_vendor_otp_codes where phone = $1 and code_hash is not null`, [PHONE])).rows[0].n;
  ok('no OTP was spent on the bad forms', Number(none) === 0);

  const reg = registration();
  r = await v('POST', '/auth/send-otp', { phone: PHONE, purpose: 'register', registration: reg });
  ok('sign-up OTP sent (mock returns it in tests)', r.status === 200 && /^\d{6}$/.test(r.json.otp), show(r));
  const otp = r.json.otp;
  const stored = (await client.query(`select code_hash from app_vendor_otp_codes where phone = $1`, [PHONE])).rows[0];
  ok('OTP stored only as a hash', stored.code_hash && stored.code_hash !== otp && stored.code_hash.length === 64);
  r = await v('POST', '/auth/send-otp', { phone: PHONE, purpose: 'register', registration: reg });
  ok('second OTP within a minute blocked', r.status === 429);
  r = await v('POST', '/auth/verify-otp', { phone: PHONE, otp, registration: { ...reg, gstNumber: 'BAD' } });
  ok('bad form at verify refused', r.status === 400, show(r));
  r = await v('POST', '/auth/verify-otp', { phone: PHONE, otp: otp === '111111' ? '222222' : '111111', registration: reg });
  ok('wrong OTP refused', r.status === 400 && /Incorrect/.test(r.json.error), show(r));
  r = await v('POST', '/auth/verify-otp', { phone: PHONE, otp, registration: reg });
  ok('right OTP creates the business account', r.status === 200 && r.json.isNewVendor === true && r.json.token, show(r));
  let token = r.json.token;
  const me = r.json.vendor;
  ok('account details saved', me.businessName === 'Patel Kirana Store' && me.vendorType === 'shop' && me.gstNumber === GOOD_GST
    && me.licenceNumber === 'GJ/AMD/12345' && me.aadhaarLast4 === reg.aadhaarNumber.slice(-4) && me.phoneNumber === `+91${PHONE}`, show(r));
  const rowText = JSON.stringify((await client.query('select * from app_vendors where phone = $1', [PHONE])).rows[0]);
  ok('full Aadhaar number is never stored', !rowText.includes(reg.aadhaarNumber));
  ok('business address saved', me.address?.city === 'Ahmedabad' && me.address?.pincode === '380009'
    && me.address?.addressLine === 'Shop 4, Sahjanand Complex, CG Road', show(r));
  r = await v('POST', '/auth/verify-otp', { phone: PHONE, otp, registration: reg });
  ok('same number cannot sign up twice', r.status === 409, show(r));
  r = await v('POST', '/auth/send-otp', { phone: PHONE, purpose: 'register' });
  ok('sign-up OTP for a registered number refused (log in instead)', r.status === 409);

  // ------------------------------------------------------------- login
  r = await vendorOtp(PHONE);
  r = await v('POST', '/auth/verify-otp', { phone: PHONE, otp: r.json.otp });
  ok('login with WhatsApp OTP', r.status === 200 && r.json.isNewVendor === false && r.json.vendor.id === me.id, show(r));
  token = r.json.token;
  r = await v('GET', '/me'); ok('/me needs login', r.status === 401);
  r = await v('GET', '/me', null, token + 'x'); ok('tampered token refused', r.status === 401);
  r = await v('GET', '/me', null, token); ok('/me returns the vendor', r.status === 200 && r.json.vendor.id === me.id);

  const customerToken = await customerLogin('9123456780');
  r = await v('GET', '/me', null, customerToken); ok('customer app token does not work on the vendor API', r.status === 401);
  r = await c('GET', '/me', null, token); ok('vendor token does not work on the customer API', r.status === 401);

  // ------------------------------------------------------------- email OTP + password
  r = await v('PATCH', '/me', { businessName: 'Patel Kirana & General' }, token);
  ok('update business name', r.status === 200 && r.json.vendor.businessName === 'Patel Kirana & General', show(r));
  r = await v('PATCH', '/me', { address: { addressLine: '12 Law Garden Road', city: 'Ahmedabad', pincode: '380006' } }, token);
  ok('update business address', r.status === 200 && r.json.vendor.address?.pincode === '380006'
    && r.json.vendor.address?.addressLine === '12 Law Garden Road' && r.json.vendor.address?.state == null, show(r));
  r = await v('PATCH', '/me', { address: { addressLine: '12 Law Garden Road', city: 'Ahmedabad', pincode: '38000' } }, token);
  ok('5-digit PIN code refused on profile edit', r.status === 400, show(r));
  r = await v('PATCH', '/me', { email: 'Owner@Example.com', businessName: 'X Store' }, token);
  ok('email is not changed by a plain save (needs a code)', r.status === 400 && /Verify the new email/.test(r.json.error), show(r));
  r = await v('PATCH', '/me', { phone: '9811100055' }, token);
  ok('mobile is not changed by a plain save (needs OTP)', r.status === 400 && /WhatsApp OTP/.test(r.json.error), show(r));
  r = await v('GET', '/me', null, token);
  ok('nothing changed by the refused saves', r.json.vendor.email === 'karan.shop@example.com' && r.json.vendor.businessName === 'Patel Kirana & General', show(r));
  r = await v('PATCH', '/me', { gstNumber: '24ABCDE1234F1Z0' }, token);
  ok('bad GST refused on profile update', r.status === 400, show(r));
  r = await v('POST', '/me/password', { password: 'short' }, token); ok('weak password refused', r.status === 400);
  r = await v('POST', '/me/password', { password: 'Shop2026pass' }, token);
  ok('password set', r.status === 200 && r.json.vendor.hasPassword === true, show(r));
  r = await v('POST', '/auth/login-email', { email: 'karan.shop@example.com', password: 'Shop2026pass' });
  ok('email login closed until the email is verified', r.status === 400 && /not verified/.test(r.json.error), show(r));
  r = await v('POST', '/me/email/send-code', { email: 'Owner@Example.com' }, token);
  ok('code sent to the NEW email (mock returns it in tests)', r.status === 200 && r.json.email === 'owner@example.com' && /^\d{6}$/.test(r.json.code), show(r));
  const emailCode = r.json.code;
  r = await v('GET', '/me', null, token); ok('old email kept until the new one is verified', r.json.vendor.email === 'karan.shop@example.com');
  r = await v('POST', '/auth/login-email', { email: 'owner@example.com', password: 'Shop2026pass' });
  ok('new email cannot log in before verifying', r.status === 404, show(r));
  r = await v('POST', '/me/email/verify', { email: 'owner@example.com', code: emailCode === '000000' ? '000001' : '000000' }, token);
  ok('wrong email code refused', r.status === 400, show(r));
  r = await v('POST', '/me/email/verify', { email: 'owner@example.com', code: emailCode }, token);
  ok('right code: email changed and verified', r.status === 200 && r.json.vendor.email === 'owner@example.com' && r.json.vendor.emailVerified === true, show(r));
  r = await v('POST', '/auth/login-email', { email: 'owner@example.com', password: 'wrong-pass-1' });
  ok('wrong password refused', r.status === 401, show(r));
  r = await v('POST', '/auth/login-email', { email: 'OWNER@example.com', password: 'Shop2026pass' });
  ok('email + password login', r.status === 200 && r.json.vendor.id === me.id, show(r));
  const emailToken = r.json.token;
  r = await v('POST', '/auth/logout', null, emailToken); ok('logout', r.status === 200);
  r = await v('GET', '/me', null, emailToken); ok('logged-out token stops working', r.status === 401);

  // ------------------------------------------------------------- change mobile number
  r = await v('POST', '/me/phone/send-otp', { phone: PHONE }, token); ok('same number refused', r.status === 400, show(r));
  r = await v('POST', '/me/phone/send-otp', { phone: '98111 00055' }, token);
  const phoneOtp = r.json?.otp;
  ok('WhatsApp OTP sent to the new number', r.status === 200 && /^\d{6}$/.test(phoneOtp), show(r));
  r = await v('GET', '/me', null, token); ok('number unchanged until verified', r.json.vendor.phone === PHONE, show(r));
  r = await v('POST', '/me/phone/verify', { phone: '9811100055', otp: phoneOtp === '111111' ? '222222' : '111111' }, token);
  ok('wrong OTP: number not changed', r.status === 400, show(r));
  r = await v('POST', '/me/phone/verify', { phone: '9811100055', otp: phoneOtp }, token);
  ok('right OTP changes the number', r.status === 200 && r.json.vendor.phone === '9811100055', show(r));
  await client.query(`update app_vendors set phone = $1 where phone = '9811100055'`, [PHONE]);

  // ------------------------------------------------------------- 100% profile, then approval
  r = await v('GET', '/me', null, token);
  ok('new account starts "incomplete": state of the address and business photo missing', r.json.vendor.approval.state === 'incomplete'
    && r.json.vendor.profile.missing.join() === 'address,photo' && r.json.vendor.profile.percent === 67, show(r));
  r = await v('PATCH', '/me', { address: { addressLine: '12 Law Garden Road', city: 'Ahmedabad', state: 'Gujarat', pincode: '380006' } }, token);
  ok('state added: address step done', r.status === 200 && r.json.vendor.profile.missing.join() === 'photo' && r.json.vendor.profile.percent === 83, show(r));
  r = await v('GET', '/categories?kind=shop', null, token);
  ok('shops and products stay closed until approved', r.status === 403 && r.json.approval === 'incomplete', show(r));
  r = await v('GET', '/dashboard', null, token); ok('dashboard data closed too', r.status === 403);
  r = await v('POST', '/me/submit', null, token); ok('cannot submit a profile that is not 100%', r.status === 400, show(r));
  r = await v('PATCH', '/me', { photoUrl: 'https://evil.example.com/a.png' }, token);
  ok('business photo must be one this vendor uploaded', r.status === 400, show(r));
  const logoPng = Buffer.concat([Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]), crypto.randomBytes(120)]);
  r = await v('POST', '/uploads', { image: logoPng.toString('base64') }, token);
  ok('photo upload works before approval', r.status === 201, show(r));
  r = await v('PATCH', '/me', { photoUrl: r.json.url }, token);
  ok('business photo saved: profile 100%', r.status === 200 && r.json.vendor.profile.percent === 100 && (DIRECT ? r.json.vendor.photoUrl.includes('/media/') : r.json.vendor.photoUrl.endsWith('.png')), show(r));
  r = await v('POST', '/me/submit', null, token);
  const waitMs = new Date(r.json?.vendor?.approval?.autoApproveAt) - new Date(r.json?.vendor?.approval?.submittedAt);
  ok('submitted: waiting for approval, opens by itself 30 minutes later', r.status === 200 && r.json.vendor.approval.state === 'pending'
    && waitMs === 30 * 60 * 1000, show(r));
  r = await v('GET', '/categories?kind=shop', null, token);
  ok('still closed while waiting', r.status === 403 && r.json.approval === 'pending', show(r));
  r = await v('POST', '/me/submit', null, token); ok('submitting again changes nothing', r.json.vendor.approval.state === 'pending');
  await client.query(`update app_vendors set submitted_at = now() - interval '31 minutes' where id = $1`, [me.id]);
  r = await v('GET', '/me', null, token);
  ok('nobody approved in 30 minutes: approved by itself', r.json.vendor.approval.state === 'approved' && r.json.vendor.approval.approvedBy === 'auto', show(r));
  const saved = (await client.query('select approved_at, approved_by from app_vendors where id = $1', [me.id])).rows[0];
  ok('automatic approval saved for the admin panel', saved.approved_at && saved.approved_by === 'auto', JSON.stringify(saved));
  r = await v('GET', '/categories?kind=shop', null, token); ok('approved: shops and products open', r.status === 200, show(r));

  // ------------------------------------------------------------- shop + products  r = await v('GET', '/categories?kind=shop', null, token);
  ok('shop categories', r.status === 200 && r.json.categories.length === 9, show(r));
  const grocery = r.json.categories.find((x) => x.name === 'Grocery').id;
  const eventCat = (await v('GET', '/categories?kind=event', null, token)).json.categories[0].id;
  const serviceCat = (await v('GET', '/categories?kind=service', null, token)).json.categories[0].id;

  r = await v('POST', '/shops', { name: 'Patel Kirana', address: 'Shop 4, Satellite Road', city: 'Ahmedabad' }, token);
  ok('shop needs a category', r.status === 400, show(r));
  r = await v('POST', '/shops', { name: 'Patel Kirana', categoryId: eventCat, address: 'Shop 4, Satellite Road', city: 'Ahmedabad' }, token);
  ok('shop cannot use an event category', r.status === 400, show(r));
  r = await v('POST', '/shops', { name: 'Patel Kirana', categoryId: grocery, address: 'Shop 4, Satellite Road', city: 'Ahmedabad', latitude: 23.03 }, token);
  ok('map pin needs both numbers', r.status === 400, show(r));
  r = await v('POST', '/shops', {
    name: 'Patel Kirana', description: 'Daily groceries', categoryId: grocery, address: 'Shop 4, Satellite Road',
    city: 'Ahmedabad', latitude: 23.03, longitude: 72.52, opensAt: '08:00', closesAt: '22:30', deliveryFee: 20,
  }, token);
  ok('shop created', r.status === 201 && r.json.shop.vendor_id === me.id && r.json.shop.phone === PHONE && r.json.shop.category.name === 'Grocery', show(r));
  const shop = r.json.shop;

  r = await v('POST', `/shops/${shop.id}/products`, { name: 'Toor Dal', unit: '1 kg', price: 160, mrp: 150 }, token);
  ok('MRP below price refused', r.status === 400, show(r));
  r = await v('POST', `/shops/${shop.id}/products`, { name: 'Toor Dal', unit: '1 kg', price: 160, mrp: 175 }, token);
  ok('product added', r.status === 201 && r.json.product.shop_id === shop.id && r.json.product.in_stock === true, show(r));
  const dal = r.json.product;
  r = await v('POST', `/shops/${shop.id}/products`, { name: 'Sugar', unit: '1 kg', price: 48 }, token);
  const sugar = r.json.product;
  r = await v('PATCH', `/products/${dal.id}`, { price: 180 }, token);
  ok('price above MRP refused on edit', r.status === 400, show(r));
  r = await v('PATCH', `/products/${dal.id}`, { price: 155 }, token);
  ok('product edited', r.status === 200 && Number(r.json.product.price) === 155, show(r));

  // what the customer app sees
  r = await c('GET', `/shops/${shop.id}`);
  ok('CUSTOMER APP sees the new shop and its products', r.status === 200 && r.json.shop.name === 'Patel Kirana'
    && r.json.products.length === 2 && r.json.products.some((p) => p.name === 'Toor Dal' && Number(p.price) === 155), show(r));
  r = await c('GET', '/shops?lat=23.03&lng=72.52&radiusKm=5');
  ok('CUSTOMER APP finds it in nearby shops', r.status === 200 && r.json.shops.some((s) => s.id === shop.id), show(r));
  r = await c('GET', '/search?q=Toor');
  ok('CUSTOMER APP search finds the product', r.json.products.some((p) => p.id === dal.id), show(r));

  // another vendor cannot touch it
  const other = await signUp('9811122233', { email: 'other@example.com', businessName: 'Other Shop', aadhaarNumber: validAadhaar('34567890123') });
  ok('second vendor signs up', other.status === 200, show(other));
  const otherToken = other.json.token;
  await client.query(`update app_vendors set submitted_at = now(), approved_at = now(), approved_by = 'test' where id = $1`, [other.json.vendor.id]);
  r = await v('PATCH', `/shops/${shop.id}`, { name: 'Hacked' }, otherToken); ok('other vendor cannot edit my shop', r.status === 404);
  r = await v('PATCH', `/products/${dal.id}`, { price: 1 }, otherToken); ok('other vendor cannot edit my product', r.status === 404);
  r = await v('DELETE', `/products/${dal.id}`, null, otherToken); ok('other vendor cannot delete my product', r.status === 404);
  r = await v('POST', `/shops/${shop.id}/products`, { name: 'Fake', price: 1 }, otherToken); ok('other vendor cannot add to my shop', r.status === 404);
  r = await v('GET', '/shops', null, otherToken); ok('other vendor sees only their own shops', r.json.shops.length === 0);

  // ------------------------------------------------------------- service + event
  r = await v('POST', '/services', { name: 'AC Service', categoryId: serviceCat, basePrice: 499, durationMin: 60, city: 'Ahmedabad' }, token);
  ok('service created', r.status === 201 && r.json.service.provider_name === 'Patel Kirana & General', show(r));
  const service = r.json.service;
  r = await c('GET', `/services/${service.id}`);
  ok('CUSTOMER APP sees the new service', r.status === 200 && r.json.service.name === 'AC Service', show(r));

  r = await v('POST', '/events', { title: 'Old Show', categoryId: eventCat, venue: 'Town Hall', city: 'Ahmedabad', startsAt: new Date(Date.now() - 3600e3).toISOString() }, token);
  ok('event in the past refused', r.status === 400, show(r));
  const startsAt = new Date(Date.now() + 5 * 864e5).toISOString();
  r = await v('POST', '/events', { title: 'Garba Night', categoryId: eventCat, venue: 'GMDC Ground', city: 'Ahmedabad', startsAt,
    endsAt: new Date(Date.now() - 864e5).toISOString() }, token);
  ok('event ending before it starts refused', r.status === 400, show(r));
  r = await v('POST', '/events', { title: 'Garba Night', categoryId: eventCat, venue: 'GMDC Ground', city: 'Ahmedabad', startsAt,
    price: 250, totalSeats: 10, tags: ['Garba', 'music', 'garba'] }, token);
  ok('event created', r.status === 201 && r.json.event.available_seats === 10 && r.json.event.tags.length === 2, show(r));
  const event = r.json.event;
  r = await c('GET', `/events/${event.id}`);
  ok('CUSTOMER APP sees the new event', r.status === 200 && r.json.event.title === 'Garba Night', show(r));

  // ------------------------------------------------------------- orders from the customer app
  r = await c('POST', '/me/addresses', { fullAddress: '12 Shanti Nagar, Satellite', city: 'Ahmedabad', postalCode: '380015' }, customerToken);
  const addressId = r.json.address.id;
  r = await c('POST', '/bookings', { kind: 'shop_order', shopId: shop.id, addressId, items: [{ productId: dal.id, quantity: 2 }, { productId: sugar.id, quantity: 1 }] }, customerToken);
  ok('customer orders from the vendor shop', r.status === 201, show(r));
  const order = r.json.booking;
  r = await c('POST', '/bookings', { kind: 'event', eventId: event.id, quantity: 3 }, customerToken);
  ok('customer books event tickets', r.status === 201, show(r));
  const ticket = r.json.booking;
  r = await c('POST', '/bookings', { kind: 'service', serviceId: service.id, addressId, scheduledAt: new Date(Date.now() + 864e5).toISOString() }, customerToken);
  const appointment = r.json.booking;

  r = await v('GET', '/orders', null, token);
  ok('vendor sees all 3 bookings', r.status === 200 && r.json.orders.length === 3, show(r));
  const seen = r.json.orders.find((o) => o.id === order.id);
  ok('order shows items, customer and address', seen.items.length === 2 && seen.customer.full_name === 'Asha Customer'
    && seen.customer.phone === '9123456780' && seen.address.postal_code === '380015' && Number(seen.total) === 378, show(seen));
  r = await v('GET', '/orders?kind=event', null, token); ok('filter by kind', r.json.orders.length === 1);
  r = await v('GET', '/orders', null, otherToken); ok('other vendor sees none of them', r.json.orders.length === 0);
  r = await v('PATCH', `/orders/${order.id}/status`, { status: 'completed' }, otherToken); ok('other vendor cannot change my order', r.status === 404);

  r = await v('PATCH', `/orders/${order.id}/status`, { status: 'in_progress' }, token);
  ok('order moved to in progress', r.status === 200 && r.json.order.status === 'in_progress', show(r));
  r = await v('PATCH', `/orders/${order.id}/status`, { status: 'confirmed' }, token);
  ok('cannot move an order backwards', r.status === 409, show(r));
  r = await v('PATCH', `/orders/${order.id}/status`, { status: 'completed' }, token);
  ok('order completed, cash marked paid', r.status === 200 && r.json.order.status === 'completed' && r.json.order.payment_status === 'paid', show(r));
  r = await v('PATCH', `/orders/${order.id}/status`, { status: 'cancelled' }, token);
  ok('completed order cannot be cancelled', r.status === 409, show(r));

  r = await v('PATCH', `/events/${event.id}`, { totalSeats: 2 }, token);
  ok('cannot cut seats below tickets sold', r.status === 409, show(r));
  r = await v('PATCH', `/events/${event.id}`, { totalSeats: 20 }, token);
  ok('more seats added, sold ones kept', r.status === 200 && r.json.event.total_seats === 20 && r.json.event.available_seats === 17, show(r));
  // ---- event entry: scan the ticket QR at the gate
  r = await v('POST', '/tickets/check-in', { code: 'hello' }, token);
  ok('scan: not a Passwala ticket', r.status === 400, show(r));
  r = await v('POST', '/tickets/check-in', { code: `PASSWALA-TICKET:${ticket.reference}` }, otherToken);
  ok('scan: other vendor cannot use my ticket', r.status === 404 && r.json.code === 'NOT_FOUND', show(r));
  r = await v('POST', '/tickets/lookup', { code: ticket.reference.toLowerCase() }, token);
  ok('scan: look up by Booking ID', r.status === 200 && r.json.ticket.quantity === 3 && r.json.ticket.checkedInAt === null
    && r.json.ticket.customerName === 'Asha Customer' && r.json.ticket.eventTitle === 'Garba Night', show(r));
  r = await v('POST', '/tickets/check-in', { code: `PASSWALA-TICKET:${ticket.reference}` }, token);
  ok('scan: first scan lets them in', r.status === 200 && r.json.ticket.checkedInAt && r.json.ticket.reference === ticket.reference, show(r));
  r = await v('POST', '/tickets/check-in', { code: `PASSWALA-TICKET:${ticket.reference}` }, token);
  ok('scan: second scan says already used', r.status === 409 && r.json.code === 'ALREADY_USED' && r.json.ticket.checkedInAt, show(r));
  r = await v('POST', '/tickets/check-in', { code: order.reference }, token);
  ok('scan: a shop order is not a ticket', r.status === 404, show(r));
  const entryNote = (await client.query(`select count(*)::int n from app_notifications where title = 'Entry confirmed'`)).rows[0].n;
  ok('scan: customer is told entry is confirmed', entryNote === 1, entryNote);
  r = await v('PATCH', `/orders/${ticket.id}/status`, { status: 'cancelled', reason: 'Venue changed' }, token);
  ok('vendor cancels the tickets', r.status === 200 && r.json.order.status === 'cancelled', show(r));
  const seats = (await client.query('select available_seats from app_events where id = $1', [event.id])).rows[0].available_seats;
  await client.query('update app_bookings set checked_in_at = null where id = $1', [ticket.id]);
  r = await v('POST', '/tickets/check-in', { code: ticket.reference }, token);
  ok('scan: cancelled ticket is refused', r.status === 400 && r.json.code === 'CANCELLED', show(r));
  ok('cancelled seats go back on sale', seats === 20, seats);
  r = await v('PATCH', `/orders/${appointment.id}/status`, { status: 'confirmed' }, token);
  ok('appointment accepted', r.status === 409 || r.status === 200, show(r)); // customer bookings start as confirmed

  r = await c('GET', '/notifications', null, customerToken);
  const titles = (r.json.notifications || []).map((n) => n.title);
  ok('customer is told about each change', titles.includes('Order on the way') && titles.includes('Order delivered')
    && titles.includes('Booking cancelled by seller'), JSON.stringify(titles));
  r = await c('GET', `/bookings/${order.id}`, null, customerToken);
  ok('customer app shows the new order status', r.json.booking.status === 'completed', show(r));

  r = await v('GET', '/dashboard', null, token);
  ok('dashboard numbers', r.status === 200 && r.json.dashboard.ordersToday === 2 && r.json.dashboard.earnedToday === 378 + 499
    && r.json.dashboard.products === 2 && r.json.dashboard.shops === 1 && r.json.dashboard.events === 1 && r.json.dashboard.activeOrders === 1, show(r));

  // ------------------------------------------------------------- close / delete
  r = await v('PATCH', `/products/${sugar.id}`, { inStock: false }, token);
  ok('product marked out of stock', r.json.product.in_stock === false);
  r = await v('DELETE', `/products/${sugar.id}`, null, token); ok('product deleted', r.status === 200);
  r = await c('GET', `/bookings/${order.id}`, null, customerToken);
  ok('old order keeps the deleted product name', r.json.booking.items.some((i) => i.product_name === 'Sugar'), show(r));
  r = await v('DELETE', `/shops/${shop.id}`, null, token); ok('shop closed', r.status === 200);
  r = await c('GET', `/shops/${shop.id}`); ok('CUSTOMER APP no longer shows the closed shop', r.status === 404);
  r = await v('GET', '/orders', null, token); ok('vendor still sees orders of the closed shop', r.json.orders.length === 3);

  // ------------------------------------------------------------- photos
  const png = Buffer.concat([Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]), crypto.randomBytes(200)]);
  r = await v('POST', '/uploads', { image: png.toString('base64') });
  ok('upload needs login', r.status === 401);
  r = await v('POST', '/uploads', { image: Buffer.from('hello, not a photo').toString('base64') }, token);
  ok('non-image refused', r.status === 400, show(r));
  r = await v('POST', '/uploads', { image: `data:image/png;base64,${png.toString('base64')}` }, token);
  if (DIRECT) {
    const got = r.status === 201 ? await fetch(r.json.url) : null;
    const bytes = got ? Buffer.from(await got.arrayBuffer()) : Buffer.alloc(0);
    ok('photo stored in PostgreSQL and served back unchanged', r.status === 201 && got.status === 200
      && got.headers.get('content-type') === 'image/png' && bytes.equals(png), show(r));
  } else {
    ok('photo uploaded to the vendor folder', r.status === 201 && r.json.url.includes(`/vendor-media/${me.id}/`) && r.json.url.endsWith('.png')
      && uploads.at(-1).size === png.length && buckets.includes('vendor-media'), show(r));
  }
  r = await v('POST', '/uploads', { image: Buffer.concat([png, Buffer.alloc(2.1 * 1024 * 1024)]).toString('base64') }, token);
  ok('photo over 2 MB refused', r.status === 413, show(r));
  r = await v('POST', `/shops/${shop.id}/products`, { name: 'Photo test', price: 10, imageUrl: 'javascript:alert(1)' }, token);
  ok('unsafe photo link refused', r.status === 400, show(r));
  r = await v('PATCH', '/me', { fullName: 'x'.repeat(30) }, token);
  ok('normal requests still capped at 100 kb-style limits', r.status === 200);

  // ------------------------------------------------------------- suspended account
  await client.query(`update app_vendors set status = 'suspended' where id = $1`, [other.json.vendor.id]);
  r = await v('GET', '/me', null, otherToken); ok('suspended vendor is locked out', r.status === 403, show(r));
  r = await v('POST', '/auth/send-otp', { phone: '9811122233' }); ok('suspended vendor gets no OTP', r.status === 403, show(r));

  // ------------------------------------------------------------- delete account (Play Store rule)
  {
    const reg = { email: 'delete.me@example.com', businessName: 'Delete Me Store', aadhaarNumber: validAadhaar('34567890123') };
    let d = await signUp('9833344455', reg);
    const dToken = d.json.token;
    const dId = d.json.vendor?.id;
    ok('delete: a business signs up', d.status === 200 && dToken, show(d));
    const shop = (await client.query('select id from app_shops where vendor_id is null and is_active limit 1')).rows[0];
    await client.query('update app_shops set vendor_id = $1 where id = $2', [dId, shop.id]);
    r = await v('DELETE', '/me', {}, dToken);
    ok('delete: needs the code', r.status === 400, show(r));
    await client.query(`update app_vendor_otp_codes set last_sent_at = now() - interval '2 minutes' where phone = '9833344455'`);
    r = await v('POST', '/me/delete/send-code', null, dToken);
    ok('delete: code sent on WhatsApp to the own number', r.status === 200 && r.json.via === 'whatsapp' && r.json.to === '+91 98******55' && r.json.otp, show(r));
    const delCode = r.json.otp;
    r = await v('DELETE', '/me', { otp: delCode === '111111' ? '222222' : '111111' }, dToken);
    ok('delete: wrong code refused', r.status === 400, show(r));
    r = await v('POST', '/auth/verify-otp', { phone: '9833344455', otp: delCode });
    ok('delete: the delete code cannot be used to log in', r.status !== 200, show(r));
    await client.query(`update app_vendor_otp_codes set last_sent_at = now() - interval '2 minutes' where phone = '9833344455'`);
    r = await v('POST', '/me/delete/send-code', null, dToken);
    r = await v('DELETE', '/me', { otp: r.json.otp }, dToken);
    ok('delete: right code deletes the account', r.status === 200, show(r));
    r = await v('GET', '/me', null, dToken);
    ok('delete: logged out everywhere', r.status === 401, show(r));
    const left = (await client.query('select (select count(*) from app_vendors where id = $1) v, (select is_active from app_shops where id = $2) s', [dId, shop.id])).rows[0];
    ok('delete: account removed and its shop hidden from customers', Number(left.v) === 0 && left.s === false, JSON.stringify(left));
    d = await signUp('9833344455', reg);
    ok('delete: the number can make a new account later', d.status === 200 && d.json.vendor?.id !== dId, show(d));
  }

  // ------------------------------------------------------------- website pages and delete without the app
  {
    const SITE = V.replace('/api/vendor', '');
    for (const p of ['/privacy', '/terms', '/delete-account']) {
      const pg = await fetch(SITE + p);
      const html = await pg.text();
      ok(`web page ${p} is served`, pg.status === 200 && html.includes('Passwala') && (p !== '/delete-account' || html.includes('Passwala Business</b> account')), pg.status);
    }
    const reg = { email: 'web.delete@example.com', businessName: 'Web Delete Store', aadhaarNumber: validAadhaar('67890123456') };
    const d = await signUp('9844455566', reg);
    r = await v('POST', '/web/delete/send-code', { phone: '9000000009' });
    ok('web delete: unknown number gets the same answer and no code', r.status === 200 && !r.json.otp, show(r));
    await client.query(`update app_vendor_otp_codes set last_sent_at = now() - interval '2 minutes' where phone = '9844455566'`);
    r = await v('POST', '/web/delete/send-code', { phone: '9844455566' });
    ok('web delete: code sent on WhatsApp', r.status === 200 && r.json.otp, show(r));
    const webCode = r.json.otp;
    r = await v('POST', '/web/delete/confirm', { phone: '9844455566', otp: webCode === '111111' ? '222222' : '111111' });
    ok('web delete: wrong code refused', r.status === 400, show(r));
    r = await v('POST', '/web/delete/confirm', { phone: '9844455566', otp: webCode });
    ok('web delete: right code deletes the business', r.status === 200, show(r));
    r = await v('GET', '/me', null, d.json.token);
    ok('web delete: the business is logged out', r.status === 401, show(r));
  }

  // ------------------------------------------------------------- database without the address columns
  // A live database where vendor_schema.sql was not re-run yet.
  await client.query('alter table app_vendors drop column address_line, drop column city, drop column state, drop column pincode, drop column photo_url, drop column submitted_at, drop column approved_at, drop column approved_by');
  await client.query("notify pgrst, 'reload schema'");
  await new Promise((done) => setTimeout(done, 1500));
  r = await signUp('9822233344', { email: 'old.db@example.com', businessName: 'Old DB Store', aadhaarNumber: validAadhaar('45678901234') });
  ok('sign-up still works before the address columns exist', r.status === 200 && r.json.vendor?.address == null, show(r));
  r = await v('PATCH', '/me', { address: { addressLine: '12 Law Garden Road', city: 'Ahmedabad', pincode: '380006' } }, r.json.token);
  ok('address edit says it is not available yet (no crash)', r.status === 503, show(r));
  r = await signUp('9822233355', { email: 'old.db2@example.com', businessName: 'Old DB Two', aadhaarNumber: validAadhaar('56789012345') });
  r = await v('GET', '/categories?kind=shop', null, r.json.token);
  ok('before the approval columns exist, accounts are not blocked', r.status === 200, show(r));
  await client.query(vendorSchema); // put the columns back
} catch (err) {
  ok('test run finished without crashing', false, err.stack);
} finally {
  vendorApp.close(); customerApp.close(); proxy.close(); rest.kill();
  await client.end();
  await pg.stop();
  const failed = results.filter(([pass]) => !pass);
  console.log(`\n${results.length - failed.length}/${results.length} passed`);
  process.exit(failed.length ? 1 : 0);
}
