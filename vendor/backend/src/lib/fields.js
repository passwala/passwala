// Field readers for listings. Each returns a clean value or throws a 400.
// `undefined` input means "not sent": callers skip it on updates.
import { db } from '../config/supabase.js';
import { check, fail } from './http.js';
import { cleanPhone, isUuid, money } from './validate.js';

export function text(v, label, { min = 1, max = 200, required = false } = {}) {
  if (v === undefined || v === null || String(v).trim() === '') {
    if (required) fail(400, `${label} is required.`);
    return null;
  }
  const s = String(v).trim().replace(/[ \t]+/g, ' ');
  if (s.length < min) fail(400, `${label} is too short.`);
  if (s.length > max) fail(400, `${label} is too long (max ${max} characters).`);
  return s;
}

export function price(v, label, { required = false, max = 1_000_000 } = {}) {
  if (v === undefined || v === null || v === '') {
    if (required) fail(400, `${label} is required.`);
    return null;
  }
  const n = Number(v);
  if (!Number.isFinite(n) || n < 0) fail(400, `${label} must be 0 or more.`);
  if (n > max) fail(400, `${label} is too high.`);
  return money(n);
}

export function int(v, label, { min = 0, max = 100_000, required = false } = {}) {
  if (v === undefined || v === null || v === '') {
    if (required) fail(400, `${label} is required.`);
    return null;
  }
  const n = Number(v);
  if (!Number.isInteger(n) || n < min || n > max) fail(400, `${label} must be a whole number from ${min} to ${max}.`);
  return n;
}

export function bool(v, label) {
  if (v === undefined) return undefined;
  if (typeof v !== 'boolean') fail(400, `${label} must be true or false.`);
  return v;
}

/** Photo link: https only (Supabase Storage links from POST /uploads). */
export function imageUrl(v, label = 'Photo') {
  if (v === undefined || v === null || v === '') return null;
  const s = String(v).trim();
  let u;
  try { u = new URL(s); } catch { fail(400, `${label} link is not valid.`); }
  if (u.protocol !== 'https:' && !(u.protocol === 'http:' && ['127.0.0.1', 'localhost'].includes(u.hostname))) {
    fail(400, `${label} link must start with https://`);
  }
  if (s.length > 600) fail(400, `${label} link is too long.`);
  return s;
}

/** "09:30" → "09:30". */
export function clock(v, label) {
  if (v === undefined || v === null || v === '') return null;
  const m = /^([01]\d|2[0-3]):([0-5]\d)(:00)?$/.exec(String(v).trim());
  if (!m) fail(400, `${label} must be a time like 09:30.`);
  return `${m[1]}:${m[2]}`;
}

export function phone(v, label = 'Phone') {
  if (v === undefined || v === null || v === '') return null;
  const p = cleanPhone(v);
  if (!p) fail(400, `${label} must be a valid 10 digit mobile number.`);
  return p;
}

export function coordinate(v, label, limit) {
  if (v === undefined || v === null || v === '') return null;
  const n = Number(v);
  if (!Number.isFinite(n) || Math.abs(n) > limit) fail(400, `${label} is not valid.`);
  return n;
}

export function dateTime(v, label, { required = false } = {}) {
  if (v === undefined || v === null || v === '') {
    if (required) fail(400, `${label} is required.`);
    return null;
  }
  const d = new Date(v);
  if (Number.isNaN(d.getTime())) fail(400, `${label} is not a valid date and time.`);
  return d.toISOString();
}

export function tags(v) {
  if (v === undefined || v === null) return [];
  if (!Array.isArray(v) || v.length > 10) fail(400, 'Tags must be a list of up to 10 words.');
  return [...new Set(v.map((t) => String(t).trim().toLowerCase().slice(0, 30)).filter(Boolean))];
}

/** A category of the given kind ("shop" | "service" | "event"). */
export async function categoryId(v, kind, { required = false } = {}) {
  if (v === undefined || v === null || v === '') {
    if (required) fail(400, 'Choose a category.');
    return null;
  }
  if (!isUuid(v)) fail(400, 'Category is invalid.');
  const row = check(await db.from('app_categories').select('id').eq('id', v).eq('kind', kind).eq('is_active', true).maybeSingle());
  if (!row) fail(400, 'Category not found.');
  return row.id;
}

/** Removes keys whose value is undefined (fields not sent on an update). */
export const sent = (obj) => Object.fromEntries(Object.entries(obj).filter(([, v]) => v !== undefined));

/** Reads a field only when the request has it. */
export const ifSent = (body, key, read) => (Object.hasOwn(body, key) ? read(body[key]) : undefined);
