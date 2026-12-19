-- More than one business under one login (for example an event account and a shop).
-- The first business is the owner's login account (owner_id is null). Each extra
-- business is its own app_vendors row (own shop / services / events, own admin
-- approval, auto-approved after the waiting time) that points to the owner.
-- The mobile number and email stay unique among OWNER accounts only.
-- Safe to run again.
alter table public.app_vendors add column if not exists owner_id uuid references public.app_vendors(id) on delete cascade;
create index if not exists app_vendors_owner_idx on public.app_vendors(owner_id) where owner_id is not null;

do $$
declare c record;
begin
  for c in
    select con.conname
      from pg_constraint con
      join pg_attribute a on a.attrelid = con.conrelid and a.attnum = any (con.conkey)
     where con.conrelid = 'public.app_vendors'::regclass and con.contype = 'u'
       and a.attname in ('phone', 'email') and array_length(con.conkey, 1) = 1
  loop
    execute format('alter table public.app_vendors drop constraint %I', c.conname);
  end loop;
end $$;

create unique index if not exists app_vendors_phone_owner_uq on public.app_vendors(phone) where owner_id is null;
create unique index if not exists app_vendors_email_owner_uq on public.app_vendors(email) where owner_id is null and email is not null;
