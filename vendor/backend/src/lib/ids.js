// Checks for Indian ID numbers, the same rules as the vendor app's
// lib/core/utils/id_validators.dart. Each returns the cleaned value, or
// throws a 400 with a message the vendor can act on.
import { fail } from './http.js';

// ---- Aadhaar: 12 digits, does not start with 0 or 1, Verhoeff check digit.
const D = [
  [0, 1, 2, 3, 4, 5, 6, 7, 8, 9], [1, 2, 3, 4, 0, 6, 7, 8, 9, 5], [2, 3, 4, 0, 1, 7, 8, 9, 5, 6],
  [3, 4, 0, 1, 2, 8, 9, 5, 6, 7], [4, 0, 1, 2, 3, 9, 5, 6, 7, 8], [5, 9, 8, 7, 6, 0, 4, 3, 2, 1],
  [6, 5, 9, 8, 7, 1, 0, 4, 3, 2], [7, 6, 5, 9, 8, 2, 1, 0, 4, 3], [8, 7, 6, 5, 9, 3, 2, 1, 0, 4],
  [9, 8, 7, 6, 5, 4, 3, 2, 1, 0],
];
const P = [
  [0, 1, 2, 3, 4, 5, 6, 7, 8, 9], [1, 5, 7, 6, 2, 8, 3, 0, 9, 4], [5, 8, 0, 3, 7, 9, 6, 1, 4, 2],
  [8, 9, 1, 6, 0, 4, 3, 5, 2, 7], [9, 4, 5, 3, 1, 2, 6, 8, 7, 0], [4, 2, 8, 6, 5, 7, 3, 9, 0, 1],
  [2, 7, 9, 3, 8, 0, 6, 4, 1, 5], [7, 0, 4, 6, 9, 1, 3, 2, 5, 8],
];

export function verhoeffValid(digits) {
  let c = 0;
  const arr = [...digits].reverse().map(Number);
  for (let i = 0; i < arr.length; i++) c = D[c][P[i % 8][arr[i]]];
  return c === 0;
}

/** Returns the 12 digit Aadhaar number. */
export function aadhaar(raw) {
  const digits = String(raw ?? '').replace(/[\s-]/g, '');
  if (!digits) fail(400, 'Enter your 12 digit Aadhaar number.');
  if (!/^\d{12}$/.test(digits)) fail(400, 'Aadhaar number must be 12 digits.');
  if (/^[01]/.test(digits)) fail(400, 'Aadhaar number cannot start with 0 or 1.');
  if (!verhoeffValid(digits)) fail(400, 'This Aadhaar number is not valid. Please check it.');
  return digits;
}

// ---- GSTIN: 15 characters, state code 01-38, PAN inside, mod-36 check character.
const GST_RE = /^\d{2}[A-Z]{5}\d{4}[A-Z][1-9A-Z]Z[0-9A-Z]$/;
const CHARS = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ';

export function gstCheckChar(first14) {
  let sum = 0;
  for (let i = 0; i < 14; i++) {
    const v = CHARS.indexOf(first14[i]) * (i % 2 === 0 ? 1 : 2);
    sum += Math.floor(v / 36) + (v % 36);
  }
  return CHARS[(36 - (sum % 36)) % 36];
}

/** Optional: returns the upper-case GSTIN, or null when empty. */
export function optionalGst(raw) {
  const v = String(raw ?? '').replace(/\s/g, '').toUpperCase();
  if (!v) return null;
  if (v.length !== 15) fail(400, 'GST number must be 15 characters.');
  if (!GST_RE.test(v)) fail(400, 'GST number format is not right (e.g. 24ABCDE1234F1Z5).');
  const state = Number(v.slice(0, 2));
  if (state < 1 || state > 38) fail(400, 'GST number has a wrong state code.');
  if (gstCheckChar(v.slice(0, 14)) !== v[14]) fail(400, 'This GST number is not valid. Please check it.');
  return v;
}

/** Optional shop / trade / event licence number: 5-25 of A-Z 0-9 / -, with a digit. */
export function optionalLicence(raw) {
  const v = String(raw ?? '').trim().toUpperCase();
  if (!v) return null;
  if (v.length < 5 || v.length > 25) fail(400, 'Licence number must be 5 to 25 characters.');
  if (!/^[A-Z0-9/-]+$/.test(v)) fail(400, 'Licence number can have only letters, digits, / and -.');
  if (!/\d/.test(v)) fail(400, 'Licence number must contain at least one digit.');
  return v;
}

/** A person's name: 2-50 letters, spaces, dots. */
export function personName(raw) {
  const v = String(raw ?? '').trim().replace(/\s+/g, ' ');
  if (v.length < 2) fail(400, 'Enter your full name.');
  if (v.length > 50) fail(400, 'Name is too long (max 50 characters).');
  if (!/^[\p{L}][\p{L} .']*$/u.test(v)) fail(400, 'Name can have only letters and spaces.');
  return v;
}

/** Business / shop name: 2-80 characters, must have a letter. */
export function businessName(raw) {
  const v = String(raw ?? '').trim().replace(/\s+/g, ' ');
  if (v.length < 2) fail(400, 'Enter your business name.');
  if (v.length > 80) fail(400, 'Business name is too long (max 80 characters).');
  if (!/\p{L}/u.test(v)) fail(400, 'Business name must have letters.');
  return v;
}

/** Optional email, lower-case. */
export function optionalEmail(raw) {
  const v = String(raw ?? '').trim().toLowerCase();
  if (!v) return null;
  if (v.length > 120 || !/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(v)) fail(400, 'Enter a valid email address.');
  return v;
}

export const VENDOR_TYPES = ['shop', 'service', 'event'];

/** "shop" | "service" | "event" (also accepts the app's enum names). */
export function vendorType(raw) {
  const v = String(raw ?? '').trim();
  const map = { retailShop: 'shop', localServices: 'service', eventOrganizer: 'event' };
  const t = map[v] || v.toLowerCase();
  if (!VENDOR_TYPES.includes(t)) fail(400, 'Choose what you sell: shop, service or event.');
  return t;
}

/**
 * Business address. Address line, city and 6-digit PIN code are required;
 * state is optional. Returns the app_vendors columns.
 */
export function vendorAddress(raw, { required = true } = {}) {
  const a = raw && typeof raw === 'object' ? raw : {};
  const text = (v) => (typeof v === 'string' ? v.replace(/\s+/g, ' ').trim() : '');
  const line = text(a.addressLine ?? a.address);
  const city = text(a.city);
  const state = text(a.state);
  const pin = text(a.pincode ?? a.postalCode).replace(/\s/g, '');
  if (!required && !line && !city && !pin && !state) return null;
  if (line.length < 5) fail(400, 'Enter your full business address (shop no., building, street).');
  if (line.length > 200) fail(400, 'Address is too long.');
  if (!/^[A-Za-z][A-Za-z .'-]{1,59}$/.test(city)) fail(400, 'Enter a valid city name.');
  if (state && !/^[A-Za-z][A-Za-z .&-]{1,59}$/.test(state)) fail(400, 'Enter a valid state name.');
  if (!/^[1-9][0-9]{5}$/.test(pin)) fail(400, 'Enter a valid 6-digit PIN code.');
  return { address_line: line, city, state: state || null, pincode: pin };
}

/** True when the database is missing a column (an older schema). */
export const isMissingColumn = (error) =>
  Boolean(error) && (error.code === 'PGRST204' || error.code === '42703');