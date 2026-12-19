# Passwala Business API (vendor backend)

Backend for the vendor app. It uses the **same Supabase project as the
Passwala customer app**, and writes shops, products, services and events into
the same tables the customer app reads, so a vendor's listings show up in the
customer app at once, and customer bookings show up here as orders.

## Set up

1. **Database** (once): Supabase → SQL Editor → New query → paste
   `database/vendor_schema.sql` → Run. The customer schema
   (`passwala/backend/database/schema.sql`) must already be there.
   Safe to run again.
2. **Settings:** copy `.env.example` to `.env` and fill it in. Use the same
   `SUPABASE_URL`, `SUPABASE_SECRET_KEY` and WhatsApp provider keys as the
   customer API, and a new `JWT_SECRET` (`npm run secret`).
3. `npm install`, then `npm run dev`. Health: http://localhost:5060/api/vendor/health

On Render it is the `passwala-vendor-api` service in the root `render.yaml`.

## Login

| What | How |
|---|---|
| WhatsApp OTP | same providers as the customer API (`WHATSAPP_PROVIDER`) |
| Email OTP | `EMAIL_CODES_VIA=supabase`: Supabase Auth mails the code with the Gmail SMTP set in Supabase (works on Render free) |
| Email + password | after the email is verified and a password is set |

## API (all under `/api/vendor`, JSON, `Authorization: Bearer <token>` after login)

| Method | Path | What |
|---|---|---|
| GET | `/health` | server + database check |
| POST | `/auth/send-otp` | `{phone, purpose: "login" \| "register", registration?}` |
| POST | `/auth/verify-otp` | `{phone, otp}` to log in, or `{phone, otp, registration}` to create the account |
| POST | `/auth/login-email` | `{email, password}` |
| POST | `/auth/logout`, `/auth/logout-all` | |
| GET/PATCH | `/me` | account details (name, business name, type, email, GST, licence) |
| POST | `/me/password` | `{password}` |
| POST | `/me/email/send-code`, `/me/email/verify` | email OTP `{code}` |
| POST | `/uploads` | `{image: base64}` JPG/PNG/WebP up to 2 MB → `{url}` |
| GET | `/categories?kind=shop\|service\|event` | |
| GET/POST | `/shops` | own shops / add a shop |
| GET/PATCH/DELETE | `/shops/:id` | DELETE closes it (hidden from customers) |
| GET/POST | `/shops/:id/products` | |
| PATCH/DELETE | `/products/:id` | |
| GET/POST, PATCH/DELETE `/:id` | `/services`, `/events` | `totalSeats` on events keeps sold seats |
| GET | `/orders?status=new\|active\|past&kind=` | bookings on the vendor's listings |
| GET | `/orders/:id` | |
| PATCH | `/orders/:id/status` | `{status: confirmed \| in_progress \| completed \| cancelled, reason?}`; customer is notified, wallet refunded and seats released on cancel |
| GET | `/dashboard` | orders and earnings today, active orders, counts |

`registration` = `{fullName, businessName, vendorType: "shop"|"service"|"event", email?, gstNumber?, licenceNumber?, aadhaarNumber, acceptedTerms: true}`.
Aadhaar (Verhoeff check), GST (state code + check character), licence and
mobile are checked the same way as in the app. Only the last 4 Aadhaar digits
are stored.

## Test

`POSTGREST_BIN=<path to postgrest.exe> npm test` runs the vendor API **and**
the customer API on one real Postgres + PostgREST and checks the whole path:
sign-up, login, email OTP, listings showing in the customer app, orders,
status changes, refunds, seats and photo uploads.

## Earnings & withdrawals (Passwala Pay, vendor side)
- A wallet-paid order / booking / ticket is added to the business balance when it is marked **completed** (database trigger in `migrations/2026-12-19_vendor_wallet.sql`, once per booking). Cash orders are not counted (the vendor already holds the cash).
- `GET /api/vendor/wallet` (balance, history, withdrawals), `POST /api/vendor/wallet/payout` `{amount, upiId}` (min ₹100, up to 3 waiting). The amount leaves the balance at once.
- The admin sends the money from their bank app and marks it paid in the admin panel under **Vendor payouts** (UTR needed), or rejects it and the balance returns.
- No platform commission is taken (none was set). Run the migration in Supabase before deploying.

## Several businesses under one login
- Run `database/migrations/2026-12-19_multi_business.sql` in Supabase first. It adds `app_vendors.owner_id` and makes the mobile number / email unique among owner accounts only.
- `GET /api/vendor/accounts` (the owner's businesses), `POST /api/vendor/accounts` (add one: type, name, address; name, mobile, email and ID come from the first account), `POST /api/vendor/accounts/:id/switch` (login token for that business). Up to 5; the first business must be approved before adding another.
- Each extra business is its own `app_vendors` row with its own shop / services / events and its own approval: an admin approves it, or it opens by itself 30 minutes after it is submitted (same rule as the first one).
