// Numbers and lists for the admin home page.
import express from 'express';
import { db } from '../config/supabase.js';
import { check, handle } from '../lib/http.js';
import { countOf, startOfIndianDay } from '../lib/query.js';
import { AUTO_APPROVE_MINUTES } from '../lib/approval.js';

const router = express.Router();

const BOOKING_LIST = 'id, reference, kind, status, total, payment_method, payment_status, created_at, '
  + 'customer:app_users(full_name, phone), shop:app_shops(name), service:app_services(name), event:app_events(title)';

router.get('/dashboard', handle(async (req, res) => {
  const today = startOfIndianDay();
  const since = startOfIndianDay(13); // 14 days incl. today
  const now = new Date().toISOString();

  const [
    users, usersToday, blockedUsers, vendors, suspendedVendors, shops, products,
    services, upcomingEvents, bookings, bookingsToday, openOrders, openTickets,
  ] = await Promise.all([
    countOf('app_users'),
    countOf('app_users', (q) => q.gte('created_at', today)),
    countOf('app_users', (q) => q.eq('is_active', false)),
    countOf('app_vendors'),
    countOf('app_vendors', (q) => q.eq('status', 'suspended')),
    countOf('app_shops', (q) => q.eq('is_active', true)),
    countOf('app_products'),
    countOf('app_services', (q) => q.eq('is_active', true)),
    countOf('app_events', (q) => q.eq('is_active', true).gte('starts_at', now)),
    countOf('app_bookings'),
    countOf('app_bookings', (q) => q.gte('created_at', today)),
    countOf('app_bookings', (q) => q.in('status', ['pending', 'confirmed', 'in_progress'])),
    countOf('app_support_tickets', (q) => q.neq('status', 'resolved')),
  ]);

  // Businesses that sent their profile and wait for approval (0 before the
  // approval columns exist).
  const cutoff = new Date(Date.now() - AUTO_APPROVE_MINUTES * 60 * 1000).toISOString();
  const waitingVendors = await countOf('app_vendors', (q) => q.is('approved_at', null).gt('submitted_at', cutoff)).catch(() => 0);

  const waitingPayments = await countOf('app_payments', (q) => q.eq('connector', 'upi').eq('status', 'processing')).catch(() => 0);

  const waitingPayouts = await countOf('app_vendor_payouts', (q) => q.eq('status', 'requested')).catch(() => 0);

  // Daily bookings and earnings (not cancelled) for the last 14 days.
  const recent = check(await db.from('app_bookings').select('created_at, total, status')
    .gte('created_at', since).limit(5000));
  const days = [];
  for (let i = 13; i >= 0; i--) {
    const start = new Date(startOfIndianDay(i));
    const ist = new Date(start.getTime() + 5.5 * 3600 * 1000);
    days.push({ date: ist.toISOString().slice(0, 10), start: start.getTime(), bookings: 0, amount: 0 });
  }
  for (const b of recent) {
    if (b.status === 'cancelled') continue;
    const t = new Date(b.created_at).getTime();
    const day = [...days].reverse().find((d) => t >= d.start);
    if (day) { day.bookings += 1; day.amount += Number(b.total) || 0; }
  }
  const series = days.map(({ date, bookings: n, amount }) => ({ date, bookings: n, amount: Math.round(amount * 100) / 100 }));
  const amountToday = series.at(-1).amount;
  const amount14 = Math.round(series.reduce((s, d) => s + d.amount, 0) * 100) / 100;

  const [latestBookings, latestVendors, latestTickets] = await Promise.all([
    db.from('app_bookings').select(BOOKING_LIST).order('created_at', { ascending: false }).limit(8),
    db.from('app_vendors').select('id, business_name, full_name, vendor_type, city, status, created_at')
      .order('created_at', { ascending: false }).limit(5),
    db.from('app_support_tickets').select('id, reference, subject, status, created_at, user:app_users(full_name, phone)')
      .neq('status', 'resolved').order('created_at', { ascending: false }).limit(5),
  ]);

  res.json({
    success: true,
    dashboard: {
      users, usersToday, blockedUsers, vendors, suspendedVendors, waitingVendors, waitingPayments, waitingPayouts, shops, products, services,
      upcomingEvents, bookings, bookingsToday, openOrders, openTickets, amountToday, amount14,
      series,
      latestBookings: check(latestBookings),
      latestVendors: check(latestVendors),
      latestTickets: check(latestTickets),
    },
  });
}));

export default router;
