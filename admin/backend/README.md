# Passwala Admin

The admin panel for Passwala: a website (works on phone and computer) plus
its API at `/api/admin`. It uses the same Supabase database as the customer
app (`passwala/backend`) and the vendor app (`vendor/backend`).

## What it does

- Dashboard: today's earnings and bookings, 14-day chart, open requests, new businesses
- Bookings: search, filter, confirm / complete / cancel (wallet refund and event seats handled)
- Customers: details, bookings, wallet, block / unblock, send a message
- Businesses: details, address, GST, listings, suspend (optionally hide listings) / activate
- Shops, products, services, events: search, show / hide, in stock / out of stock
- Support requests: reply and resolve (the customer gets a notification)
- Reviews: delete spam; categories: add / edit / hide; message all customers
- Team: owner adds staff admins; every change is recorded in the activity log

## Set up

1. Run `database/admin_database.sql` (repo root) in your PostgreSQL (after the customer
   and vendor schemas). Safe to run again.
2. Render → New Web Service, root directory `admin/backend`,
   build `npm ci --omit=dev`, start `npm start`, health check `/api/admin/health`.
3. Environment: `SUPABASE_URL`, `SUPABASE_SECRET_KEY` (same as the other
   servers), a new `JWT_SECRET` (32+ characters), `ADMIN_EMAIL` and
   `ADMIN_PASSWORD` (8+ characters with a letter and a number),
   `NODE_ENV=production`.
4. Open the service URL and log in with `ADMIN_EMAIL` / `ADMIN_PASSWORD`. The
   first login creates the owner account. Change the password from
   *My account* and add staff from *Team & activity*.

## Test

    POSTGREST_BIN=C:/path/to/postgrest.exe npm test

Runs the admin, customer and vendor servers on a local Postgres + PostgREST
and checks that admin actions reach both apps. `SERVE=1` keeps them running
with sample data (login `owner@passwala.test` / `Owner-pass-2026`).