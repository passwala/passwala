-- ============================================================================
-- admin_database.sql  (RUN THIRD, after main_database.sql and vendor_database.sql)
-- Admin accounts and roles (owner / staff), admin sessions, login codes,
-- audit log of every admin action and the platform settings table.
-- Same database as the other two files. Safe to run again.
-- ============================================================================

-- Passwala admin panel tables.
-- Run in Supabase -> SQL Editor AFTER the customer schema.sql and the vendor
-- vendor_schema.sql. Safe to run again: it only adds what is missing and
-- never changes customer or vendor data.

create table if not exists public.app_admins (
  id                    uuid primary key default gen_random_uuid(),
  email                 text not null unique,           -- lower-case
  full_name             text not null,
  role                  text not null default 'staff' check (role in ('owner', 'staff')),
  password_hash         text not null,
  is_active             boolean not null default true,
  password_failed       int not null default 0,
  password_locked_until timestamptz,
  last_login_at         timestamptz,
  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now()
);

create table if not exists public.app_admin_sessions (
  id           uuid primary key default gen_random_uuid(),
  admin_id     uuid not null references public.app_admins(id) on delete cascade,
  device       text,
  created_at   timestamptz not null default now(),
  last_seen_at timestamptz not null default now(),
  expires_at   timestamptz not null,
  revoked_at   timestamptz
);
create index if not exists app_admin_sessions_admin_idx on public.app_admin_sessions (admin_id);

-- Every change made from the admin panel: who, what and when.
create table if not exists public.app_admin_audit (
  id          uuid primary key default gen_random_uuid(),
  admin_id    uuid references public.app_admins(id) on delete set null,
  admin_email text,
  action      text not null,
  target_type text,
  target_id   text,
  details     jsonb not null default '{}',
  created_at  timestamptz not null default now()
);
create index if not exists app_admin_audit_created_idx on public.app_admin_audit (created_at desc);

-- Business address columns (also in vendor_schema.sql; harmless if there).
alter table public.app_vendors add column if not exists address_line text;
alter table public.app_vendors add column if not exists city text;
alter table public.app_vendors add column if not exists state text;
alter table public.app_vendors add column if not exists pincode text;

-- Note added by an admin when replying to a support request.
alter table public.app_support_tickets add column if not exists admin_reply text;

-- Settings changed from the admin panel: the WhatsApp API (key 'whatsapp',
-- used by the customer, vendor and admin servers) and who gets the admin
-- login code and alerts (key 'admin_security').
create table if not exists public.app_settings (
  key        text primary key,
  value      jsonb not null default '{}',
  updated_by text,
  updated_at timestamptz not null default now()
);

-- One row per admin login waiting for its WhatsApp code (5 minutes).
create table if not exists public.app_admin_login_codes (
  id         uuid primary key default gen_random_uuid(),
  admin_id   uuid not null references public.app_admins(id) on delete cascade,
  code_hash  text not null,
  attempts   int not null default 0,
  device     text,
  expires_at timestamptz not null,
  used_at    timestamptz,
  created_at timestamptz not null default now()
);
create index if not exists app_admin_login_codes_admin_idx on public.app_admin_login_codes (admin_id, created_at desc);

-- First time only: login code and alerts go to the owner's WhatsApp.
-- Change the numbers later in the admin panel (Settings).
insert into public.app_settings (key, value)
  values ('admin_security', '{"otpPhones": ["6351396239"], "alertPhones": ["6351396239"]}')
  on conflict (key) do nothing;

drop trigger if exists app_admins_updated_at on public.app_admins;
create trigger app_admins_updated_at before update on public.app_admins
  for each row execute function public.passwala_set_updated_at();

-- Only the server (secret key) may read or write these tables.
do $$
declare t text;
begin
  foreach t in array array['app_admins', 'app_admin_sessions', 'app_admin_audit', 'app_settings', 'app_admin_login_codes'] loop
    execute format('alter table public.%I enable row level security', t);
  end loop;
end $$;

-- Counts a password attempt; locks the account for a while after too many.
create or replace function public.app_admin_password_attempt(
  p_admin_id uuid, p_ok boolean, p_max_attempts int, p_lock_minutes int)
returns void language plpgsql security definer set search_path = public as $$
begin
  if p_ok then
    update app_admins set password_failed = 0, password_locked_until = null, last_login_at = now()
      where id = p_admin_id;
  else
    update app_admins set
      password_failed = case when password_failed + 1 >= p_max_attempts then 0 else password_failed + 1 end,
      password_locked_until = case when password_failed + 1 >= p_max_attempts
        then now() + make_interval(mins => p_lock_minutes) else password_locked_until end
      where id = p_admin_id;
  end if;
end $$;
revoke all on function public.app_admin_password_attempt(uuid, boolean, int, int) from public;
