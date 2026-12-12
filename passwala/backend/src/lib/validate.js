// Input cleaning and small value helpers.
import crypto from 'crypto';
import { fail } from './http.js';

const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

export const isUuid = (v) => typeof v === 'string' && UUID_RE.test(v);
export const requireUuid = (v, name) => (isUuid(v) ? v : fail(400, `${name} is invalid`));

/** 10 digit Indian mobile number, or null. */
export function cleanPhone(raw) {
  const digits = String(raw ?? '').replace(/\D/g, '');
  const ten = digits.length > 10 && digits.startsWith('91') ? digits.slice(-10) : digits;
  return /^[6-9]\d{9}$/.test(ten) ? ten : null;
}

/** Trimmed text cut to max length, or null when empty. */
export function cleanText(v, max = 500) {
  if (v === undefined || v === null) return null;
  const s = String(v).trim();
  return s ? s.slice(0, max) : null;
}

/** Make free text safe to put inside a PostgREST or() / ilike filter. */
export function searchTerm(q) {
  return String(q ?? '').replace(/[^\p{L}\p{N}\s\-&']/gu, ' ').replace(/\s+/g, ' ').trim().slice(0, 60);
}

export function paging(req) {
  const limit = Math.min(Math.max(parseInt(req.query.limit, 10) || 20, 1), 50);
  const page = Math.max(parseInt(req.query.page, 10) || 1, 1);
  return { from: (page - 1) * limit, to: page * limit - 1, page, limit };
}

export const money = (n) => Math.round(Number(n) * 100) / 100;

/** Short reference shown to users, e.g. PW-7K2Q9X. */
export function newReference(prefix) {
  const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  let out = '';
  for (const b of crypto.randomBytes(6)) out += alphabet[b % alphabet.length];
  return `${prefix}-${out}`;
}

/** Item types that can be saved or reviewed, and their tables. */
export const TARGET_TABLES = { shop: 'app_shops', product: 'app_products', service: 'app_services', event: 'app_events' };
