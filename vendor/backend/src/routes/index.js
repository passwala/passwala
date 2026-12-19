// All vendor API routes, mounted at /api/vendor by app.js.
import express from 'express';
import { requireConfigured } from '../middleware/security.js';
import { limitWrites } from '../middleware/rateLimits.js';
import health from './health.js';
import auth from './auth.js';
import profile from './profile.js';
import uploads from './uploads.js';
import listings from './listings.js';
import orders from './orders.js';
import tickets from './tickets.js';
import team from './team.js';
import wallet from './wallet.js';
import accounts from './accounts.js';

const router = express.Router();

router.use(requireConfigured);
router.use(limitWrites);

router.use(health);    // GET  /health
router.use(auth);      //      /auth/send-otp, /auth/verify-otp, /auth/login-email, /auth/logout(-all)
router.use(profile);   //      /me, /me/password, /me/email/send-code, /me/email/verify
router.use(uploads);   // POST /uploads (photo → link)
router.use(listings);  //      /categories, /shops, /shops/:id/products, /products/:id, /services, /events
router.use(orders);    //      /orders, /orders/:id/status, /dashboard
router.use(accounts);  //      /accounts (several businesses, switch)
router.use(wallet);    //      /wallet (earnings, withdraw to UPI)
router.use(team);      //      /team (list, add, change role, remove)
router.use(tickets);   // POST /tickets/lookup, /tickets/check-in (event entry by QR)

export default router;
