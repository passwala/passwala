# Passwala App API

This is the backend for the Passwala Android app. It is a separate Node.js +
Express server with its own Supabase database, and it does not touch the
Passwala web app or its server.

## Folder structure

```
backend/
├── database/
│   (database files live in ../../database: main_database.sql, vendor_database.sql, admin_database.sql)
├── src/
│   ├── server.js             # Starts the server
│   ├── app.js                # Express app: headers, JSON, routes, errors
│   ├── config/
│   │   ├── env.js            # Reads and checks .env
│   │   └── supabase.js       # Database client (secret key, server only)
│   ├── lib/
│   │   ├── http.js           # HttpError, fail(), handle(), check()
│   │   ├── validate.js       # Phone, text, UUID, paging, references
│   │   ├── token.js          # Login tokens (JWT) and OTP hashing
│   │   └── users.js          # User fields the app may see
│   ├── middleware/
│   │   ├── security.js       # Safe headers, "not configured" guard
│   │   ├── rateLimits.js     # Per-IP limits
│   │   ├── auth.js           # requireUser: checks token and session
│   │   └── errors.js         # 404 and error answers
│   ├── services/
│   │   ├── whatsapp.js       # Sends the OTP (provider chosen in .env)
│   │   └── notify.js         # In-app notifications
│   └── routes/
│       ├── index.js          # Mounts everything at /api/app
│       ├── health.js         # GET /health
│       ├── auth.js           # OTP login, logout
│       ├── profile.js        # /me, /me/addresses
│       ├── catalog.js        # shops, products, services, events, search
│       ├── bookings.js       # orders, appointments, tickets, cancel
│       ├── wallet.js         # balance and history
│       ├── saved.js          # saved items
│       ├── reviews.js        # ratings and reviews
│       ├── notifications.js
│       └── support.js        # support tickets
├── test/
│   └── e2e.mjs               # 66 end-to-end tests on real Postgres + PostgREST
├── .env.example              # All settings, with notes
└── package.json
```

## Setup

1. **Database.** In the APK Supabase project, open **SQL Editor → New query**.
   Paste all of `../database/main_database.sql` (then `vendor_database.sql`, then `admin_database.sql`; one PostgreSQL database for all three servers) and press **Run**. It is safe to run again.
   Every table and function name starts with `app_` (`app_users`,
   `app_shops`, ...), so existing tables with plain names are not touched.
2. **Settings.** Fill in `.env`. `JWT_SECRET` is already filled in.
   ```
   SUPABASE_URL=https://<project-id>.supabase.co      # Project Settings → API
   SUPABASE_SECRET_KEY=sb_secret_...                  # Project Settings → API Keys
   ```
   Do not use the `sb_publishable_...` key here: the database blocks it on purpose.
3. **Install and run.**
   ```
   cd backend
   npm install
   npm run dev
   ```
   Check that it works at `http://localhost:5050/api/app/health`.

## WhatsApp OTP

Set `WHATSAPP_PROVIDER` in `.env`. The choices are fast2sms, 2factor, ultramsg,
twilio, evolution or n8n, and each one has its own keys, listed in `.env.example`.

With `mock`, no message is sent and the OTP is printed in the server log. Use it
only for local testing.

## Online (Render)

The code is in https://github.com/passwala/passwala (branch `main`).
The Render settings are in `render.yaml` at the top of the repository.

1. In Render, choose **New → Blueprint** and pick the `passwala/passwala`
   repository (branch `main`).
2. Render asks for the secret values: `SUPABASE_URL`, `SUPABASE_SECRET_KEY`,
   `WHATSAPP_PROVIDER` (set it to `evolution`) and the 3 `EVOLUTION_...`
   settings. Copy them from your local `.env`. Render makes `JWT_SECRET` itself.
3. The URL will be `https://passwala-app-api.onrender.com`. That is the app's
   default. If Render gives a different name, change `productionBaseUrl` in
   `lib/constants/app_constants.dart`.

## Testing the app against your PC

Your phone and PC must be on the same WiFi. Find the PC's IP with `ipconfig`, then:

```
flutter build apk --release --dart-define=API_BASE_URL=http://<PC-IP>:5050
```

Only builds made with an `http://` address allow plain http. The normal release
build uses https only.

## Tests

```
POSTGREST_BIN=C:/path/to/postgrest.exe npm test
```

Download PostgREST from https://github.com/PostgREST/postgrest/releases.
Postgres starts by itself.

## Endpoints (all under `/api/app`)

Endpoints marked 🔒 need the header `Authorization: Bearer <token>`.

| Method | Path | |
|---|---|---|
| GET | `/health` | |
| POST | `/auth/send-otp` `{phone}` | |
| POST | `/auth/verify-otp` `{phone, otp, fullName?}` | Returns a token and the user |
| POST | `/auth/logout`, `/auth/logout-all` | 🔒 |
| GET/PATCH | `/me` | 🔒 |
| DELETE | `/me` `{confirm:"DELETE"}` | 🔒 |
| GET/POST | `/me/addresses` | 🔒 |
| PATCH/DELETE | `/me/addresses/:id` | 🔒 |
| GET | `/categories`, `/shops`, `/shops/:id`, `/products/:id`, `/services`, `/services/:id`, `/events`, `/events/:id`, `/search?q=` | |
| POST | `/bookings` | 🔒 `kind`: `shop_order`, `service` or `event` |
| GET | `/bookings`, `/bookings/:id` | 🔒 |
| POST | `/bookings/:id/cancel` | 🔒 |
| GET | `/wallet` | 🔒 |
| GET/POST | `/saved` | 🔒 |
| DELETE | `/saved/:type/:id` | 🔒 |
| GET | `/reviews` | |
| POST | `/reviews` | 🔒 |
| GET | `/notifications` | 🔒 |
| POST | `/notifications/read-all`, `/notifications/:id/read` | 🔒 |
| GET/POST | `/support/tickets` | 🔒 |

## Security

- **Database.** RLS is on for every table, and the public roles have no rights,
  so only this server's secret key can read or write.
- **OTP.** Only a hash is stored. A phone gets 1 OTP a minute and 5 an hour, and
  5 wrong tries lock it for 30 minutes. These checks run inside locked SQL
  functions.
- **Network.** Each IP can send 10 OTPs and try 30 logins per 15 minutes, and
  make 60 writes a minute.
- **Login.** Each device has its own session with a token that lasts 30 days.
  Logging out ends that session on the server at once.
- **Data.** Prices come from the database, and seats and wallet changes are
  atomic. Every query is limited to the logged-in user's own data.
- **Answers.** Responses use no-store, nosniff and DENY framing headers, and
  error messages never include database details.

## Passwala Pay (wallet top-up and send money)

Built like Hyperswitch's idea of a payment switch: routes call `src/payments/`, which picks a connector (`connectors/razorpay.js`, `connectors/sandbox.js`). A new gateway = one new file there.

- `POST /api/app/wallet/topup` `{amount}` + header `Idempotency-Key` → payment with a hosted pay page (`redirect_url`)
- `GET /api/app/payments/:id` — status; also asks the gateway, so the wallet is credited even if the webhook is late
- `POST /api/app/payments/webhook/razorpay` — signed webhook (HMAC-SHA256 of the raw body)
- `GET /api/app/wallet/lookup?phone=` and `POST /api/app/wallet/transfer` — send money to another Passwala user
- Crediting is one database function (`app_payment_settle`) that only ever credits once.
- Without `RAZORPAY_KEY_ID/SECRET`, add money is switched off (the app hides it). `PAYMENTS_SANDBOX=true` gives a fake gateway for local tests only; it is ignored in production.
- Payments, refunds and wallet are part of `database/main_database.sql`. Run it before deploying.

### Own UPI payments (no gateway)
Set `PASSWALA_UPI_ID`. Add Money opens the customer's UPI app (`upi://pay`), the customer sends the 12 digit UTR (`POST /payments/:id/utr`), and an admin approves it in the admin panel under **Wallet payments** after checking the bank. Run `2026-12-18_upi_payments.sql` too. Own UPI takes priority over Razorpay when `PASSWALA_UPI_ID` is set.

### Auto-match (no admin needed)
Each UPI payment gets its own paise (e.g. ₹200.37). Set `BANK_FEED_KEY`, then on the phone that gets your bank SMS install an SMS-forwarder app (MacroDroid, Tasker, "SMS Forwarder"...) that, for every SMS from the bank, sends `POST https://<api>/api/app/payments/bank-feed` with header `X-Feed-Key: <BANK_FEED_KEY>` and JSON `{"text": "<the SMS>"}`. A credit with the exact amount of one open payment adds the money at once; anything else is stored in `app_bank_credits` and the admin can still approve by hand. Run `2026-12-18_bank_feed.sql`.
