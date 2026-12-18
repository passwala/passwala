-- Team members (staff) of a business account.
-- Run once in the Supabase SQL editor.
-- Only the vendor server (service key) reads or writes this table.
create table if not exists public.app_team_members (
  id          uuid primary key default gen_random_uuid(),
  vendor_id   uuid not null references public.app_vendors(id) on delete cascade,
  name        text not null,
  email       text,
  phone       text,
  role        text not null,
  permissions text[] not null default '{}',
  status      text not null default 'active',
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
create index if not exists app_team_members_vendor_idx on public.app_team_members(vendor_id, created_at);
alter table public.app_team_members enable row level security;
