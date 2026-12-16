// Shops, products, services, events and search. Public: no login needed.
import express from 'express';
import { db } from '../config/supabase.js';
import { check, fail, handle } from '../lib/http.js';
import {
  cleanText, isUuid, money, newReference, paging, requireUuid, searchTerm, TARGET_TABLES,
} from '../lib/validate.js';
import { requireUser } from '../middleware/auth.js';

const router = express.Router();
router.get('/categories', handle(async (req, res) => {
  let query = db.from('app_categories').select('id, kind, name, icon').eq('is_active', true)
    .order('kind').order('sort_order');
  if (['shop', 'service', 'event'].includes(req.query.kind)) query = query.eq('kind', req.query.kind);
  res.json({ success: true, categories: check(await query) });
}));

function listQuery(table, columns, req, searchCols) {
  const { from, to } = paging(req);
  let query = db.from(table).select(columns).eq('is_active', true).range(from, to);
  if (isUuid(req.query.category)) query = query.eq('category_id', req.query.category);
  if (req.query.city) query = query.ilike('city', searchTerm(req.query.city));
  const q = searchTerm(req.query.q);
  if (q) query = query.or(searchCols.map((c) => `${c}.ilike.%${q}%`).join(','));
  return query;
}

/** lat/lng from the query, or null. */
function point(req) {
  const lat = Number(req.query.lat), lng = Number(req.query.lng);
  if (!Number.isFinite(lat) || !Number.isFinite(lng) || Math.abs(lat) > 90 || Math.abs(lng) > 180) return null;
  return { lat, lng };
}

function distanceKm(a, b) {
  const rad = (d) => (d * Math.PI) / 180;
  const dLat = rad(b.lat - a.lat), dLng = rad(b.lng - a.lng);
  const h = Math.sin(dLat / 2) ** 2 + Math.cos(rad(a.lat)) * Math.cos(rad(b.lat)) * Math.sin(dLng / 2) ** 2;
  return 6371 * 2 * Math.asin(Math.sqrt(h));
}

// With ?lat=&lng= only shops within radiusKm (default 15, max 50) come back,
// nearest first, each with distance_km. Without them: all shops, top rated first.
router.get('/shops', handle(async (req, res) => {
  const here = point(req);
  const columns = '*, category:app_categories(id, name, icon)';
  if (!here) {
    const rows = check(await listQuery('app_shops', columns, req, ['name', 'description'])
      .order('rating', { ascending: false }));
    return res.json({ success: true, shops: rows });
  }

  const radius = Math.min(Math.max(Number(req.query.radiusKm) || 15, 1), 50);
  const dLat = radius / 111;
  const dLng = radius / (111 * Math.max(Math.cos((here.lat * Math.PI) / 180), 0.01));
  const { from, to } = paging(req);
  let query = db.from('app_shops').select(columns).eq('is_active', true)
    .gte('latitude', here.lat - dLat).lte('latitude', here.lat + dLat)
    .gte('longitude', here.lng - dLng).lte('longitude', here.lng + dLng)
    .limit(500);
  if (isUuid(req.query.category)) query = query.eq('category_id', req.query.category);
  const q = searchTerm(req.query.q);
  if (q) query = query.or(`name.ilike.%${q}%,description.ilike.%${q}%`);

  const rows = check(await query)
    .map((s) => ({ ...s, distance_km: Math.round(distanceKm(here, { lat: s.latitude, lng: s.longitude }) * 100) / 100 }))
    .filter((s) => s.distance_km <= radius)
    .sort((a, b) => a.distance_km - b.distance_km || b.rating - a.rating);
  res.json({ success: true, radiusKm: radius, shops: rows.slice(from, to + 1) });
}));

router.get('/shops/:id', handle(async (req, res) => {
  const id = requireUuid(req.params.id, 'Shop');
  const shop = check(await db.from('app_shops').select('*, category:app_categories(id, name, icon)')
    .eq('id', id).eq('is_active', true).maybeSingle());
  if (!shop) fail(404, 'Shop not found.');
  const products = check(await db.from('app_products').select('*').eq('shop_id', id).order('name'));
  res.json({ success: true, shop, products });
}));

router.get('/products/:id', handle(async (req, res) => {
  const id = requireUuid(req.params.id, 'Product');
  const product = check(await db.from('app_products').select('*, shop:app_shops(*, category:app_categories(id, name, icon))').eq('id', id).maybeSingle());
  if (!product) fail(404, 'Product not found.');
  res.json({ success: true, product });
}));

router.get('/services', handle(async (req, res) => {
  const rows = check(await listQuery('app_services', '*, category:app_categories(id, name, icon)', req, ['name', 'description', 'provider_name'])
    .order('rating', { ascending: false }));
  res.json({ success: true, services: rows });
}));

router.get('/services/:id', handle(async (req, res) => {
  const id = requireUuid(req.params.id, 'Service');
  const service = check(await db.from('app_services').select('*, category:app_categories(id, name, icon)')
    .eq('id', id).eq('is_active', true).maybeSingle());
  if (!service) fail(404, 'Service not found.');
  res.json({ success: true, service });
}));

router.get('/events', handle(async (req, res) => {
  let query = listQuery('app_events', '*, category:app_categories(id, name, icon)', req, ['title', 'description', 'venue'])
    .order('starts_at', { ascending: true });
  if (req.query.include_past !== 'true') query = query.gte('starts_at', new Date().toISOString());
  res.json({ success: true, events: check(await query) });
}));

router.get('/events/:id', handle(async (req, res) => {
  const id = requireUuid(req.params.id, 'Event');
  const event = check(await db.from('app_events').select('*, category:app_categories(id, name, icon)')
    .eq('id', id).eq('is_active', true).maybeSingle());
  if (!event) fail(404, 'Event not found.');
  // Ticket types and dates; empty lists mean the plain single-price event.
  const tickets = check(await db.from('app_event_tickets')
    .select('id, name, price, total_seats, available_seats, sort_order')
    .eq('event_id', id).eq('is_active', true).order('sort_order'));
  const dates = check(await db.from('app_event_dates')
    .select('id, starts_at, ends_at, venue, city, sort_order')
    .eq('event_id', id).gte('starts_at', new Date().toISOString()).order('starts_at'));
  res.json({ success: true, event: { ...event, tickets, dates } });
}));

router.get('/search', handle(async (req, res) => {
  const q = searchTerm(req.query.q);
  if (q.length < 2) return res.json({ success: true, shops: [], products: [], services: [], events: [] });
  const like = (cols) => cols.map((c) => `${c}.ilike.%${q}%`).join(',');
  const withCategory = '*, category:app_categories(id, name, icon)';
  // Same row shape as the list endpoints, so the app can open and order them.
  // Each product carries its (open) shop, which the cart needs.
  const [shops, products, services, events] = await Promise.all([
    db.from('app_shops').select(withCategory).eq('is_active', true).or(like(['name', 'description']))
      .order('rating', { ascending: false }).limit(20),
    db.from('app_products').select(`*, shop:app_shops!inner(${withCategory})`).eq('in_stock', true)
      .eq('shop.is_active', true).ilike('name', `%${q}%`).order('name').limit(20),
    db.from('app_services').select(withCategory).eq('is_active', true).or(like(['name', 'description', 'provider_name']))
      .order('rating', { ascending: false }).limit(20),
    db.from('app_events').select(withCategory).eq('is_active', true)
      .gte('starts_at', new Date().toISOString()).or(like(['title', 'description', 'venue']))
      .order('starts_at', { ascending: true }).limit(20),
  ]);
  res.json({ success: true, shops: check(shops), products: check(products), services: check(services), events: check(events) });
}));

export default router;
