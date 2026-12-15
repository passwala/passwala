import { HttpError } from '../lib/http.js';

export function notFound(req, res) {
  res.status(404).json({ success: false, error: 'Not found' });
}

// Express needs all 4 arguments to treat this as the error handler.
// eslint-disable-next-line no-unused-vars
export function errorHandler(err, req, res, next) {
  if (err instanceof HttpError && err.status < 500) {
    return res.status(err.status).json({ success: false, error: err.message, ...(err.code ? { code: err.code } : {}), ...(err.extra || {}) });
  }
  // fail(502/503, '...') carries a message written for the user (for example
  // "Could not send the email"); only plain 500s hide their details.
  if (err instanceof HttpError && err.status > 500 && !err.cause) {
    console.error('API error:', req.method, req.originalUrl, err.status, err.message);
    return res.status(err.status).json({ success: false, error: err.message });
  }
  if (err?.type === 'entity.parse.failed') {
    return res.status(400).json({ success: false, error: 'Invalid JSON body.' });
  }
  if (err?.type === 'entity.too.large') {
    return res.status(413).json({ success: false, error: 'Request is too large.' });
  }
  // Database and other details stay in the server log only.
  console.error('API error:', req.method, req.originalUrl, err?.cause?.message || err?.message);
  res.status(500).json({ success: false, error: 'Something went wrong. Please try again.' });
}
