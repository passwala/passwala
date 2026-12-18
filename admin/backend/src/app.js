// Builds the Express app (no listening here, so tests can reuse it).
import './config/env.js';
import path from 'path';
import { fileURLToPath } from 'url';
import express from 'express';
import { apiHeaders, pageHeaders } from './middleware/security.js';
import { errorHandler, notFound } from './middleware/errors.js';
import api from './routes/index.js';
import approveLink from './routes/approve-link.js';

const PUBLIC = path.join(path.dirname(fileURLToPath(import.meta.url)), '..', 'public');

export function createApp() {
  const app = express();
  app.disable('x-powered-by');
  // Behind one proxy (Render), so the real client IP is used for rate limits.
  app.set('trust proxy', 1);

  app.use('/api/admin', apiHeaders, express.json({ limit: '50kb' }), api);
  // One-tap vendor approval from WhatsApp (signed link, no admin login).
  app.use(approveLink);
  app.use('/api', notFound);

  // The admin web panel (plain files, no build step).
  // no-cache: the browser keeps its copy but checks for a newer one every time,
// so a new panel version shows without a hard refresh.
app.use(pageHeaders, express.static(PUBLIC, {
  index: 'index.html',
  setHeaders: (res) => res.setHeader('Cache-Control', 'no-cache'),
}));

  app.use(notFound);
  app.use(errorHandler);
  return app;
}