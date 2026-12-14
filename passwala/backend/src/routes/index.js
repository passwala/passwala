// All API routes, mounted at /api/app by app.js.
import express from 'express';
import { requireConfigured } from '../middleware/security.js';
import { limitWrites } from '../middleware/rateLimits.js';
import health from './health.js';
import auth from './auth.js';
import profile from './profile.js';
import catalog from './catalog.js';
import bookings from './bookings.js';
import wallet from './wallet.js';
import saved from './saved.js';
import reviews from './reviews.js';
import notifications from './notifications.js';
import support from './support.js';
import festivals from './festivals.js';

const router = express.Router();

router.use(requireConfigured);
router.use(limitWrites);

router.use(health);         // GET  /health
router.use(auth);           //      /auth/send-otp, /auth/verify-otp, /auth/logout, /auth/logout-all
router.use(profile);        //      /me, /me/addresses
router.use(catalog);        // GET  /categories, /shops, /products, /services, /events, /search
router.use(bookings);       //      /bookings
router.use(wallet);         // GET  /wallet
router.use(saved);          //      /saved
router.use(reviews);        //      /reviews
router.use(notifications);  //      /notifications
router.use(support);        //      /support/tickets
router.use(festivals);      // GET  /festivals/today

export default router;
