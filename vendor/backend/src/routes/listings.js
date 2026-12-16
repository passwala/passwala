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
    event_type: ifSent(b, 'eventType', eventType),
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

const EVENT_TYPES = ['single', 'multi_day', 'tour'];
function eventType(v) {
  if (!EVENT_TYPES.includes(v)) fail(400, 'Event type must be single, multi_day or tour.');
  return v;
}

const MAX_TICKETS = 10;
const MAX_DATES = 60;

router.get('/events', handle(async (req, res) => {
  const rows = check(await db.from('app_events').select(`*, ${CATEGORY}`).eq('vendor_id', req.vendor.id)
    .order('starts_at', { ascending: false }));
  const ids = rows.map((r) => r.id);
  const tickets = ids.length ? check(await db.from('app_event_tickets').select('*').in('event_id', ids).eq('is_active', true).order('sort_order')) : [];
  const dates = ids.length ? check(await db.from('app_event_dates').select('*').in('event_id', ids).order('starts_at')) : [];
  res.json({
    success: true,
    events: rows.map((e) => ({
      ...e,
      tickets: tickets.filter((t) => t.event_id === e.id),
      dates: dates.filter((d) => d.event_id === e.id),
    })),
  });
}));

// Replaces the ticket types of an event. Each one has its own price and seats.
// Rows with an id are updated; rows left out are switched off (not deleted), so
// old bookings keep their ticket name. Seats already sold stay sold.
router.put('/events/:id/tickets', handle(async (req, res) => {
  const event = await owned('app_events', req.params.id, req.vendor.id, 'Event');
  const list = req.body?.tickets;
  if (!Array.isArray(list) || list.length < 1 || list.length > MAX_TICKETS) {
    fail(400, `Add between 1 and ${MAX_TICKETS} ticket types.`);
  }
  const existing = check(await db.from('app_event_tickets').select('*').eq('event_id', event.id));
  const byId = new Map(existing.map((t) => [t.id, t]));
  const seen = new Set();
  const rows = list.map((raw, i) => {
    const name = text(raw?.name, 'Ticket name', { min: 1, max: 60, required: true });
    if (seen.has(name.toLowerCase())) fail(400, `Two ticket types are named "${name}".`);
    seen.add(name.toLowerCase());
    const id = raw.id == null ? null : requireUuid(raw.id, 'Ticket');
    if (id && !byId.has(id)) fail(400, 'Ticket type not found for this event.');
    const totalSeats = raw.totalSeats === null || raw.totalSeats === '' || raw.totalSeats === undefined
      ? null : int(raw.totalSeats, `Seats for ${name}`, { min: 0, max: 100_000 });
    return {
      id, name,
      price: price(raw.price, `Price for ${name}`, { required: true }),
      total_seats: totalSeats,
      sort_order: i,
    };
  });

  for (const row of rows) {
    const old = row.id ? byId.get(row.id) : null;
    let available = row.total_seats;
    if (row.total_seats !== null) {
      // Seats sold so far = old total - old available (0 when nothing was tracked).
      const sold = old && old.total_seats !== null && old.available_seats !== null ? old.total_seats - old.available_seats : 0;
      if (sold > row.total_seats) fail(409, `${row.name}: more tickets are already sold than ${row.total_seats} seats.`);
      available = row.total_seats - sold;
    }
    const data = { name: row.name, price: row.price, total_seats: row.total_seats, available_seats: available, sort_order: row.sort_order, is_active: true };
    if (old) check(await db.from('app_event_tickets').update(data).eq('id', old.id));
    else check(await db.from('app_event_tickets').insert({ ...data, event_id: event.id }));
  }
  const keptIds = new Set(rows.map((r) => r.id).filter(Boolean));
  for (const t of existing) {
    if (!keptIds.has(t.id)) check(await db.from('app_event_tickets').update({ is_active: false }).eq('id', t.id));
  }

  // The event's "from" price is the cheapest ticket.
  const cheapest = Math.min(...rows.map((r) => r.price));
  check(await db.from('app_events').update({ price: cheapest }).eq('id', event.id));

  const saved = check(await db.from('app_event_tickets').select('*').eq('event_id', event.id).order('sort_order'));
  res.json({ success: true, tickets: saved });
}));

// Replaces the dates of a multi-day or tour event. Dates with bookings cannot
// be removed, so old bookings keep their date.
router.put('/events/:id/dates', handle(async (req, res) => {
  const event = await owned('app_events', req.params.id, req.vendor.id, 'Event');
  const list = req.body?.dates;
  if (!Array.isArray(list) || list.length > MAX_DATES) {
    fail(400, `Add up to ${MAX_DATES} dates.`);
  }
  const existing = check(await db.from('app_event_dates').select('*').eq('event_id', event.id));
  const byId = new Map(existing.map((d) => [d.id, d]));
  const rows = list.map((raw, i) => {
    const startsAt = dateTime(raw?.startsAt, 'Date and time', { required: true });
    const endsAt = dateTime(raw.endsAt, 'End time');
    if (endsAt && new Date(endsAt) <= new Date(startsAt)) fail(400, 'End time must be after the start time.');
    if (new Date(startsAt).getTime() < Date.now() + 60 * 60 * 1000) fail(400, 'Each date must be at least 1 hour from now.');
    const id = raw.id == null ? null : requireUuid(raw.id, 'Date');
    if (id && !byId.has(id)) fail(400, 'Date not found for this event.');
    return {
      id,
      starts_at: startsAt,
      ends_at: endsAt,
      venue: text(raw.venue, 'Venue', { min: 2, max: 200 }),
      city: text(raw.city, 'City', { min: 2, max: 60 }),
      sort_order: i,
    };
  });
  rows.sort((a, b) => new Date(a.starts_at) - new Date(b.starts_at));

  const keptIds = new Set(rows.map((r) => r.id).filter(Boolean));
  for (const d of existing) {
    if (keptIds.has(d.id)) continue;
    const { count, error } = await db.from('app_bookings').select('id', { count: 'exact', head: true }).eq('event_date_id', d.id);
    check({ data: null, error });
    if (count) fail(409, 'A date that already has bookings cannot be removed.');
    check(await db.from('app_event_dates').delete().eq('id', d.id));
  }
  for (const row of rows) {
    const { id, ...data } = row;
    if (id) check(await db.from('app_event_dates').update(data).eq('id', id));
    else check(await db.from('app_event_dates').insert({ ...data, event_id: event.id }));
  }

  // The event's own start/end show the first and last date in lists.
  if (rows.length) {
    const last = rows[rows.length - 1];
    check(await db.from('app_events').update({
      starts_at: rows[0].starts_at,
      ends_at: last.ends_at ?? last.starts_at,
      venue: rows[0].venue ?? event.venue,
      city: rows[0].city ?? event.city,
    }).eq('id', event.id));
  }

  const saved = check(await db.from('app_event_dates').select('*').eq('event_id', event.id).order('starts_at'));
  res.json({ success: true, dates: saved });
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
