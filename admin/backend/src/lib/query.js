// Small helpers shared by the admin list routes.
import { db } from '../config/supabase.js';
import { check } from './http.js';
import { searchTerm } from './validate.js';

/** Page from ?page=&limit= (limit 1..50, default 20) with the row range. */
export function pageOf(req, def = 20) {
  const limit = Math.min(Math.max(parseInt(req.query.limit, 10) || def, 1), 50);
  const page = Math.max(parseInt(req.query.page, 10) || 1, 1);
  return { page, limit, from: (page - 1) * limit, to: page * limit - 1 };
}

/** Runs a list query that was built with { count: 'exact' }. */
export async function listed(query, p) {
  const { data, error, count } = await query.range(p.from, p.to);
  check({ data, error });
  return { rows: data, total: count ?? data.length, page: p.page, limit: p.limit };
}

/** or() filter: any of the columns contains the search text, or null. */
export function searchFilter(q, columns) {
  const term = searchTerm(q);
  if (!term) return null;
  return columns.map((c) => `${c}.ilike.*${term}*`).join(',');
}

/** Exact row count of a table, with optional filters applied by [fn]. */
export async function countOf(table, fn = (q) => q) {
  const { count, error } = await fn(db.from(table).select('id', { count: 'exact', head: true }));
  check({ data: null, error });
  return count || 0;
}

/** Start of today in India time, as an ISO string. */
export function startOfIndianDay(daysAgo = 0) {
  const ist = new Date(Date.now() + 5.5 * 3600 * 1000);
  const start = Date.UTC(ist.getUTCFullYear(), ist.getUTCMonth(), ist.getUTCDate()) - 5.5 * 3600 * 1000;
  return new Date(start - daysAgo * 24 * 3600 * 1000).toISOString();
}

/** "true"/"false" query value as a boolean, or undefined. */
export const boolParam = (v) => (v === 'true' ? true : v === 'false' ? false : undefined);
