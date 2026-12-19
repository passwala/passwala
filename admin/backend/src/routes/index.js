// All admin API routes, mounted at /api/admin by app.js.
import express from 'express';
import { db } from '../config/supabase.js';
import { check, handle } from '../lib/http.js';
import { requireConfigured } from '../middleware/security.js';
import { limitWrites } from '../middleware/rateLimits.js';
import { requireAdmin } from '../middleware/auth.js';
import auth from './auth.js';
import dashboard from './dashboard.js';
import people from './people.js';
import listings from './listings.js';
import bookings from './bookings.js';
import support from './support.js';
import payments from './payments.js';
import payouts from './payouts.js';
import festivals from './festivals.js';
import settings from './settings.js';

const router = express.Router();

router.use(requireConfigured);
router.use(limitWrites);

// Fails (500) until admin_database.sql has been run in your database.
router.get('/health', handle(async (req, res) => {
  check(await db.from('app_admins').select('id').limit(1));
  res.json({ success: true, status: 'ok' });
}));

router.use(auth);          // /auth/login, /auth/logout, /me, /me/password, /admins, /audit
router.use(requireAdmin);  // everything below needs a logged-in admin
router.use(dashboard);     // /dashboard
router.use(people);        // /users, /vendors
router.use(listings);      // /shops, /products, /services, /events
router.use(bookings);      // /bookings
router.use(payouts);       // /payouts (vendor withdrawals to pay)
router.use(payments);      // /payments (own UPI top-ups to approve)
router.use(support);       // /tickets, /reviews, /categories, /notifications
router.use(festivals);     // /festivals
router.use(settings);      // /settings (owner only)

export default router;