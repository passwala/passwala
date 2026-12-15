// Builds the Express app (no listening here, so tests can reuse it).
import './config/env.js';
import express from 'express';
import { securityHeaders } from './middleware/security.js';
import { errorHandler, notFound } from './middleware/errors.js';
import api from './routes/index.js';
import pages from './routes/pages.js';

export function createApp() {
  const app = express();
  app.disable('x-powered-by');
  // Behind one proxy (Render), so the real client IP is used for rate limits.
  app.set('trust proxy', 1);

  app.use(securityHeaders);
  // Photo uploads read their own, larger body (routes/uploads.js).
  app.use((req, res, next) => (req.path === '/api/vendor/uploads' ? next() : express.json({ limit: '100kb' })(req, res, next)));

  app.get('/', (req, res) => res.json({ name: 'Passwala Business API', status: 'online' }));
  app.use('/api/vendor', api);

  app.use(pages); // /privacy, /terms, /delete-account (Play Store links)
  app.use(notFound);
  app.use(errorHandler);
  return app;
}
