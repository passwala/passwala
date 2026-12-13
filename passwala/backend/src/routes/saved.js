// Saved shops, products, services and events.
import express from 'express';
import { db } from '../config/supabase.js';
import { check, fail, handle } from '../lib/http.js';
import {
  cleanText, isUuid, money, newReference, paging, requireUuid, searchTerm, TARGET_TABLES,
} from '../lib/validate.js';
import { requireUser } from '../middleware/auth.js';

const router = express.Router();
router.get('/saved', requireUser, handle(async (req, res) => {
  const rows = check(await db.from('app_saved_items').select('*').eq('user_id', req.user.id)
    .order('created_at', { ascending: false }));
  const result = { shop: [], product: [], service: [], event: [] };
  await Promise.all(Object.entries(TARGET_TABLES).map(async ([type, table]) => {
    const ids = rows.filter((r) => r.item_type === type).map((r) => r.item_id);
    // Same shape as the catalog lists; a product carries its shop (the cart needs it).
    const columns = type === 'product'
      ? '*, shop:app_shops(*, category:app_categories(id, name, icon))'
      : '*, category:app_categories(id, name, icon)';
    if (ids.length) result[type] = check(await db.from(table).select(columns).in('id', ids));
  }));
  res.json({ success: true, shops: result.shop, products: result.product, services: result.service, events: result.event });
}));

router.post('/saved', requireUser, handle(async (req, res) => {
  const type = req.body?.itemType;
  const table = TARGET_TABLES[type] || fail(400, 'itemType must be shop, product, service or event.');
  const itemId = requireUuid(req.body?.itemId, 'Item');
  const exists = check(await db.from(table).select('id').eq('id', itemId).maybeSingle());
  if (!exists) fail(404, 'Item not found.');
  check(await db.from('app_saved_items').upsert(
    { user_id: req.user.id, item_type: type, item_id: itemId },
    { onConflict: 'user_id,item_type,item_id', ignoreDuplicates: true },
  ));
  res.status(201).json({ success: true });
}));

router.delete('/saved/:type/:id', requireUser, handle(async (req, res) => {
  if (!TARGET_TABLES[req.params.type]) fail(400, 'Unknown item type.');
  const itemId = requireUuid(req.params.id, 'Item');
  check(await db.from('app_saved_items').delete()
    .eq('user_id', req.user.id).eq('item_type', req.params.type).eq('item_id', itemId));
  res.json({ success: true });
}));

export default router;
