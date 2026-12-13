// Photo upload for shops, products, services and events.
// POST /uploads  { "image": "<base64>", "contentType": "image/jpeg" }  → { url }
// The photo goes to a public Supabase Storage bucket (MEDIA_BUCKET, default
// "vendor-media") under the vendor's own folder; the bucket is made on first use.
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
