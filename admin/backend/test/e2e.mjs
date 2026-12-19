// End-to-end test of the admin API against a real Postgres + PostgREST (the
// stack Supabase runs), with the customer and vendor APIs on the same
// database, so it proves that admin actions really reach both apps.
//
//   npm test                       backends talk to PostgreSQL directly
//                                  (DATABASE_URL); loads database/*.sql
//   POSTGREST_BIN=C:/tools/postgrest.exe npm test
//                                  the old Supabase path
//   SERVE=1 ... keeps all three servers running (for the web page checks).
import EmbeddedPostgres from 'embedded-postgres';
import { spawn } from 'child_process';
import http from 'http';
import fs from 'fs';
import path from 'path';
import crypto from 'crypto';
import { fileURLToPath, pathToFileURL } from 'url';

const HERE = path.dirname(fileURLToPath(import.meta.url));
const BACKEND = path.dirname(HERE);
const ROOT = path.resolve(BACKEND, '../..');
const CUSTOMER_BACKEND = path.join(ROOT, 'passwala/backend');
const VENDOR_BACKEND = path.join(ROOT, 'vendor/backend');
const POSTGREST_BIN = process.env.POSTGREST_BIN;
const DIRECT = !POSTGREST_BIN || !fs.existsSync(POSTGREST_BIN);
const JWT_SECRET = 'test-secret-test-secret-test-secret-1234';
const PG_PORT = 54350, REST_PORT = 54351, PROXY_PORT = 54352, ADMIN_PORT = 54353, CUSTOMER_PORT = 54354, VENDOR_PORT = 54355;
const OWNER = { email: 'owner@passwala.test', password: 'Owner-pass-2026' };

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
const ROOT_DB = path.join(ROOT, 'database');
const dbFile = (n) => fs.readFileSync(path.join(ROOT_DB, `${n}_database.sql`), 'utf8');
await client.query(dbFile('main'));
await client.query(fs.readFileSync(path.join(CUSTOMER_BACKEND, 'test/sql/test_seed.sql'), 'utf8'));
await client.query(dbFile('vendor'));
const adminSchema = dbFile('admin');
let schemaError = null;
try {
  await client.query(adminSchema);
  await client.query(adminSchema); // must be safe to run twice
} catch (err) { schemaError = err.message; }
ok('admin schema runs (twice) on top of the customer and vendor schemas', !schemaError, schemaError);

// ------------------------------------------- PostgREST + Supabase-like proxy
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
  if (req.url.startsWith('/storage/v1/')) { res.writeHead(200, { 'content-type': 'application/json' }); return res.end('{}'); }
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
process.env.JWT_SECRET = 'admin-token-secret-for-tests-only-0123456789';
process.env.ADMIN_EMAIL = OWNER.email;
process.env.ADMIN_PASSWORD = OWNER.password;
process.env.WHATSAPP_PROVIDER = 'mock';
process.env.EMAIL_CODES_VIA = 'server';
process.env.SMTP_HOST = '';
process.env.BREVO_API_KEY = '';
process.env.NODE_ENV = 'test';

const adminApp = (await import('../src/app.js')).createApp().listen(ADMIN_PORT);
const customerApp = (await import(pathToFileURL(path.join(CUSTOMER_BACKEND, 'src/app.js')).href)).createApp().listen(CUSTOMER_PORT);
const vendorApp = (await import(pathToFileURL(path.join(VENDOR_BACKEND, 'src/app.js')).href)).createApp().listen(VENDOR_PORT);

const SITE = `http://127.0.0.1:${ADMIN_PORT}`;
const A = `${SITE}/api/admin`;
const C = `http://127.0.0.1:${CUSTOMER_PORT}/api/app`;
const V = `http://127.0.0.1:${VENDOR_PORT}/api/vendor`;
const randomIp = () => `10.${crypto.randomInt(255)}.${crypto.randomInt(255)}.${crypto.randomInt(255)}`;
async function call(base, method, url, body, token) {
  const r = await fetch(base + url, {
    method,
    headers: { 'Content-Type': 'application/json', 'X-Forwarded-For': randomIp(), ...(token ? { Authorization: `Bearer ${token}` } : {}) },
    body: body ? JSON.stringify(body) : undefined,
  });
  return { status: r.status, json: await r.json().catch(() => null), headers: r.headers };
}
const a = (m, u, b, t) => call(A, m, u, b, t);
const c = (m, u, b, t) => call(C, m, u, b, t);
const v = (m, u, b, t) => call(V, m, u, b, t);

const wa = await import(pathToFileURL(path.join(BACKEND, 'src/services/whatsapp.js')).href);
const customerWa = await import(pathToFileURL(path.join(CUSTOMER_BACKEND, 'src/services/whatsapp.js')).href);
/** Password, then the WhatsApp code (read from the test outbox). */
async function adminLogin(email, password) {
  const first = await a('POST', '/auth/login', { email, password });
  if (!first.json?.needCode) return first;
  return a('POST', '/auth/verify-code', { challengeId: first.json.challengeId, code: first.json.devCode });
}
const outboxTo = (phone, part) => wa.mockOutbox.filter((m) => m.phone === phone && m.text.includes(part));

async function customerLogin(phone, name = 'Asha Customer') {
  await client.query(`update app_otp_codes set last_sent_at = now() - interval '2 minutes' where phone = $1`, [phone]);
  const r = await c('POST', '/auth/send-otp', { phone });
  return (await c('POST', '/auth/verify-otp', { phone, otp: r.json.otp, fullName: name })).json.token;
}
const { verhoeffValid } = await import(pathToFileURL(path.join(VENDOR_BACKEND, 'src/lib/ids.js')).href);
function validAadhaar(prefix = '23456789012') {
  for (let d = 0; d <= 9; d++) if (verhoeffValid(`${prefix}${d}`)) return `${prefix}${d}`;
  throw new Error('no aadhaar');
}
async function vendorSignUp(phone, businessName, aadhaarPrefix) {
  const registration = {
    fullName: 'Karan Patel', businessName, vendorType: 'retailShop', acceptedTerms: true,
    aadhaarNumber: validAadhaar(aadhaarPrefix),
    address: { addressLine: 'Shop 4, Sahjanand Complex, CG Road', city: 'Ahmedabad', state: 'Gujarat', pincode: '380009' },
  };
  const r = await v('POST', '/auth/send-otp', { phone, purpose: 'register', registration });
  return v('POST', '/auth/verify-otp', { phone, otp: r.json?.otp, registration });
}

// Sample data for SERVE mode and the checks below.
async function seedActivity() {
  const vend = await vendorSignUp('9811100001', 'Shree Krishna Kirana', '23456789012');
  const vToken = vend.json.token;
  // This sample business is already approved.
  await client.query(`update app_vendors set submitted_at = now(), approved_at = now(), approved_by = 'test' where id = $1`, [vend.json.vendor.id]);  const grocery = (await v('GET', '/categories?kind=shop', null, vToken)).json.categories.find((x) => x.name === 'Grocery').id;
  const shop = (await v('POST', '/shops', { name: 'Shree Krishna Kirana', categoryId: grocery, address: 'CG Road', city: 'Ahmedabad', deliveryFee: 20 }, vToken)).json.shop;
  const dal = (await v('POST', `/shops/${shop.id}/products`, { name: 'Toor Dal', unit: '1 kg', price: 155, mrp: 175 }, vToken)).json.product;
  const eventCat = (await v('GET', '/categories?kind=event', null, vToken)).json.categories[0].id;
  const event = (await v('POST', '/events', { title: 'Garba Night', categoryId: eventCat, venue: 'GMDC Ground', city: 'Ahmedabad',
    startsAt: new Date(Date.now() + 5 * 864e5).toISOString(), price: 250, totalSeats: 10 }, vToken)).json.event;

  const cToken = await customerLogin('9822200001');
  const me = (await c('GET', '/me', null, cToken)).json.user;
  await client.query('update app_users set wallet_balance = 2000 where id = $1', [me.id]);
  const addressId = (await c('POST', '/me/addresses', { fullAddress: '12 Shanti Nagar, Satellite', city: 'Ahmedabad', postalCode: '380015' }, cToken)).json.address.id;
  const order = (await c('POST', '/bookings', { kind: 'shop_order', shopId: shop.id, addressId, items: [{ productId: dal.id, quantity: 2 }] }, cToken)).json.booking;
  const tickets = (await c('POST', '/bookings', { kind: 'event', eventId: event.id, quantity: 3, paymentMethod: 'wallet' }, cToken)).json.booking;
  const support = (await c('POST', '/support/tickets', { subject: 'Order late', description: 'My dal order is late by 2 hours.' }, cToken)).json.ticket;
  const review = (await c('POST', '/reviews', { targetType: 'shop', targetId: shop.id, rating: 1, comment: 'Spam spam buy now' }, cToken)).json.review;
  // One that sent its full profile and waits for approval, one still filling it in.
  const waiting = await vendorSignUp('9811100002', 'Maa Ambe Tailors', '34567890123');
  await client.query(`update app_vendors set state = 'Gujarat', email = 'ambe@example.com', email_verified_at = now(),
    photo_url = 'https://example.com/ambe.png', submitted_at = now() - interval '5 minutes' where id = $1`, [waiting.json.vendor.id]);
  const filling = await vendorSignUp('9811100003', 'Rang Decor Events', '45678901234');
  return { vToken, shop, dal, event, cToken, me, order, tickets, support, review, waiting, filling };
}

// Plain PostgreSQL has no anon / authenticated roles.
const festivalsSql = fs.readFileSync(path.join(CUSTOMER_BACKEND, 'test/sql/festivals_legacy.sql'), 'utf8')
  .replace(DIRECT ? /^.*from anon, authenticated;\s*$/gm : /$^/g, '');
async function loadFestivals() {
  await client.query(festivalsSql);
  await client.query(`notify pgrst, 'reload schema'`);
  await new Promise((done) => setTimeout(done, 1500));
}

if (process.env.SERVE) {
  await loadFestivals();
  await seedActivity();
  console.log(`READY admin=${SITE} owner=${OWNER.email}`);
  await new Promise(() => {});
}

try {
  // ------------------------------------------------------------- basics
  let r = await a('GET', '/health');
  ok('health', r.status === 200 && r.json.status === 'ok', show(r));
  ok('API security headers', r.headers.get('cache-control') === 'no-store' && r.headers.get('x-frame-options') === 'DENY');
  const page = await fetch(`${SITE}/`);
  const html = await page.text();
  ok('admin web page is served', page.status === 200 && html.includes('Passwala Admin'), page.status);
  const csp = page.headers.get('content-security-policy') || '';
  ok('web page only runs its own scripts', csp.includes("script-src 'self'") && csp.includes("frame-ancestors 'none'"), csp);
  ok('web page is not indexed by search engines', page.headers.get('x-robots-tag') === 'noindex, nofollow');
  ok('panel script and styles are served', (await fetch(`${SITE}/admin.js`)).status === 200 && (await fetch(`${SITE}/admin.css`)).status === 200);
  for (const t of DIRECT ? [] : ['app_admins', 'app_admin_sessions', 'app_admin_audit']) {
    const anon = await fetch(`http://127.0.0.1:${PROXY_PORT}/rest/v1/${t}?select=*`);
    ok(`${t} closed to the public (anon) key`, anon.status === 401 || anon.status === 403, anon.status);
  }
  r = await a('GET', '/dashboard');
  ok('dashboard needs a login', r.status === 401, show(r));
  r = await a('GET', '/nope', null);
  ok('unknown API path is 404 or 401', r.status === 404 || r.status === 401, show(r));

  // ------------------------------------------------------------- login
  r = await a('POST', '/auth/login', { email: 'someone@else.test', password: OWNER.password });
  ok('unknown email cannot log in', r.status === 401, show(r));
  r = await a('POST', '/auth/login', { email: OWNER.email, password: 'Wrong-pass-1' });
  ok('first owner is not created with a wrong password', r.status === 401, show(r));
  r = await a('POST', '/auth/login', { email: OWNER.email.toUpperCase(), password: OWNER.password });
  ok('right password asks for the WhatsApp code (no token yet)', r.status === 200 && r.json.needCode && !r.json.token
    && r.json.sentTo?.[0] === '+91 63******39', show(r));
  const challenge = r.json.challengeId;
  const loginCode = r.json.devCode;
  ok('login code goes to 6351396239 on WhatsApp', outboxTo('6351396239', loginCode).length === 1);
  r = await a('POST', '/auth/verify-code', { challengeId: challenge, code: loginCode === '000000' ? '111111' : '000000' });
  ok('wrong login code refused', r.status === 400 && !r.json.token, show(r));
  r = await a('POST', '/auth/verify-code', { challengeId: challenge, code: loginCode });
  ok('right code: first login creates the owner from ADMIN_EMAIL / ADMIN_PASSWORD', r.status === 200 && r.json.admin.role === 'owner' && r.json.token, show(r));
  let token = r.json.token;
  const ownerId = r.json.admin?.id;
  r = await a('POST', '/auth/verify-code', { challengeId: challenge, code: loginCode });
  ok('a login code works only once', r.status === 400 && !r.json.token, show(r));
  await new Promise((done) => setTimeout(done, 300));
  ok('login alert sent to 6351396239', outboxTo('6351396239', `${OWNER.email} logged in`).length === 1);
  {
    const f = await a('POST', '/auth/login', { email: OWNER.email, password: OWNER.password });
    let last;
    for (let i = 0; i < 5; i++) last = await a('POST', '/auth/verify-code', { challengeId: f.json.challengeId, code: f.json.devCode === '000000' ? '111111' : '000000' });
    r = await a('POST', '/auth/verify-code', { challengeId: f.json.challengeId, code: f.json.devCode });
    ok('5 wrong codes end that login (right code no longer works)', last.status === 400 && r.status === 400, show(r));
  }
  ok('no password hash sent to the browser', !JSON.stringify(r.json).includes('scrypt'));
  r = await a('GET', '/me', null, token);
  ok('me', r.status === 200 && r.json.admin.email === OWNER.email, show(r));

  const act = await seedActivity();
  r = await a('GET', '/dashboard', null, act.cToken);
  ok('customer app token does not work in the admin panel', r.status === 401, show(r));
  r = await a('GET', '/dashboard', null, act.vToken);
  ok('vendor app token does not work in the admin panel', r.status === 401, show(r));

  // ------------------------------------------------------------- staff admins
  r = await a('POST', '/admins', { email: 'staff@passwala.test', name: 'Riya Staff', password: 'short' }, token);
  ok('weak staff password refused', r.status === 400, show(r));
  r = await a('POST', '/admins', { email: 'staff@passwala.test', name: 'Riya Staff', password: 'Staff-pass-2026' }, token);
  ok('owner adds a staff admin', r.status === 200 && r.json.admin.role === 'staff', show(r));
  const staffId = r.json.admin.id;
  r = await a('POST', '/admins', { email: 'staff@passwala.test', name: 'Again', password: 'Staff-pass-2026' }, token);
  ok('same email twice refused', r.status === 409, show(r));
  r = await adminLogin('staff@passwala.test', 'Staff-pass-2026');
  const staffToken = r.json.token;
  ok('staff logs in', r.status === 200 && staffToken, show(r));
  r = await a('GET', '/admins', null, staffToken);
  ok('staff cannot manage admins', r.status === 403, show(r));
  r = await a('GET', '/dashboard', null, staffToken);
  ok('staff sees the dashboard', r.status === 200, show(r));
  r = await a('GET', '/settings', null, staffToken);
  ok('staff cannot open Settings', r.status === 403, show(r));
  for (let i = 0; i < 5; i++) await a('POST', '/auth/login', { email: 'staff@passwala.test', password: 'Wrong-pass-1' });
  r = await a('POST', '/auth/login', { email: 'staff@passwala.test', password: 'Staff-pass-2026' });
  ok('5 wrong passwords lock the account for a while', r.status === 429, show(r));
  await new Promise((done) => setTimeout(done, 300));
  ok('lock alert sent on WhatsApp', outboxTo('6351396239', 'wrong passwords for staff@passwala.test').length === 1);
  r = await a('PATCH', `/admins/${staffId}`, { isActive: false }, token);
  ok('owner turns off a staff admin', r.status === 200 && r.json.admin.isActive === false, show(r));
  r = await a('GET', '/dashboard', null, staffToken);
  ok('turned-off admin is logged out at once', r.status === 401, show(r));

  // ------------------------------------------------------------- settings
  r = await a('GET', '/settings', null, token);
  ok('settings: login code and alerts go to 6351396239', r.status === 200 && r.json.ready
    && r.json.security.otpPhones.join() === '6351396239' && r.json.security.alertPhones.join() === '6351396239', show(r));
  ok('settings: WhatsApp API comes from the server settings at first', r.json.whatsapp?.source === 'env' && r.json.whatsapp.provider === 'mock', show(r));
  r = await a('PUT', '/settings/security', { otpPhones: ['12345'], alertPhones: [] }, token);
  ok('settings: a wrong number is refused', r.status === 400, show(r));
  r = await a('PUT', '/settings/security', { otpPhones: ['+91 63513 96239', '9876501234'], alertPhones: ['6351396239'] }, token);
  ok('settings: add a second login code number', r.status === 200 && r.json.security.otpPhones.join() === '6351396239,9876501234', show(r));
  r = await a('POST', '/auth/login', { email: OWNER.email, password: OWNER.password });
  ok('login code goes to every login code number', r.json.sentTo?.length === 2 && outboxTo('9876501234', r.json.devCode).length === 1, show(r));
  r = await a('PUT', '/settings/whatsapp', { provider: 'evolution', keys: { EVOLUTION_API_URL: 'https://wa.example.test' } }, token);
  ok('settings: WhatsApp API needs every key', r.status === 400 && /EVOLUTION_INSTANCE/.test(r.json.error), show(r));
  r = await a('PUT', '/settings/whatsapp', { provider: 'evolution', keys: { EVOLUTION_API_URL: 'https://wa.example.test', EVOLUTION_INSTANCE: 'passwala', EVOLUTION_API_KEY: 'secret-key-9876' } }, token);
  ok('settings: save the WhatsApp API in the admin panel', r.status === 200 && r.json.whatsapp.source === 'admin' && r.json.whatsapp.provider === 'evolution', show(r));
  ok('settings: the API key is never sent back in full', !JSON.stringify(r.json).includes('secret-key-9876') && r.json.whatsapp.fields.EVOLUTION_API_KEY.hint === '••••9876'
    && r.json.whatsapp.fields.EVOLUTION_API_URL.value === 'https://wa.example.test', show(r));
  r = await a('PUT', '/settings/whatsapp', { provider: 'evolution', keys: { EVOLUTION_INSTANCE: 'passwala2' } }, token);
  ok('settings: a key left blank keeps the saved one', r.status === 200 && r.json.whatsapp.fields.EVOLUTION_API_KEY.hint === '••••9876'
    && r.json.whatsapp.fields.EVOLUTION_INSTANCE.value === 'passwala2', show(r));
  customerWa.clearWhatsappCache();
  {
    const cfg = await customerWa.whatsappConfig();
    ok('customer server uses the API saved in the admin panel', cfg.source === 'admin' && cfg.provider === 'evolution' && cfg.keys.EVOLUTION_API_KEY === 'secret-key-9876', cfg.source);
  }
  r = await a('DELETE', '/settings/whatsapp', null, token);
  ok('settings: back to the server settings', r.status === 200 && r.json.whatsapp.source === 'env', show(r));
  customerWa.clearWhatsappCache();
  ok('customer server is back on the server settings', (await customerWa.whatsappConfig()).source === 'env');
  {
    const { loginCodeActive } = await import(pathToFileURL(path.join(BACKEND, 'src/lib/settings.js')).href);
    const sec = { otpPhones: ['6351396239'] };
    ok('online with no WhatsApp API the login code is skipped (no lock-out)', loginCodeActive(sec, 'mock', true) === false
      && loginCodeActive(sec, 'evolution', true) === true && loginCodeActive({ otpPhones: [] }, 'evolution', true) === false);
  }
  r = await a('POST', '/settings/whatsapp/test', { phone: '6351396239' }, token);
  ok('settings: test message', r.status === 200 && outboxTo('6351396239', 'test message').length === 1, show(r));
  r = await a('PUT', '/settings/security', { otpPhones: ['6351396239'], alertPhones: ['6351396239'] }, token);
  ok('settings: back to one number', r.status === 200, show(r));

  // ------------------------------------------------------------- dashboard
  r = await a('GET', '/dashboard', null, token);
  const d = r.json?.dashboard;
  ok('dashboard counts', r.status === 200 && d.users === 1 && d.vendors === 3 && d.waitingVendors === 1 && d.bookings === 2 && d.openTickets === 1
    && d.bookingsToday === 2 && d.shops >= 4 && d.upcomingEvents >= 1, show(r));
  ok('dashboard 14-day chart includes today', d.series.length === 14 && d.series.at(-1).bookings === 2
    && d.amountToday === Number(act.order.total) + Number(act.tickets.total), JSON.stringify(d.series.at(-1)));
  ok('dashboard latest lists', d.latestBookings.length === 2 && d.latestVendors.some((x) => x.business_name === 'Shree Krishna Kirana')
    && d.latestTickets[0].subject === 'Order late', show(r));

  // ------------------------------------------------------------- customers
  r = await a('GET', '/users?q=Asha', null, token);
  ok('find a customer by name', r.status === 200 && r.json.users.length === 1 && r.json.total === 1, show(r));
  r = await a('GET', '/users?q=98222', null, token);
  ok('find a customer by phone', r.json.users.length === 1, show(r));
  r = await a('GET', `/users/${act.me.id}`, null, token);
  ok('customer details with bookings, address and wallet', r.status === 200 && r.json.bookings.length === 2
    && r.json.addresses.length === 1 && r.json.wallet.length === 1, show(r));
  r = await a('PATCH', `/users/${act.me.id}`, { isActive: false }, token);
  ok('block a customer', r.status === 200 && r.json.user.is_active === false, show(r));
  r = await c('GET', '/me', null, act.cToken);
  ok('CUSTOMER APP: blocked customer is logged out', r.status === 401, show(r));
  await a('PATCH', `/users/${act.me.id}`, { isActive: true }, token);
  act.cToken = await customerLogin('9822200001');
  ok('unblocked customer can log in again', Boolean(act.cToken));
  r = await a('GET', '/users?active=false', null, token);
  ok('filter blocked customers', r.json.users.length === 0, show(r));

  // ------------------------------------------------------------- listings
  r = await a('GET', '/shops?q=Krishna', null, token);
  ok('find a shop, with its business', r.json.items.length === 1 && r.json.items[0].vendor.business_name === 'Shree Krishna Kirana', show(r));
  r = await a('PATCH', `/shops/${act.shop.id}`, { isActive: false }, token);
  ok('hide a shop', r.status === 200 && r.json.item.is_active === false, show(r));
  r = await c('GET', '/search?q=Krishna');
  ok('CUSTOMER APP: hidden shop is not found', !(r.json.shops || []).some((s) => s.id === act.shop.id), show(r));
  await a('PATCH', `/shops/${act.shop.id}`, { isActive: true }, token);
  r = await c('GET', `/shops/${act.shop.id}`);
  ok('CUSTOMER APP: shown again', r.status === 200, show(r));
  r = await a('PATCH', `/products/${act.dal.id}`, { inStock: false }, token);
  ok('mark a product out of stock', r.status === 200 && r.json.item.in_stock === false, show(r));
  r = await a('GET', '/products?inStock=false', null, token);
  ok('filter out-of-stock products', r.json.items.some((p) => p.id === act.dal.id), show(r));
  r = await a('GET', '/events?when=upcoming', null, token);
  ok('upcoming events', r.json.items.some((e) => e.id === act.event.id), show(r));
  r = await a('GET', '/services', null, token);
  ok('services list', r.status === 200 && r.json.total >= 1, show(r));
  r = await a('PATCH', `/shops/${act.shop.id}`, { isActive: 'no' }, token);
  ok('bad input refused', r.status === 400, show(r));
  r = await a('PATCH', '/shops/not-an-id', { isActive: true }, token);
  ok('bad id refused', r.status === 400, show(r));

  // ------------------------------------------------------------- bookings
  r = await a('GET', `/bookings?q=${act.order.reference.slice(3, 8).toLowerCase()}`, null, token);
  ok('find a booking by reference', r.json.bookings.length === 1 && r.json.bookings[0].id === act.order.id, show(r));
  r = await a('GET', '/bookings?kind=event&status=open', null, token);
  ok('filter bookings by type and status', r.json.bookings.length === 1 && r.json.bookings[0].id === act.tickets.id, show(r));
  r = await a('GET', `/bookings/${act.order.id}`, null, token);
  ok('booking details with items, customer, address and business', r.status === 200 && r.json.booking.items.length === 1
    && r.json.booking.customer.phone === '9822200001' && r.json.booking.shop.vendor.business_name === 'Shree Krishna Kirana', show(r));
  r = await a('PATCH', `/bookings/${act.order.id}/status`, { status: 'completed' }, token);
  ok('order completed by admin; cash marked paid', r.status === 200 && r.json.booking.status === 'completed' && r.json.booking.payment_status === 'paid', show(r));
  r = await a('PATCH', `/bookings/${act.order.id}/status`, { status: 'cancelled' }, token);
  ok('completed order cannot be cancelled', r.status === 409, show(r));
  const seatsBefore = (await client.query('select available_seats from app_events where id = $1', [act.event.id])).rows[0].available_seats;
  const walletBefore = Number((await client.query('select wallet_balance from app_users where id = $1', [act.me.id])).rows[0].wallet_balance);
  r = await a('PATCH', `/bookings/${act.tickets.id}/status`, { status: 'cancelled', reason: 'Event moved' }, token);
  ok('event booking cancelled by admin with wallet refund', r.status === 200 && r.json.refunded === true && r.json.booking.payment_status === 'refunded', show(r));
  const seatsAfter = (await client.query('select available_seats from app_events where id = $1', [act.event.id])).rows[0].available_seats;
  const walletAfter = Number((await client.query('select wallet_balance from app_users where id = $1', [act.me.id])).rows[0].wallet_balance);
  ok('seats given back and money refunded', seatsAfter === seatsBefore + 3 && walletAfter === walletBefore + Number(act.tickets.total),
    `${seatsBefore}->${seatsAfter} ${walletBefore}->${walletAfter}`);
  r = await c('GET', '/notifications', null, act.cToken);
  ok('CUSTOMER APP: customer is told about the cancel', (r.json.notifications || []).some((n) => n.body.includes('Event moved')), show(r));
  r = await v('GET', `/orders/${act.tickets.id}`, null, act.vToken);
  ok('VENDOR APP: vendor sees the cancelled booking', r.status === 200 && r.json.order.status === 'cancelled', show(r));

  // ------------------------------------------------------------- support, reviews, categories, messages
  r = await a('GET', '/tickets?status=unresolved', null, token);
  ok('open support requests', r.json.tickets.length === 1 && r.json.tickets[0].user.phone === '9822200001', show(r));
  r = await a('PATCH', `/tickets/${act.support.id}`, { status: 'resolved', reply: 'Sorry! Refund added to your wallet.' }, token);
  ok('reply and resolve a request', r.status === 200 && r.json.ticket.status === 'resolved' && r.json.ticket.admin_reply.startsWith('Sorry'), show(r));
  r = await c('GET', '/notifications', null, act.cToken);
  ok('CUSTOMER APP: customer gets the reply', (r.json.notifications || []).some((n) => n.body.includes('Refund added')), show(r));

  r = await a('GET', '/reviews?rating=1', null, token);
  ok('reviews with what was reviewed', r.json.reviews.length === 1 && r.json.reviews[0].targetName === 'Shree Krishna Kirana', show(r));
  r = await a('DELETE', `/reviews/${act.review.id}`, null, token);
  ok('delete a spam review', r.status === 200, show(r));
  const shopRow = (await client.query('select rating, rating_count from app_shops where id = $1', [act.shop.id])).rows[0];
  ok('shop rating updates after the delete', Number(shopRow.rating_count) === 0, JSON.stringify(shopRow));

  r = await a('POST', '/categories', { kind: 'shop', name: 'Dairy', icon: 'local_drink', sortOrder: 5 }, token);
  ok('add a category', r.status === 200 && r.json.category.name === 'Dairy', show(r));
  const dairy = r.json.category.id;
  r = await a('POST', '/categories', { kind: 'shop', name: 'Bad', icon: 'Bad Icon!' }, token);
  ok('bad icon name refused', r.status === 400, show(r));
  r = await v('GET', '/categories?kind=shop', null, act.vToken);
  ok('VENDOR APP: new category can be picked', r.json.categories.some((x) => x.id === dairy), show(r));
  r = await a('PATCH', `/categories/${dairy}`, { isActive: false }, token);
  ok('turn a category off', r.status === 200 && r.json.category.is_active === false, show(r));

  r = await a('POST', '/notifications', { to: 'all', title: 'Diwali offer', body: '10% off on groceries this week', category: 'offers' }, token);
  ok('message to all customers', r.status === 200 && r.json.sent === 1, show(r));
  r = await c('GET', '/notifications', null, act.cToken);
  ok('CUSTOMER APP: offer message arrives', (r.json.notifications || []).some((n) => n.title === 'Diwali offer'), show(r));

  // ------------------------------------------------------------- businesses
  r = await a('GET', '/vendors?q=Krishna', null, token);
  ok('find a business', r.json.vendors.length === 1 && r.json.vendors[0].city === 'Ahmedabad', show(r));
  const vendorId = r.json.vendors[0].id;
  ok('Aadhaar is never shown in full', !JSON.stringify(r.json).includes(validAadhaar('23456789012')) && r.json.vendors[0].aadhaar_last4?.length === 4);
  r = await a('GET', `/vendors/${vendorId}`, null, token);
  ok('business details with shops and events', r.status === 200 && r.json.shops.length === 1 && r.json.events.length === 1, show(r));
  r = await a('PATCH', `/vendors/${vendorId}`, { status: 'suspended' }, token);
  ok('suspend a business and hide its listings', r.status === 200 && r.json.vendor.status === 'suspended' && r.json.hiddenListings === 2, show(r));
  r = await v('GET', '/me', null, act.vToken);
  ok('VENDOR APP: suspended business is locked out', r.status === 401 || r.status === 403, show(r));
  r = await c('GET', `/events/${act.event.id}`);
  ok('CUSTOMER APP: suspended business event is gone', r.status === 404, show(r));
  r = await a('PATCH', `/vendors/${vendorId}`, { status: 'active' }, token);
  ok('reactivate a business', r.status === 200 && r.json.vendor.status === 'active', show(r));

  // ------------------------------------------------------------- approving new businesses
  r = await a('GET', '/dashboard', null, token);
  ok('dashboard counts businesses waiting for approval', r.json.dashboard.waitingVendors === 1, show(r));
  r = await a('GET', '/vendors?status=pending', null, token);
  const waitRow = r.json.vendors?.[0];
  ok('"Waiting approval" filter lists it with its automatic time', r.json.vendors.length === 1 && waitRow.business_name === 'Maa Ambe Tailors'
    && waitRow.approval === 'pending' && waitRow.profile_percent === 100
    && Math.abs(new Date(waitRow.auto_approve_at) - Date.now() - 25 * 60 * 1000) < 60 * 1000, show(r));
  r = await a('GET', '/vendors?status=incomplete', null, token);
  ok('"Profile incomplete" filter lists what is missing', r.json.vendors.length === 1 && r.json.vendors[0].approval === 'incomplete'
    && r.json.vendors[0].profile_missing.includes('photo'), show(r));
  r = await a('POST', `/vendors/${r.json.vendors[0].id}/approve`, null, token);
  ok('cannot approve a profile that is not finished', r.status === 400, show(r));
  r = await v('GET', '/categories?kind=shop', null, act.waiting.json.token);
  ok('VENDOR APP: waiting business cannot add shops yet', r.status === 403, show(r));
  r = await a('POST', `/vendors/${waitRow.id}/approve`, null, token);
  ok('approve a business', r.status === 200 && r.json.vendor.approval === 'approved' && r.json.vendor.approved_by === 'admin', show(r));
  ok('approval saved with the admin who approved', (await client.query('select approved_by from app_vendors where id = $1', [waitRow.id])).rows[0].approved_by === ownerId);
  r = await v('GET', '/me', null, act.waiting.json.token);
  ok('VENDOR APP: approved by the admin, dashboard opens', r.json.vendor.approval.state === 'approved' && r.json.vendor.approval.approvedBy === 'admin', show(r));
  r = await v('GET', '/categories?kind=shop', null, act.waiting.json.token);
  ok('VENDOR APP: approved business can add shops', r.status === 200, show(r));

  // ------------------------------------------------------------- festivals
  r = await a('GET', '/festivals', null, token);
  if (!DIRECT) ok('festivals: clear message before festivals.sql is run', r.status === 503 && /festivals\.sql/.test(r.json?.error), show(r));
  else ok('festivals: already part of main_database.sql', r.status === 200, show(r));
  await loadFestivals();
  r = await a('GET', '/festivals?when=all', null, token);
  ok('festivals: the 2026-27 list is there', r.status === 200 && r.json.festivals.some((f) => f.name === 'Diwali' && f.starts_on === '2027-10-28' && f.art === 'diwali'), show(r));
  const today = r.json.today;
  r = await a('POST', '/festivals', { name: 'Holi', greeting: 'Happy Holi', startsOn: '2027-03-21', endsOn: '2027-03-22' }, token);
  ok('festivals: same festival on the same date refused', r.status === 409, show(r));
  r = await a('POST', '/festivals', { name: 'Bad', greeting: 'Bad', startsOn: '2027-02-30' }, token);
  ok('festivals: impossible date refused', r.status === 400, show(r));
  r = await a('POST', '/festivals', { name: 'Bad', greeting: 'Bad', startsOn: '2027-03-10', endsOn: '2027-03-01' }, token);
  ok('festivals: end before start refused', r.status === 400, show(r));
  r = await a('POST', '/festivals', { name: 'Bad', greeting: 'Bad', startsOn: today, emoji: '<b>' }, token);
  ok('festivals: emoji must be an emoji', r.status === 400, show(r));
  r = await a('POST', '/festivals', { name: 'Bad', greeting: 'Bad', startsOn: today, art: '../logo' }, token);
  ok('festivals: only the app pictures can be picked', r.status === 400, show(r));
  r = await a('POST', '/festivals', { name: 'Passwala Day', greeting: 'Happy Passwala Day', message: 'Thank you for shopping local!',
    emoji: '🧡', theme: 'saffron', art: 'celebrate', startsOn: today }, token);
  ok('festivals: add one for today', r.status === 200 && r.json.festival.ends_on === today && r.json.festival.art === 'celebrate', show(r));
  ok('festivals: its picture is served to the panel', (await fetch(`${SITE}/festivals/celebrate.png`)).headers.get('content-type') === 'image/png');
  const fest = r.json.festival;
  r = await c('GET', '/festivals/today');
  ok('festivals: customer app sees it today, with its picture', r.status === 200 && r.json.festivals[0]?.greeting === 'Happy Passwala Day' && r.json.festivals[0]?.art === 'celebrate', show(r));
  r = await a('PATCH', `/festivals/${fest.id}`, { art: null }, token);
  ok('festivals: picture can be removed (emoji shows)', r.status === 200 && r.json.festival.art === null, show(r));
  r = await a('PATCH', `/festivals/${fest.id}`, { greeting: 'Happy Founders Day', theme: 'royal' }, token);
  ok('festivals: edit greeting and colour', r.status === 200 && r.json.festival.greeting === 'Happy Founders Day' && r.json.festival.theme === 'royal', show(r));
  r = await a('PATCH', `/festivals/${fest.id}`, { isActive: false }, token);
  r = await c('GET', '/festivals/today');
  ok('festivals: hidden one leaves the app', !r.json.festivals.some((f) => f.id === fest.id), show(r));
  r = await a('DELETE', `/festivals/${fest.id}`, null, token);
  ok('festivals: delete', r.status === 200, show(r));

  // ------------------------------------------------------------- audit, password, logout
  r = await a('GET', '/audit', null, token);
  const actions = (r.json.entries || []).map((e) => e.action);
  ok('every change is recorded', ['block_user', 'hide_shop', 'booking_cancelled', 'update_ticket', 'delete_review', 'suspend_vendor', 'approve_vendor', 'send_notification', 'add_festival', 'update_festival', 'delete_festival', 'update_login_security', 'update_whatsapp_api', 'reset_whatsapp_api']
    .every((x) => actions.includes(x)), actions.join(','));
  r = await a('PATCH', '/me/password', { currentPassword: 'nope', newPassword: 'New-owner-pass-1' }, token);
  ok('password change needs the current one', r.status === 400, show(r));
  r = await a('PATCH', '/me/password', { currentPassword: OWNER.password, newPassword: 'New-owner-pass-1' }, token);
  ok('change own password', r.status === 200, show(r));
  r = await adminLogin(OWNER.email, 'New-owner-pass-1');
  ok('log in with the new password', r.status === 200 && r.json.token, show(r));
  r = await a('POST', '/auth/logout', null, token);
  r = await a('GET', '/me', null, token);
  ok('logged out token stops working', r.status === 401, show(r));
} catch (err) {
  ok('test run finished without crashing', false, err.stack);
} finally {
  adminApp.close(); customerApp.close(); vendorApp.close(); proxy.close(); rest.kill();
  await client.end();
  await pg.stop();
  const failed = results.filter(([pass]) => !pass);
  console.log(`\n${results.length - failed.length}/${results.length} passed`);
  process.exit(failed.length ? 1 : 0);
}
