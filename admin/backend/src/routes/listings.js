// Shops, products, services and events: see them all, hide or show them.
import express from 'express';
import { db } from '../config/supabase.js';
import { check, fail, handle } from '../lib/http.js';
import { boolParam, listed, pageOf, searchFilter } from '../lib/query.js';
import { isUuid, requireUuid } from '../lib/validate.js';
import { audit } from '../services/audit.js';

const router = express.Router();

const KINDS = {
  shops: {
    table: 'app_shops', label: 'Shop', name: 'name', search: ['name', 'city', 'address', 'phone'],
    select: 'id, name, description, phone, address, city, image_url, delivery_fee, rating, rating_count, is_active, created_at, '
      + 'category:app_categories(name), vendor:app_vendors(id, business_name, phone)',
  },
  services: {
    table: 'app_services', label: 'Service', name: 'name', search: ['name', 'city', 'provider_name', 'provider_phone'],
    select: 'id, name, description, provider_name, provider_phone, base_price, duration_min, city, image_url, rating, rating_count, is_active, created_at, '
      + 'category:app_categories(name), vendor:app_vendors(id, business_name, phone)',
  },
  events: {
    table: 'app_events', label: 'Event', name: 'title', search: ['title', 'city', 'venue', 'organizer_name'],
    select: 'id, title, description, cover_image_url, venue, city, starts_at, ends_at, organizer_name, organizer_contact, price, '
      + 'total_seats, available_seats, is_active, created_at, category:app_categories(name), vendor:app_vendors(id, business_name, phone)',
  },
};

for (const [path, k] of Object.entries(KINDS)) {
  router.get(`/${path}`, handle(async (req, res) => {
    const p = pageOf(req);
    let q = db.from(k.table).select(k.select, { count: 'exact' }).order('created_at', { ascending: false });
    const f = searchFilter(req.query.q, k.search);
    if (f) q = q.or(f);
    const active = boolParam(req.query.active);
    if (active !== undefined) q = q.eq('is_active', active);
    if (isUuid(req.query.vendorId)) q = q.eq('vendor_id', req.query.vendorId);
    if (path === 'events' && req.query.when === 'upcoming') q = q.gte('starts_at', new Date().toISOString());
    if (path === 'events' && req.query.when === 'past') q = q.lt('starts_at', new Date().toISOString());
    const out = await listed(q, p);
    res.json({ success: true, items: out.rows, total: out.total, page: out.page, limit: out.limit });
  }));

  router.patch(`/${path}/:id`, handle(async (req, res) => {
    const id = requireUuid(req.params.id, k.label);
    if (typeof req.body?.isActive !== 'boolean') fail(400, 'Say if it is shown (isActive: true/false).');
    const row = check(await db.from(k.table).update({ is_active: req.body.isActive }).eq('id', id)
      .select(k.select).maybeSingle());
    if (!row) fail(404, `${k.label} not found.`);
    await audit(req, req.body.isActive ? `show_${path.slice(0, -1)}` : `hide_${path.slice(0, -1)}`,
      path.slice(0, -1), id, { name: row[k.name] });
    res.json({ success: true, item: row });
  }));
}

// ------------------------------------------------------------------ products
const PRODUCT_COLS = 'id, name, description, unit, price, mrp, image_url, in_stock, created_at, shop:app_shops(id, name, city)';

router.get('/products', handle(async (req, res) => {
  const p = pageOf(req);
  let q = db.from('app_products').select(PRODUCT_COLS, { count: 'exact' }).order('created_at', { ascending: false });
  const f = searchFilter(req.query.q, ['name', 'description']);
  if (f) q = q.or(f);
  if (isUuid(req.query.shopId)) q = q.eq('shop_id', req.query.shopId);
  const inStock = boolParam(req.query.inStock);
  if (inStock !== undefined) q = q.eq('in_stock', inStock);
  const out = await listed(q, p);
  res.json({ success: true, items: out.rows, total: out.total, page: out.page, limit: out.limit });
}));

router.patch('/products/:id', handle(async (req, res) => {
  const id = requireUuid(req.params.id, 'Product');
  if (typeof req.body?.inStock !== 'boolean') fail(400, 'Say if it is in stock (inStock: true/false).');
  const row = check(await db.from('app_products').update({ in_stock: req.body.inStock }).eq('id', id)
    .select(PRODUCT_COLS).maybeSingle());
  if (!row) fail(404, 'Product not found.');
  await audit(req, req.body.inStock ? 'product_in_stock' : 'product_out_of_stock', 'product', id, { name: row.name });
  res.json({ success: true, item: row });
}));

export default router;
