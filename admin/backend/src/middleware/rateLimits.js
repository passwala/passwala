// Per-IP limits, on top of the per-phone OTP limits kept in the database.
import { rateLimit } from 'express-rate-limit';

const limiter = (windowMinutes, limit, message) => rateLimit({
  windowMs: windowMinutes * 60 * 1000,
  limit,
  standardHeaders: true,
  legacyHeaders: false,
  handler: (req, res) => res.status(429).json({ success: false, error: message }),
});

export const otpSendLimiter = limiter(15, 10, 'Too many OTP requests from this network. Try again in 15 minutes.');
export const otpVerifyLimiter = limiter(15, 30, 'Too many login attempts from this network. Try again in 15 minutes.');
const writeLimiter = limiter(1, 60, 'Too many requests. Please slow down.');

/** Limits every request that changes data. */
export const limitWrites = (req, res, next) => (req.method === 'GET' ? next() : writeLimiter(req, res, next));
