-- One phone per customer account at a time.
-- Run once in the Supabase SQL editor (existing sessions keep device_id = null
-- and do not block logins until they expire or log out).
alter table public.app_sessions add column if not exists device_id text;
create index if not exists app_sessions_user_device_idx
  on public.app_sessions(user_id, device_id) where revoked_at is null;
