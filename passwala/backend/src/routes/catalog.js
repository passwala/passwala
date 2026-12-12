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

router.get('/shops', handle(async (req, res) => {
  const rows = check(await listQuery('app_shops', '*, category:app_categories(id, name, icon)', req, ['name', 'description'])
    .order('rating', { ascending: false }));
  res.json({ success: true, shops: rows });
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
  const product = check(await db.from('app_products').select('*, shop:app_shops(id, name, address, city)').eq('id', id).maybeSingle());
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
  res.json({ success: true, event });
}));

router.get('/search', handle(async (req, res) => {
  const q = searchTerm(req.query.q);
  if (q.length < 2) return res.json({ success: true, shops: [], products: [], services: [], events: [] });
  const like = (cols) => cols.map((c) => `${c}.ilike.%${q}%`).join(',');
  const [shops, products, services, events] = await Promise.all([
    db.from('app_shops').select('id, name, city, rating, image_url').eq('is_active', true).or(like(['name', 'description'])).limit(10),
    db.from('app_products').select('id, name, price, unit, shop_id').eq('in_stock', true).ilike('name', `%${q}%`).limit(10),
    db.from('app_services').select('id, name, base_price, rating, provider_name').eq('is_active', true).or(like(['name', 'description', 'provider_name'])).limit(10),
    db.from('app_events').select('id, title, venue, starts_at, price').eq('is_active', true)
      .gte('starts_at', new Date().toISOString()).or(like(['title', 'description', 'venue'])).limit(10),
  ]);
  res.json({ success: true, shops: check(shops), products: check(products), services: check(services), events: check(events) });
}));

export default router;
