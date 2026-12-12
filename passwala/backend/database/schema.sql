-- =====================================================================
--  Passwala App (Android APK) — database schema
--
--  For the APK's OWN Supabase project (not the web app's project).
--  How to run: Supabase Dashboard → SQL Editor → New query → paste this
--  whole file → Run. Safe to run again: it only creates what is missing.
--
--  Every table and function name starts with "app_", so this can sit in a
--  project that already has other tables (users, shops, ...) without
--  touching them.
--
--  Security: Row Level Security is ON for every table and no policies are
--  added, so the public anon key cannot read or write anything. Only the
--  Passwala server (service_role key) talks to these tables.
-- =====================================================================

create extension if not exists pgcrypto;

-- ---------------------------------------------------------------------
--  Helpers
-- ---------------------------------------------------------------------
create or replace function public.passwala_set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

-- ---------------------------------------------------------------------
--  Users & login
-- ---------------------------------------------------------------------
create table if not exists public.app_users (
  id             uuid primary key default gen_random_uuid(),
  phone          text unique,                 -- 10 digit Indian number
  email          text unique,                 -- stored lower-case
  full_name      text,
  avatar_url     text,
  wallet_balance numeric(12,2) not null default 0 check (wallet_balance >= 0),
  is_active      boolean not null default true,
  last_login_at  timestamptz,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now(),
  constraint users_has_contact check (phone is not null or email is not null)
);

-- Email + password login (password is set in the app after an OTP login).
-- Only a scrypt hash is kept. 5 wrong tries lock email login for 30 minutes.
alter table public.app_users add column if not exists password_hash text;
alter table public.app_users add column if not exists password_failed int not null default 0;
alter table public.app_users add column if not exists password_locked_until timestamptz;

-- Email verification: a 6 digit code is mailed; only its hash is kept.
alter table public.app_users add column if not exists email_verified_at timestamptz;
create table if not exists public.app_email_codes (
  user_id           uuid primary key references public.app_users(id) on delete cascade,
  email             text not null,
  code_hash         text,
  expires_at        timestamptz,
  attempts          int not null default 0,
  send_count        int not null default 0,
  window_started_at timestamptz not null default now(),
  last_sent_at      timestamptz
);

-- One OTP row per phone. The code itself is never stored, only its hash.
-- The row also keeps the send / wrong-attempt counters used for rate limits.
create table if not exists public.app_otp_codes (
  phone             text primary key,
  code_hash         text,
  expires_at        timestamptz not null default now(),
  attempts          int not null default 0,
  last_sent_at      timestamptz not null default now(),
  send_count        int not null default 0,
  window_started_at timestamptz not null default now(),
  locked_until      timestamptz
);
-- upgrades for databases created from an older version of this file
alter table public.app_otp_codes alter column code_hash drop not null;
alter table public.app_otp_codes add column if not exists send_count int not null default 0;
alter table public.app_otp_codes add column if not exists window_started_at timestamptz not null default now();
alter table public.app_otp_codes add column if not exists locked_until timestamptz;

-- One row per logged-in device. Logging out revokes the row, so a stolen or
-- old token stops working at once.
create table if not exists public.app_sessions (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid not null references public.app_users(id) on delete cascade,
  device       text,
  created_at   timestamptz not null default now(),
  last_seen_at timestamptz not null default now(),
  expires_at   timestamptz not null,
  revoked_at   timestamptz
);
create index if not exists app_sessions_user_idx on public.app_sessions(user_id);

create table if not exists public.app_addresses (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null references public.app_users(id) on delete cascade,
  label         text not null default 'Home' check (label in ('Home', 'Work', 'Other')),
  full_name     text,
  mobile_number text,
  house_flat    text,
  street_area   text,
  full_address  text not null,
  landmark      text,
  city          text,
  state         text,
  postal_code   text,
  latitude      double precision,
  longitude     double precision,
  is_default    boolean not null default false,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
create index if not exists app_addresses_user_idx on public.app_addresses(user_id);
-- at most one default address per user
create unique index if not exists app_addresses_one_default
  on public.app_addresses(user_id) where is_default;

-- ---------------------------------------------------------------------
--  Catalog: shops, products, services, events
-- ---------------------------------------------------------------------
create table if not exists public.app_categories (
  id         uuid primary key default gen_random_uuid(),
  kind       text not null check (kind in ('shop', 'service', 'event')),
  name       text not null,
  icon       text,                 -- Material icon name used by the app
  sort_order int not null default 0,
  is_active  boolean not null default true,
  unique (kind, name)
);

create table if not exists public.app_shops (
  id           uuid primary key default gen_random_uuid(),
  category_id  uuid references public.app_categories(id) on delete set null,
  name         text not null,
  description  text,
  phone        text,
  address      text,
  city         text,
  latitude     double precision,
  longitude    double precision,
  image_url    text,
  opens_at     time,
  closes_at    time,
  delivery_fee numeric(10,2) not null default 0 check (delivery_fee >= 0),
  rating       numeric(2,1) not null default 0 check (rating between 0 and 5),
  rating_count int not null default 0,
  is_active    boolean not null default true,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);
create index if not exists app_shops_category_idx on public.app_shops(category_id);
create index if not exists app_shops_city_idx on public.app_shops(city);

create table if not exists public.app_products (
  id          uuid primary key default gen_random_uuid(),
  shop_id     uuid not null references public.app_shops(id) on delete cascade,
  name        text not null,
  description text,
  unit        text,                 -- e.g. '1 kg', '500 ml'
  price       numeric(10,2) not null check (price >= 0),
  mrp         numeric(10,2) check (mrp >= 0),
  image_url   text,
  in_stock    boolean not null default true,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
create index if not exists app_products_shop_idx on public.app_products(shop_id);

create table if not exists public.app_services (
  id            uuid primary key default gen_random_uuid(),
  category_id   uuid references public.app_categories(id) on delete set null,
  name          text not null,
  description   text,
  provider_name text,
  provider_phone text,
  base_price    numeric(10,2) not null check (base_price >= 0),
  duration_min  int,
  city          text,
  image_url     text,
  rating        numeric(2,1) not null default 0 check (rating between 0 and 5),
  rating_count  int not null default 0,
  is_active     boolean not null default true,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
create index if not exists app_services_category_idx on public.app_services(category_id);

create table if not exists public.app_events (
  id                uuid primary key default gen_random_uuid(),
  category_id       uuid references public.app_categories(id) on delete set null,
  title             text not null,
  description       text,
  cover_image_url   text,
  venue             text,
  city              text,
  starts_at         timestamptz not null,
  ends_at           timestamptz,
  organizer_name    text,
  organizer_contact text,
  price             numeric(10,2) not null default 0 check (price >= 0),
  currency          text not null default 'INR',
  total_seats       int check (total_seats >= 0),   -- null = unlimited
  available_seats   int check (available_seats >= 0),
  tags              text[] not null default '{}',
  is_active         boolean not null default true,
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now()
);
create index if not exists app_events_category_idx on public.app_events(category_id);
create index if not exists app_events_starts_idx on public.app_events(starts_at);

-- ---------------------------------------------------------------------
--  Bookings (shop orders, service appointments, event tickets)
-- ---------------------------------------------------------------------
create table if not exists public.app_bookings (
  id               uuid primary key default gen_random_uuid(),
  reference        text not null unique,          -- shown to the user, e.g. PW-7K2Q9X
  user_id          uuid not null references public.app_users(id) on delete cascade,
  kind             text not null check (kind in ('shop_order', 'service', 'event')),
  status           text not null default 'confirmed'
                   check (status in ('pending', 'confirmed', 'in_progress', 'completed', 'cancelled')),
  shop_id          uuid references public.app_shops(id) on delete set null,
  service_id       uuid references public.app_services(id) on delete set null,
  event_id         uuid references public.app_events(id) on delete set null,
  address_id       uuid references public.app_addresses(id) on delete set null,
  quantity         int not null default 1 check (quantity > 0),
  scheduled_at     timestamptz,
  notes            text,
  subtotal         numeric(12,2) not null default 0,
  delivery_fee     numeric(12,2) not null default 0,
  discount         numeric(12,2) not null default 0,
  total            numeric(12,2) not null default 0 check (total >= 0),
  payment_method   text not null default 'cash' check (payment_method in ('cash', 'wallet')),
  payment_status   text not null default 'pending'
                   check (payment_status in ('pending', 'paid', 'refunded')),
  cancelled_at     timestamptz,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now(),
  constraint bookings_target check (
    (kind = 'shop_order' and shop_id is not null) or
    (kind = 'service'    and service_id is not null) or
    (kind = 'event'      and event_id is not null)
  )
);
create index if not exists app_bookings_user_idx on public.app_bookings(user_id, created_at desc);

create table if not exists public.app_booking_items (
  id           uuid primary key default gen_random_uuid(),
  booking_id   uuid not null references public.app_bookings(id) on delete cascade,
  product_id   uuid references public.app_products(id) on delete set null,
  product_name text not null,          -- copied so old orders stay readable
  unit_price   numeric(10,2) not null,
  quantity     int not null check (quantity > 0),
  line_total   numeric(12,2) not null
);
create index if not exists app_booking_items_booking_idx on public.app_booking_items(booking_id);

-- ---------------------------------------------------------------------
--  Wallet, saved items, reviews, notifications, support
-- ---------------------------------------------------------------------
create table if not exists public.app_wallet_transactions (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null references public.app_users(id) on delete cascade,
  booking_id    uuid references public.app_bookings(id) on delete set null,
  type          text not null check (type in ('credit', 'debit', 'refund')),
  amount        numeric(12,2) not null check (amount > 0),
  balance_after numeric(12,2) not null,
  description   text,
  created_at    timestamptz not null default now()
);
create index if not exists app_wallet_tx_user_idx on public.app_wallet_transactions(user_id, created_at desc);

create table if not exists public.app_saved_items (
  user_id    uuid not null references public.app_users(id) on delete cascade,
  item_type  text not null check (item_type in ('shop', 'product', 'service', 'event')),
  item_id    uuid not null,
  created_at timestamptz not null default now(),
  primary key (user_id, item_type, item_id)
);

create table if not exists public.app_reviews (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references public.app_users(id) on delete cascade,
  target_type text not null check (target_type in ('shop', 'product', 'service', 'event')),
  target_id   uuid not null,
  rating      int not null check (rating between 1 and 5),
  title       text,
  comment     text,
  tags        text[] not null default '{}',
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  unique (user_id, target_type, target_id)        -- one review per item per user
);
create index if not exists app_reviews_target_idx on public.app_reviews(target_type, target_id);

create table if not exists public.app_notifications (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid not null references public.app_users(id) on delete cascade,
  title        text not null,
  body         text not null,
  category     text not null default 'general',   -- orders, services, events, offers, general
  data         jsonb not null default '{}',
  read_at      timestamptz,
  created_at   timestamptz not null default now()
);
create index if not exists app_notifications_user_idx on public.app_notifications(user_id, created_at desc);

create table if not exists public.app_support_tickets (
  id          uuid primary key default gen_random_uuid(),
  reference   text not null unique,
  user_id     uuid not null references public.app_users(id) on delete cascade,
  subject     text not null,
  description text not null,
  status      text not null default 'open' check (status in ('open', 'in_progress', 'resolved')),
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
create index if not exists app_support_tickets_user_idx on public.app_support_tickets(user_id, created_at desc);

-- ---------------------------------------------------------------------
--  updated_at triggers
-- ---------------------------------------------------------------------
do $$
declare t text;
begin
  foreach t in array array['app_users','app_addresses','app_shops','app_products','app_services','app_events',
                           'app_bookings','app_reviews','app_support_tickets']
  loop
    execute format('drop trigger if exists %I_updated_at on public.%I', t, t);
    execute format('create trigger %I_updated_at before update on public.%I
                    for each row execute function public.passwala_set_updated_at()', t, t);
  end loop;
end $$;

-- ---------------------------------------------------------------------
--  Keep shop / service rating in step with reviews
-- ---------------------------------------------------------------------
create or replace function public.app_refresh_target_rating()
returns trigger
language plpgsql
as $$
declare
  r record;
begin
  r := coalesce(new, old);
  if r.target_type = 'shop' then
    update public.app_shops s set
      rating = coalesce((select round(avg(rating)::numeric, 1) from public.app_reviews
                         where target_type = 'shop' and target_id = r.target_id), 0),
      rating_count = (select count(*) from public.app_reviews
                      where target_type = 'shop' and target_id = r.target_id)
    where s.id = r.target_id;
  elsif r.target_type = 'service' then
    update public.app_services s set
      rating = coalesce((select round(avg(rating)::numeric, 1) from public.app_reviews
                         where target_type = 'service' and target_id = r.target_id), 0),
      rating_count = (select count(*) from public.app_reviews
                      where target_type = 'service' and target_id = r.target_id)
    where s.id = r.target_id;
  end if;
  return null;
end;
$$;

drop trigger if exists app_reviews_refresh_rating on public.app_reviews;
create trigger app_reviews_refresh_rating
  after insert or update or delete on public.app_reviews
  for each row execute function public.app_refresh_target_rating();

-- ---------------------------------------------------------------------
--  Atomic operations used by the server (called with supabase.rpc)
-- ---------------------------------------------------------------------

-- Count an email-login try atomically. Returns OK, WRONG or LOCKED.
create or replace function public.app_password_attempt(
  p_user_id uuid, p_ok boolean, p_max_attempts int, p_lock_minutes int)
returns text
language plpgsql
as $$
declare
  u public.app_users%rowtype;
begin
  select * into u from public.app_users where id = p_user_id for update;
  if not found then
    return 'WRONG';
  end if;
  if u.password_locked_until is not null and u.password_locked_until > now() then
    return 'LOCKED';
  end if;
  if p_ok then
    update public.app_users
       set password_failed = 0, password_locked_until = null, last_login_at = now()
     where id = p_user_id;
    return 'OK';
  end if;
  update public.app_users
     set password_failed = u.password_failed + 1,
         password_locked_until = case when u.password_failed + 1 >= p_max_attempts
                                      then now() + make_interval(mins => p_lock_minutes) end
   where id = p_user_id;
  if u.password_failed + 1 >= p_max_attempts then
    update public.app_users set password_failed = 0 where id = p_user_id;
    return 'LOCKED';
  end if;
  return 'WRONG';
end;
$$;
revoke all on function public.app_password_attempt(uuid, boolean, int, int) from public, anon, authenticated;

-- Store a new email code. Returns OK, WAIT (sent < p_resend_seconds ago)
-- or HOURLY_LIMIT.
create or replace function public.app_email_code_issue(
  p_user_id uuid, p_email text, p_hash text,
  p_ttl_seconds int, p_resend_seconds int, p_max_per_hour int)
returns text
language plpgsql
as $$
declare
  c public.app_email_codes%rowtype;
begin
  insert into public.app_email_codes (user_id, email) values (p_user_id, p_email)
  on conflict (user_id) do nothing;
  select * into c from public.app_email_codes where user_id = p_user_id for update;
  if c.last_sent_at is not null and c.last_sent_at > now() - make_interval(secs => p_resend_seconds) then
    return 'WAIT';
  end if;
  if c.window_started_at < now() - interval '1 hour' then
    c.send_count := 0;
    c.window_started_at := now();
  end if;
  if c.send_count >= p_max_per_hour then
    return 'HOURLY_LIMIT';
  end if;
  update public.app_email_codes set
    email = p_email, code_hash = p_hash, attempts = 0,
    expires_at = now() + make_interval(secs => p_ttl_seconds),
    send_count = c.send_count + 1, window_started_at = c.window_started_at,
    last_sent_at = now()
  where user_id = p_user_id;
  return 'OK';
end;
$$;
revoke all on function public.app_email_code_issue(uuid, text, text, int, int, int) from public, anon, authenticated;

-- Check an email code. On OK the user's email is marked verified.
-- Returns OK, NO_CODE, EXPIRED, WRONG, TOO_MANY or EMAIL_CHANGED.
create or replace function public.app_email_code_check(
  p_user_id uuid, p_email text, p_hash text, p_max_attempts int)
returns text
language plpgsql
as $$
declare
  c public.app_email_codes%rowtype;
begin
  select * into c from public.app_email_codes where user_id = p_user_id for update;
  if not found or c.code_hash is null then
    return 'NO_CODE';
  end if;
  if c.email <> p_email then
    update public.app_email_codes set code_hash = null where user_id = p_user_id;
    return 'EMAIL_CHANGED';
  end if;
  if c.expires_at < now() then
    update public.app_email_codes set code_hash = null where user_id = p_user_id;
    return 'EXPIRED';
  end if;
  if c.code_hash <> p_hash then
    if c.attempts + 1 >= p_max_attempts then
      update public.app_email_codes set code_hash = null, attempts = 0 where user_id = p_user_id;
      return 'TOO_MANY';
    end if;
    update public.app_email_codes set attempts = c.attempts + 1 where user_id = p_user_id;
    return 'WRONG';
  end if;
  update public.app_email_codes set code_hash = null, attempts = 0 where user_id = p_user_id;
  update public.app_users set email_verified_at = now()
   where id = p_user_id and email = p_email;
  return 'OK';
end;
$$;
revoke all on function public.app_email_code_check(uuid, text, text, int) from public, anon, authenticated;

-- Take seats from an event. Fails if there are not enough seats left.
create or replace function public.app_reserve_event_seats(p_event_id uuid, p_qty int)
returns void
language plpgsql
as $$
declare
  v_left int;
begin
  if p_qty is null or p_qty <= 0 then
    raise exception 'INVALID_QUANTITY';
  end if;
  select available_seats into v_left
    from public.app_events where id = p_event_id and is_active for update;
  if not found then
    raise exception 'EVENT_NOT_FOUND';
  end if;
  if v_left is null then
    return;                         -- unlimited seats
  end if;
  if v_left < p_qty then
    raise exception 'NOT_ENOUGH_SEATS';
  end if;
  update public.app_events set available_seats = available_seats - p_qty where id = p_event_id;
end;
$$;

-- Give seats back (used when an event booking is cancelled).
create or replace function public.app_release_event_seats(p_event_id uuid, p_qty int)
returns void
language plpgsql
as $$
begin
  update public.app_events
     set available_seats = least(coalesce(total_seats, available_seats + p_qty),
                                 available_seats + p_qty)
   where id = p_event_id and available_seats is not null;
end;
$$;

-- Move money in or out of a wallet and log it. Returns the new balance.
-- p_amount > 0 adds money, p_amount < 0 takes money. Fails on low balance.
create or replace function public.app_apply_wallet_change(
  p_user_id uuid,
  p_amount numeric,
  p_type text,
  p_description text,
  p_booking_id uuid default null
)
returns numeric
language plpgsql
as $$
declare
  v_balance numeric;
begin
  if p_amount = 0 then
    raise exception 'INVALID_AMOUNT';
  end if;
  select wallet_balance into v_balance from public.app_users where id = p_user_id for update;
  if not found then
    raise exception 'USER_NOT_FOUND';
  end if;
  if v_balance + p_amount < 0 then
    raise exception 'INSUFFICIENT_BALANCE';
  end if;
  update public.app_users set wallet_balance = v_balance + p_amount where id = p_user_id;
  insert into public.app_wallet_transactions (user_id, booking_id, type, amount, balance_after, description)
  values (p_user_id, p_booking_id, p_type, abs(p_amount), v_balance + p_amount, p_description);
  return v_balance + p_amount;
end;
$$;

-- Issue a new OTP for a phone, enforcing all send limits in one locked step.
-- Returns OK, LOCKED, WAIT or HOURLY_LIMIT.
create or replace function public.app_otp_issue(
  p_phone text, p_hash text, p_ttl_seconds int, p_resend_seconds int, p_max_per_hour int
)
returns text
language plpgsql
as $$
declare
  r public.app_otp_codes%rowtype;
begin
  insert into public.app_otp_codes (phone, last_sent_at, window_started_at)
  values (p_phone, now() - interval '1 day', now())
  on conflict (phone) do nothing;

  select * into r from public.app_otp_codes where phone = p_phone for update;
  if r.locked_until is not null and r.locked_until > now() then
    return 'LOCKED';
  end if;
  if r.last_sent_at > now() - make_interval(secs => p_resend_seconds) then
    return 'WAIT';
  end if;
  if r.window_started_at < now() - interval '1 hour' then
    r.send_count := 0;
    r.window_started_at := now();
  end if;
  if r.send_count >= p_max_per_hour then
    return 'HOURLY_LIMIT';
  end if;

  update public.app_otp_codes set
    code_hash = p_hash,
    expires_at = now() + make_interval(secs => p_ttl_seconds),
    attempts = 0,
    last_sent_at = now(),
    send_count = r.send_count + 1,
    window_started_at = r.window_started_at,
    locked_until = null
  where phone = p_phone;
  return 'OK';
end;
$$;

-- Check an OTP in one locked step, so parallel guesses cannot skip the
-- attempt counter. Returns OK, NO_CODE, EXPIRED, WRONG, LOCKED.
create or replace function public.app_otp_check(
  p_phone text, p_hash text, p_max_attempts int, p_lock_minutes int
)
returns text
language plpgsql
as $$
declare
  r public.app_otp_codes%rowtype;
begin
  select * into r from public.app_otp_codes where phone = p_phone for update;
  if not found then
    return 'NO_CODE';
  end if;
  if r.locked_until is not null and r.locked_until > now() then
    return 'LOCKED';
  end if;
  if r.code_hash is null then
    return 'NO_CODE';
  end if;
  if r.expires_at < now() then
    update public.app_otp_codes set code_hash = null where phone = p_phone;
    return 'EXPIRED';
  end if;
  if r.code_hash = p_hash then
    update public.app_otp_codes set code_hash = null, attempts = 0 where phone = p_phone;
    return 'OK';
  end if;
  if r.attempts + 1 >= p_max_attempts then
    update public.app_otp_codes set code_hash = null, attempts = 0,
      locked_until = now() + make_interval(mins => p_lock_minutes)
    where phone = p_phone;
    return 'LOCKED';
  end if;
  update public.app_otp_codes set attempts = r.attempts + 1 where phone = p_phone;
  return 'WRONG';
end;
$$;

-- Only the server (service_role) may call these.
revoke all on function public.app_otp_issue(text, text, int, int, int) from public, anon, authenticated;
revoke all on function public.app_otp_check(text, text, int, int) from public, anon, authenticated;
revoke all on function public.app_reserve_event_seats(uuid, int) from public, anon, authenticated;
revoke all on function public.app_release_event_seats(uuid, int) from public, anon, authenticated;
revoke all on function public.app_apply_wallet_change(uuid, numeric, text, text, uuid) from public, anon, authenticated;

-- ---------------------------------------------------------------------
--  Row Level Security: on everywhere, no public policies.
--  On top of that, the public roles lose all table rights, so even a
--  policy added by mistake later cannot open the data to the anon key.
-- ---------------------------------------------------------------------
do $$
declare t text;
begin
  foreach t in array array['app_users','app_otp_codes','app_email_codes','app_sessions','app_addresses','app_categories','app_shops','app_products',
                           'app_services','app_events','app_bookings','app_booking_items','app_wallet_transactions',
                           'app_saved_items','app_reviews','app_notifications','app_support_tickets']
  loop
    execute format('alter table public.%I enable row level security', t);
    execute format('revoke all on table public.%I from anon, authenticated', t);
  end loop;
end $$;

revoke execute on function public.passwala_set_updated_at() from public, anon, authenticated;
revoke execute on function public.app_refresh_target_rating() from public, anon, authenticated;

-- =====================================================================
--  Starter data (only added when the tables are empty)
-- =====================================================================
insert into public.app_categories (kind, name, icon, sort_order)
values
  ('shop', 'Grocery', 'local_grocery_store', 1),
  ('shop', 'Pharmacy', 'local_pharmacy', 2),
  ('shop', 'Bakery', 'bakery_dining', 3),
  ('shop', 'Electronics', 'devices', 4),
  ('service', 'Home Cleaning', 'cleaning_services', 1),
  ('service', 'Electrician', 'electrical_services', 2),
  ('service', 'Plumbing', 'plumbing', 3),
  ('service', 'Beauty & Salon', 'face_retouching_natural', 4),
  ('event', 'Music', 'music_note', 1),
  ('event', 'Workshops', 'school', 2),
  ('event', 'Food & Drinks', 'restaurant', 3),
  ('event', 'Community', 'groups', 4)
on conflict (kind, name) do nothing;

insert into public.app_shops (category_id, name, description, phone, address, city, opens_at, closes_at, delivery_fee, rating, rating_count)
select c.id, v.name, v.description, v.phone, v.address, 'Ahmedabad', v.opens::time, v.closes::time, v.fee, v.rating, v.cnt
from (values
  ('Grocery', 'City Mart Supermarket', 'Daily groceries, fruits and household essentials.', '9000000001', 'CG Road, Navrangpura', '08:00', '22:00', 20, 4.8, 0),
  ('Pharmacy', 'Wellness Pharmacy', 'Medicines and health care products.', '9000000002', 'Satellite Road', '09:00', '23:00', 0, 4.6, 0),
  ('Bakery', 'Fresh Bake House', 'Fresh breads, cakes and snacks every morning.', '9000000003', 'Prahlad Nagar', '07:00', '21:00', 15, 4.7, 0)
) as v(cat, name, description, phone, address, opens, closes, fee, rating, cnt)
join public.app_categories c on c.kind = 'shop' and c.name = v.cat
where not exists (select 1 from public.app_shops);

-- Map position of the starter shops (only where it is still empty).
update public.app_shops s set latitude = v.lat, longitude = v.lng
from (values
  ('City Mart Supermarket', 23.0270, 72.5585),
  ('Wellness Pharmacy', 23.0285, 72.5170),
  ('Fresh Bake House', 23.0115, 72.5110)
) as v(name, lat, lng)
where s.name = v.name and s.latitude is null;

insert into public.app_products (shop_id, name, unit, price, mrp)
select s.id, v.name, v.unit, v.price, v.mrp
from (values
  ('City Mart Supermarket', 'Basmati Rice', '1 kg', 120, 140),
  ('City Mart Supermarket', 'Toor Dal', '1 kg', 160, 175),
  ('City Mart Supermarket', 'Amul Milk', '500 ml', 33, 33),
  ('Wellness Pharmacy', 'Hand Sanitizer', '200 ml', 95, 110),
  ('Fresh Bake House', 'Brown Bread', '400 g', 45, 50),
  ('Fresh Bake House', 'Chocolate Cake', '500 g', 380, 420)
) as v(shop, name, unit, price, mrp)
join public.app_shops s on s.name = v.shop
where not exists (select 1 from public.app_products);

insert into public.app_services (category_id, name, description, provider_name, base_price, duration_min, city, rating)
select c.id, v.name, v.description, v.provider, v.price, v.duration, 'Ahmedabad', v.rating
from (values
  ('Home Cleaning', 'Full Home Deep Cleaning', 'Kitchen, bathrooms and all rooms cleaned by trained staff.', 'Express Home Services', 2499, 240, 4.9),
  ('Electrician', 'Fan & Light Repair', 'Repair or install fans, lights and switches.', 'Express Home Services', 199, 45, 4.7),
  ('Plumbing', 'Tap & Leak Repair', 'Fix leaking taps, pipes and flush tanks.', 'QuickFix Plumbers', 249, 60, 4.6),
  ('Beauty & Salon', 'Haircut at Home', 'Professional haircut at your doorstep.', 'Glow Salon', 299, 45, 4.8)
) as v(cat, name, description, provider, price, duration, rating)
join public.app_categories c on c.kind = 'service' and c.name = v.cat
where not exists (select 1 from public.app_services);

insert into public.app_events (category_id, title, description, venue, city, starts_at, ends_at, organizer_name, price, total_seats, available_seats, tags)
select c.id, v.title, v.description, v.venue, 'Ahmedabad',
       now() + (v.days || ' days')::interval,
       now() + (v.days || ' days')::interval + interval '3 hours',
       v.organizer, v.price, v.seats, v.seats, v.tags
from (values
  ('Music', 'Sunday Acoustic Evening', 'Live acoustic music by local artists.', 'Riverfront Amphitheatre', 7, 'Passwala Events', 299, 200, array['music','live']),
  ('Workshops', 'Pottery for Beginners', 'Hands-on pottery workshop, all material included.', 'Kala Studio, Bodakdev', 10, 'Kala Studio', 799, 20, array['workshop','art']),
  ('Food & Drinks', 'Street Food Festival', 'Taste the best street food of the city.', 'Law Garden', 14, 'Passwala Events', 0, null, array['food','family'])
) as v(cat, title, description, venue, days, organizer, price, seats, tags)
join public.app_categories c on c.kind = 'event' and c.name = v.cat
where not exists (select 1 from public.app_events);
