// Photo upload for shops, products, services and events.
// POST /uploads  { "image": "<base64>", "contentType": "image/jpeg" }  → { url }
// With DATABASE_URL the photo is kept in PostgreSQL (table app_media) and
// served from GET /media/:id. Otherwise it goes to a public Supabase Storage
// bucket (MEDIA_BUCKET, default "vendor-media") under the vendor's folder.
import crypto from 'crypto';
import express from 'express';
import { db } from '../config/supabase.js';
import { env } from '../config/env.js';
import { fail, handle } from '../lib/http.js';
import { requireVendor } from '../middleware/auth.js';

export const MAX_IMAGE_BYTES = 2 * 1024 * 1024; // 2 MB
const TYPES = { 'image/jpeg': 'jpg', 'image/png': 'png', 'image/webp': 'webp' };

/** Real type from the file's first bytes (never trust the name or header alone). */
function sniff(buf) {
  if (buf.length > 3 && buf[0] === 0xff && buf[1] === 0xd8 && buf[2] === 0xff) return 'image/jpeg';
  if (buf.length > 8 && buf.subarray(0, 8).equals(Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]))) return 'image/png';
  if (buf.length > 12 && buf.toString('ascii', 0, 4) === 'RIFF' && buf.toString('ascii', 8, 12) === 'WEBP') return 'image/webp';
  return null;
}

let bucketReady = false;
async function ensureBucket() {
  if (bucketReady) return;
  const { error } = await db.storage.createBucket(env.mediaBucket, {
    public: true,
    fileSizeLimit: MAX_IMAGE_BYTES,
    allowedMimeTypes: Object.keys(TYPES),
  });
  if (error && !/already exists|duplicate/i.test(error.message || '') && error.statusCode !== '409' && error.status !== 409) {
    throw error;
  }
  bucketReady = true;
}

const router = express.Router();
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** True when `url` is a photo this vendor uploaded (either storage kind). */
export async function isOwnPhotoUrl(url, vendorId) {
  if (env.databaseUrl) {
    const m = /\/api\/vendor\/media\/([0-9a-f-]{36})$/i.exec(url);
    if (!m) return false;
    const r = await db.pool.query('select 1 from app_media where id = $1 and vendor_id = $2', [m[1], vendorId]);
    return r.rowCount > 0;
  }
  return url.startsWith(`${env.supabaseUrl}/storage/v1/object/public/${env.mediaBucket}/${vendorId}/`);
}

// Public: the customer app and the web show these photos.
router.get('/media/:id', handle(async (req, res) => {
  if (!env.databaseUrl || !UUID.test(req.params.id)) fail(404, 'Photo not found.');
  const r = await db.pool.query('select content_type, data from app_media where id = $1', [req.params.id]);
  if (!r.rowCount) fail(404, 'Photo not found.');
  res.set({
    'Content-Type': r.rows[0].content_type,
    'Cache-Control': 'public, max-age=31536000, immutable',
    'Cross-Origin-Resource-Policy': 'cross-origin',
    'X-Content-Type-Options': 'nosniff',
  });
  res.send(r.rows[0].data);
}));

// Photos are larger than normal requests, so this route reads its own body.
router.post('/uploads', express.json({ limit: '3mb' }), requireVendor, handle(async (req, res) => {
  const raw = typeof req.body?.image === 'string' ? req.body.image : '';
  const base64 = raw.replace(/^data:[^;]+;base64,/, '');
  if (!base64) fail(400, 'Choose a photo to upload.');
  if (!/^[A-Za-z0-9+/=\s]+$/.test(base64)) fail(400, 'Photo data is not valid.');
  const buf = Buffer.from(base64, 'base64');
  if (!buf.length) fail(400, 'Photo data is not valid.');
  if (buf.length > MAX_IMAGE_BYTES) fail(413, 'Photo is too large. Please use one under 2 MB.');
  const type = sniff(buf);
  if (!type) fail(400, 'Only JPG, PNG or WebP photos can be uploaded.');

  if (env.databaseUrl) {
    try {
      const r = await db.pool.query(
        'insert into app_media (vendor_id, content_type, data) values ($1, $2, $3) returning id',
        [req.vendor.id, type, buf],
      );
      const base = (env.publicBaseUrl || `${req.protocol}://${req.get('host')}`).replace(/\/$/, '');
      const id = r.rows[0].id;
      return res.status(201).json({ success: true, url: `${base}/api/vendor/media/${id}`, path: id });
    } catch (err) {
      console.error('vendor photo save failed:', err?.message || err);
      fail(502, 'Could not upload the photo right now. Please try again.');
    }
  }

  const path = `${req.vendor.id}/${crypto.randomUUID()}.${TYPES[type]}`;
  try {
    await ensureBucket();
    const { error } = await db.storage.from(env.mediaBucket).upload(path, buf, {
      contentType: type, upsert: false, cacheControl: '31536000',
    });
    if (error) throw error;
  } catch (err) {
    console.error('vendor photo upload failed:', err?.message || err);
    fail(502, 'Could not upload the photo right now. Please try again.');
  }
  const { data } = db.storage.from(env.mediaBucket).getPublicUrl(path);
  res.status(201).json({ success: true, url: data.publicUrl, path });
}));

export default router;
