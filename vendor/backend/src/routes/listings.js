// The vendor's own shops, products, services and events. They live in the
// same tables the customer app reads (app_shops, app_products, app_services,
// app_events), so an active listing shows up in the customer app at once.
import express from 'express';
import { db } from '../config/supabase.js';
import { check, fail, handle } from '../lib/http.js';
import { requireUuid } from '../lib/validate.js';
import {
  bool, categoryId, clock, coordinate, dateTime, ifSent, imageUrl, int, phone, price, sent, tags, text,
} from '../lib/fields.js';
import { requireApproved } from '../middleware/auth.js';

const MAX_SHOPS = 10;
const MAX_PRODUCTS_PER_SHOP = 1000;
const MAX_SERVICES = 50;
const MAX_EVENTS = 100;

const router = express.Router();
router.use(['/categories', '/shops', '/products', '/services', '/events'], requireApproved);

router.get('/categories', handle(async (req, res) => {
  let query = db.from('app_categories').select('id, kind, name, icon').eq('is_active', true)
    .order('kind').order('sort_order');
  if (['shop', 'service', 'event'].includes(req.query.kind)) query = query.eq('kind', req.query.kind);
  res.json({ success: true, categories: check(await query) });
}));

async function countOwned(table, vendorId) {
  const { count, error } = await db.from(table).select('id', { count: 'exact', head: true })
    .eq('vendor_id', vendorId).eq('is_active', true);
  check({ data: null, error });
  return count || 0;
}

async function owned(table, id, vendorId, label) {
  requireUuid(id, label);
  const row = check(await db.from(table).select('*').eq('id', id).eq('vendor_id', vendorId).maybeSingle());
  if (!row) fail(404, `${label} not found.`);
  return row;
}

// ===================================================================== shops
const SHOP_SELECT = '*, category:app_categories(id, name, icon)';

async function readShop(b, isNew, vendor) {
  const row = sent({
    name: ifSent(b, 'name', (v) => text(v, 'Shop name', { min: 2, max: 80, required: true })),
    description: ifSent(b, 'description', (v) => text(v, 'Description', { max: 1000 })),
    category_id: ifSent(b, 'categoryId', (v) => v), // checked below (async)
    phone: ifSent(b, 'phone', (v) => phone(v, 'Shop phone')),
    address: ifSent(b, 'address', (v) => text(v, 'Address', { min: 5, max: 300, required: true })),
    city: ifSent(b, 'city', (v) => text(v, 'City', { min: 2, max: 60, required: true })),
    latitude: ifSent(b, 'latitude', (v) => coordinate(v, 'Latitude', 90)),
    longitude: ifSent(b, 'longitude', (v) => coordinate(v, 'Longitude', 180)),
    image_url: ifSent(b, 'imageUrl', (v) => imageUrl(v, 'Shop photo')),
    opens_at: ifSent(b, 'opensAt', (v) => clock(v, 'Opening time')),
    closes_at: ifSent(b, 'closesAt', (v) => clock(v, 'Closing time')),
    delivery_fee: ifSent(b, 'deliveryFee', (v) => price(v, 'Delivery fee', { max: 1000 }) ?? 0),
    is_active: bool(b.isActive, 'isActive'),
  });
  if (row.category_id !== undefined) row.category_id = await categoryId(row.category_id, 'shop', { required: isNew });
  if (isNew) {
    if (row.category_id === undefined) row.category_id = await categoryId(undefined, 'shop', { required: true });
    for (const [k, label] of [['name', 'Shop name'], ['address', 'Address'], ['city', 'City']]) {
      if (!row[k]) fail(400, `${label} is required.`);
    }
    row.phone ??= vendor.phone;
  }
  // The map pin needs both numbers (or both cleared).
  if (Object.hasOwn(b, 'latitude') !== Object.hasOwn(b, 'longitude') || (row.latitude == null) !== (row.longitude == null)) {
    fail(400, 'Send both latitude and longitude for the map pin.');
  }
  return row;
}

router.get('/shops', handle(async (req, res) => {
  const rows = check(await db.from('app_shops').select(SHOP_SELECT).eq('vendor_id', req.vendor.id)
    .order('created_at', { ascending: false }));
  res.json({ success: true, shops: rows });
}));

router.post('/shops', handle(async (req, res) => {
  if (await countOwned('app_shops', req.vendor.id) >= MAX_SHOPS) fail(400, `You can have up to ${MAX_SHOPS} shops.`);
  const row = await readShop(req.body || {}, true, req.vendor);
  const shop = check(await db.from('app_shops').insert({ ...row, vendor_id: req.vendor.id, is_active: row.is_active ?? true })
    .select(SHOP_SELECT).single());
  res.status(201).json({ success: true, shop });
}));

router.get('/shops/:id', handle(async (req, res) => {
  await owned('app_shops', req.params.id, req.vendor.id, 'Shop');
  const shop = check(await db.from('app_shops').select(SHOP_SELECT).eq('id', req.params.id).single());
  const products = check(await db.from('app_products').select('*').eq('shop_id', shop.id).order('name'));
  res.json({ success: true, shop, products });
}));

router.patch('/shops/:id', handle(async (req, res) => {
  await owned('app_shops', req.params.id, req.vendor.id, 'Shop');
  const patch = await readShop(req.body || {}, false, req.vendor);
  if (!Object.keys(patch).length) fail(400, 'Nothing to update.');
  const shop = check(await db.from('app_shops').update(patch).eq('id', req.params.id).select(SHOP_SELECT).single());
  res.json({ success: true, shop });
}));

// Closing a shop hides it from customers; old orders stay readable.
router.delete('/shops/:id', handle(async (req, res) => {
  await owned('app_shops', req.params.id, req.vendor.id, 'Shop');
  check(await db.from('app_shops').update({ is_active: false }).eq('id', req.params.id));
  res.json({ success: true });
}));

// ================================================================== products
function readProduct(b, isNew) {
  const row = sent({
    name: ifSent(b, 'name', (v) => text(v, 'Product name', { min: 2, max: 100, required: true })),
    description: ifSent(b, 'description', (v) => text(v, 'Description', { max: 1000 })),
    unit: ifSent(b, 'unit', (v) => text(v, 'Unit', { max: 30 })),
    price: ifSent(b, 'price', (v) => price(v, 'Price', { required: true })),
    mrp: ifSent(b, 'mrp', (v) => price(v, 'MRP')),
    image_url: ifSent(b, 'imageUrl', (v) => imageUrl(v, 'Product photo')),
    in_stock: bool(b.inStock, 'inStock'),
  });
  if (isNew) {
    if (!row.name) fail(400, 'Product name is required.');
    if (row.price == null) fail(400, 'Price is required.');
  }
  return row;
}

function checkMrp(priceValue, mrpValue) {
  if (mrpValue != null && priceValue != null && Number(mrpValue) < Number(priceValue)) {
    fail(400, 'MRP cannot be less than the selling price.');
  }
}

router.get('/shops/:id/products', handle(async (req, res) => {
  const shop = await owned('app_shops', req.params.id, req.vendor.id, 'Shop');
  const products = check(await db.from('app_products').select('*').eq('shop_id', shop.id).order('name'));
  res.json({ success: true, products });
}));

router.post('/shops/:id/products', handle(async (req, res) => {
  const shop = await owned('app_shops', req.params.id, req.vendor.id, 'Shop');
  const row = readProduct(req.body || {}, true);
  checkMrp(row.price, row.mrp);
  const { count, error } = await db.from('app_products').select('id', { count: 'exact', head: true }).eq('shop_id', shop.id);
  check({ data: null, error });
  if ((count || 0) >= MAX_PRODUCTS_PER_SHOP) fail(400, `A shop can have up to ${MAX_PRODUCTS_PER_SHOP} products.`);
  const product = check(await db.from('app_products').insert({ ...row, shop_id: shop.id, in_stock: row.in_stock ?? true })
    .select('*').single());
  res.status(201).json({ success: true, product });
}));

async function ownProduct(id, vendorId) {
  requireUuid(id, 'Product');
  const row = check(await db.from('app_products').select('*, shop:app_shops!inner(id, vendor_id)')
    .eq('id', id).eq('shop.vendor_id', vendorId).maybeSingle());
  if (!row) fail(404, 'Product not found.');
  return row;
}

router.patch('/products/:id', handle(async (req, res) => {
  const current = await ownProduct(req.params.id, req.vendor.id);
  const patch = readProduct(req.body || {}, false);
  if (!Object.keys(patch).length) fail(400, 'Nothing to update.');
  checkMrp(patch.price ?? current.price, Object.hasOwn(patch, 'mrp') ? patch.mrp : current.mrp);
  const product = check(await db.from('app_products').update(patch).eq('id', current.id).select('*').single());
  res.json({ success: true, product });
}));

// Old orders keep the product's name and price (copied into the order).
router.delete('/products/:id', handle(async (req, res) => {
  const current = await ownProduct(req.params.id, req.vendor.id);
  check(await db.from('app_products').delete().eq('id', current.id));
  res.json({ success: true });
}));

// ================================================================== services
const CATEGORY = 'category:app_categories(id, name, icon)';

async function readService(b, isNew, vendor) {
  const row = sent({
    name: ifSent(b, 'name', (v) => text(v, 'Service name', { min: 2, max: 100, required: true })),
    description: ifSent(b, 'description', (v) => text(v, 'Description', { max: 1000 })),
    category_id: ifSent(b, 'categoryId', (v) => v),
    base_price: ifSent(b, 'basePrice', (v) => price(v, 'Price', { required: true })),
    duration_min: ifSent(b, 'durationMin', (v) => int(v, 'Duration (minutes)', { min: 5, max: 24 * 60 })),
    city: ifSent(b, 'city', (v) => text(v, 'City', { min: 2, max: 60, required: true })),
    image_url: ifSent(b, 'imageUrl', (v) => imageUrl(v, 'Service photo')),
    is_active: bool(b.isActive, 'isActive'),
  });
  if (row.category_id !== undefined) row.category_id = await categoryId(row.category_id, 'service', { required: isNew });
  if (isNew) {
    if (row.category_id === undefined) row.category_id = await categoryId(undefined, 'service', { required: true });
    if (!row.name) fail(400, 'Service name is required.');
    if (row.base_price == null) fail(400, 'Price is required.');
    if (!row.city) fail(400, 'City is required.');
    row.provider_name = vendor.business_name;
    row.provider_phone = vendor.phone;
  }
  return row;
}

router.get('/services', handle(async (req, res) => {
  const rows = check(await db.from('app_services').select(`*, ${CATEGORY}`).eq('vendor_id', req.vendor.id)
    .order('created_at', { ascending: false }));
  res.json({ success: true, services: rows });
}));

router.post('/services', handle(async (req, res) => {
  if (await countOwned('app_services', req.vendor.id) >= MAX_SERVICES) fail(400, `You can have up to ${MAX_SERVICES} services.`);
  const row = await readService(req.body || {}, true, req.vendor);
  const service = check(await db.from('app_services').insert({ ...row, vendor_id: req.vendor.id, is_active: row.is_active ?? true })
    .select(`*, ${CATEGORY}`).single());
  res.status(201).json({ success: true, service });
}));

router.patch('/services/:id', handle(async (req, res) => {
  await owned('app_services', req.params.id, req.vendor.id, 'Service');
  const patch = await readService(req.body || {}, false, req.vendor);
  if (!Object.keys(patch).length) fail(400, 'Nothing to update.');
  const service = check(await db.from('app_services').update(patch).eq('id', req.params.id).select(`*, ${CATEGORY}`).single());
  res.json({ success: true, service });
}));

router.delete('/services/:id', handle(async (req, res) => {
  await owned('app_services', req.params.id, req.vendor.id, 'Service');
  check(await db.from('app_services').update({ is_active: false }).eq('id', req.params.id));
  res.json({ success: true });
}));

// ==================================================================== events
async function readEvent(b, isNew, vendor, current) {
  const row = sent({
    title: ifSent(b, 'title', (v) => text(v, 'Event name', { min: 3, max: 120, required: true })),
    description: ifSent(b, 'description', (v) => text(v, 'Description', { max: 2000 })),
    category_id: ifSent(b, 'categoryId', (v) => v),
    cover_image_url: ifSent(b, 'coverImageUrl', (v) => imageUrl(v, 'Event photo')),
    venue: ifSent(b, 'venue', (v) => text(v, 'Venue', { min: 3, max: 200, required: true })),
    city: ifSent(b, 'city', (v) => text(v, 'City', { min: 2, max: 60, required: true })),
    starts_at: ifSent(b, 'startsAt', (v) => dateTime(v, 'Start time', { required: true })),
    ends_at: ifSent(b, 'endsAt', (v) => dateTime(v, 'End time')),
    price: ifSent(b, 'price', (v) => price(v, 'Ticket price') ?? 0),
    tags: ifSent(b, 'tags', tags),
    is_active: bool(b.isActive, 'isActive'),
  });
  if (row.category_id !== undefined) row.category_id = await categoryId(row.category_id, 'event', { required: isNew });
  if (isNew) {
    if (row.category_id === undefined) row.category_id = await categoryId(undefined, 'event', { required: true });
    for (const [k, label] of [['title', 'Event name'], ['venue', 'Venue'], ['city', 'City'], ['starts_at', 'Start time']]) {
      if (!row[k]) fail(400, `${label} is required.`);
    }
    row.organizer_name = vendor.business_name;
    row.organizer_contact = vendor.phone;
  }
  const starts = row.starts_at ?? current?.starts_at;
  const ends = Object.hasOwn(row, 'ends_at') ? row.ends_at : current?.ends_at;
  if (row.starts_at && new Date(row.starts_at).getTime() < Date.now() + 60 * 60 * 1000) {
    fail(400, 'Event must start at least 1 hour from now.');
  }
  if (row.starts_at && new Date(row.starts_at).getTime() > Date.now() + 365 * 24 * 60 * 60 * 1000) {
    fail(400, 'Event can be at most 1 year ahead.');
  }
  if (ends && starts && new Date(ends) <= new Date(starts)) fail(400, 'End time must be after the start time.');
  return row;
}

const seatsField = (b) => (Object.hasOwn(b, 'totalSeats')
  ? (b.totalSeats === null || b.totalSeats === '' ? null : int(b.totalSeats, 'Total seats', { min: 1, max: 100_000 }))
  : undefined);

router.get('/events', handle(async (req, res) => {
  const rows = check(await db.from('app_events').select(`*, ${CATEGORY}`).eq('vendor_id', req.vendor.id)
    .order('starts_at', { ascending: false }));
  res.json({ success: true, events: rows });
}));

router.post('/events', handle(async (req, res) => {
  if (await countOwned('app_events', req.vendor.id) >= MAX_EVENTS) fail(400, `You can have up to ${MAX_EVENTS} events.`);
  const b = req.body || {};
  const row = await readEvent(b, true, req.vendor);
  const seats = seatsField(b) ?? null; // null = no seat limit
  const event = check(await db.from('app_events').insert({
    ...row, vendor_id: req.vendor.id, is_active: row.is_active ?? true, total_seats: seats, available_seats: seats,
  }).select(`*, ${CATEGORY}`).single());
  res.status(201).json({ success: true, event });
}));

router.patch('/events/:id', handle(async (req, res) => {
  const current = await owned('app_events', req.params.id, req.vendor.id, 'Event');
  const b = req.body || {};
  const patch = await readEvent(b, false, req.vendor, current);
  const seats = seatsField(b);
  if (!Object.keys(patch).length && seats === undefined) fail(400, 'Nothing to update.');
  if (seats !== undefined) {
    const { data: status, error } = await db.rpc('app_vendor_set_event_seats', { p_event_id: current.id, p_total: seats });
    check({ error });
    if (status === 'SOLD_MORE') fail(409, 'More tickets are already sold than this seat count.');
  }
  if (Object.keys(patch).length) check(await db.from('app_events').update(patch).eq('id', current.id));
  const event = check(await db.from('app_events').select(`*, ${CATEGORY}`).eq('id', current.id).single());
  res.json({ success: true, event });
}));

router.delete('/events/:id', handle(async (req, res) => {
  await owned('app_events', req.params.id, req.vendor.id, 'Event');
  check(await db.from('app_events').update({ is_active: false }).eq('id', req.params.id));
  res.json({ success: true });
}));

export default router;
