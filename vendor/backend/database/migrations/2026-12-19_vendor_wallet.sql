-- Vendor earnings wallet + payouts (Passwala Pay, vendor side).
-- A wallet-paid order / booking / ticket is added to the vendor's balance when it
-- is marked completed (a database trigger, so vendor app, admin and any other
-- path all credit exactly once). The vendor asks to withdraw to their UPI ID;
-- an admin sends the money and marks it paid (or rejects, and the balance returns).
-- Run after the customer schema and vendor_schema.sql. Safe to run again.

alter table public.app_vendors add column if not exists wallet_balance numeric(12,2) not null default 0
  check (wallet_balance >= 0);

create table if not exists public.app_vendor_payouts (
  id            uuid primary key default gen_random_uuid(),
  reference     text not null unique,              -- e.g. PO-7K2Q9X
  vendor_id     uuid not null references public.app_vendors(id) on delete cascade,
  amount        numeric(12,2) not null check (amount > 0),
  upi_id        text not null,
  status        text not null default 'requested' check (status in ('requested', 'paid', 'rejected')),
  utr           text,
  note          text,
  created_at    timestamptz not null default now(),
  processed_at  timestamptz
);
create index if not exists app_vendor_payouts_vendor_idx on public.app_vendor_payouts(vendor_id, created_at desc);
create index if not exists app_vendor_payouts_open_idx on public.app_vendor_payouts(created_at) where status = 'requested';

create table if not exists public.app_vendor_wallet_transactions (
  id            uuid primary key default gen_random_uuid(),
  vendor_id     uuid not null references public.app_vendors(id) on delete cascade,
  booking_id    uuid references public.app_bookings(id) on delete set null,
  payout_id     uuid references public.app_vendor_payouts(id) on delete set null,
  type          text not null check (type in ('sale', 'payout', 'payout_reversed')),
  amount        numeric(12,2) not null check (amount > 0),
  balance_after numeric(12,2) not null,
  description   text,
  created_at    timestamptz not null default now()
);
create index if not exists app_vendor_wtx_vendor_idx on public.app_vendor_wallet_transactions(vendor_id, created_at desc);
-- One sale credit per booking, ever.
create unique index if not exists app_vendor_wtx_sale_once on public.app_vendor_wallet_transactions(booking_id)
  where type = 'sale';

-- Credit the vendor when a wallet-paid booking is completed.
create or replace function public.app_vendor_credit_sale()
returns trigger
language plpgsql
as $$
declare
  v_vendor  uuid;
  v_balance numeric;
begin
  if new.status <> 'completed' or old.status = 'completed'
     or new.payment_method <> 'wallet' or new.payment_status <> 'paid' or new.total <= 0 then
    return new;
  end if;
  if new.kind = 'shop_order' then
    select vendor_id into v_vendor from public.app_shops where id = new.shop_id;
  elsif new.kind = 'service' then
    select vendor_id into v_vendor from public.app_services where id = new.service_id;
  else
    select vendor_id into v_vendor from public.app_events where id = new.event_id;
  end if;
  if v_vendor is null then
    return new;
  end if;
  select wallet_balance into v_balance from public.app_vendors where id = v_vendor for update;
  if not found then
    return new;
  end if;
  if exists (select 1 from public.app_vendor_wallet_transactions where booking_id = new.id and type = 'sale') then
    return new;
  end if;
  update public.app_vendors set wallet_balance = v_balance + new.total where id = v_vendor;
  insert into public.app_vendor_wallet_transactions (vendor_id, booking_id, type, amount, balance_after, description)
  values (v_vendor, new.id, 'sale', new.total, v_balance + new.total, 'Sale ' || new.reference);
  return new;
end;
$$;

drop trigger if exists app_bookings_vendor_credit on public.app_bookings;
create trigger app_bookings_vendor_credit after update of status on public.app_bookings
  for each row execute function public.app_vendor_credit_sale();

-- Vendor asks to withdraw: the amount leaves the balance at once (so it cannot be
-- spent twice). Errors: INVALID_AMOUNT, BELOW_MINIMUM, INSUFFICIENT_BALANCE,
-- TOO_MANY_OPEN, VENDOR_NOT_FOUND. Returns the new payout id.
create or replace function public.app_vendor_request_payout(
  p_vendor uuid, p_amount numeric, p_upi text, p_reference text, p_min numeric default 100
)
returns uuid
language plpgsql
as $$
declare
  v_balance numeric;
  v_open    int;
  v_id      uuid;
begin
  if p_amount is null or p_amount <= 0 then raise exception 'INVALID_AMOUNT'; end if;
  if p_amount < p_min then raise exception 'BELOW_MINIMUM'; end if;
  select wallet_balance into v_balance from public.app_vendors where id = p_vendor for update;
  if not found then raise exception 'VENDOR_NOT_FOUND'; end if;
  if v_balance < p_amount then raise exception 'INSUFFICIENT_BALANCE'; end if;
  select count(*) into v_open from public.app_vendor_payouts where vendor_id = p_vendor and status = 'requested';
  if v_open >= 3 then raise exception 'TOO_MANY_OPEN'; end if;
  update public.app_vendors set wallet_balance = v_balance - p_amount where id = p_vendor;
  insert into public.app_vendor_payouts (reference, vendor_id, amount, upi_id)
  values (p_reference, p_vendor, p_amount, p_upi) returning id into v_id;
  insert into public.app_vendor_wallet_transactions (vendor_id, payout_id, type, amount, balance_after, description)
  values (p_vendor, v_id, 'payout', p_amount, v_balance - p_amount, 'Withdrawal ' || p_reference || ' to ' || p_upi);
  return v_id;
end;
$$;

-- Admin settles a withdrawal. 'paid' keeps the money gone; 'rejected' puts it back.
-- Only a 'requested' payout can be settled, once. Errors: PAYOUT_NOT_FOUND, ALREADY_DONE.
create or replace function public.app_vendor_resolve_payout(
  p_payout uuid, p_status text, p_utr text default null, p_note text default null
)
returns text
language plpgsql
as $$
declare
  v_p       public.app_vendor_payouts%rowtype;
  v_balance numeric;
begin
  if p_status not in ('paid', 'rejected') then raise exception 'INVALID_STATUS'; end if;
  select * into v_p from public.app_vendor_payouts where id = p_payout for update;
  if not found then raise exception 'PAYOUT_NOT_FOUND'; end if;
  if v_p.status <> 'requested' then raise exception 'ALREADY_DONE'; end if;
  update public.app_vendor_payouts
     set status = p_status, utr = p_utr, note = p_note, processed_at = now() where id = p_payout;
  if p_status = 'rejected' then
    select wallet_balance into v_balance from public.app_vendors where id = v_p.vendor_id for update;
    update public.app_vendors set wallet_balance = v_balance + v_p.amount where id = v_p.vendor_id;
    insert into public.app_vendor_wallet_transactions (vendor_id, payout_id, type, amount, balance_after, description)
    values (v_p.vendor_id, v_p.id, 'payout_reversed', v_p.amount, v_balance + v_p.amount,
            'Withdrawal ' || v_p.reference || ' returned' || coalesce(' – ' || p_note, ''));
  end if;
  return p_status;
end;
$$;

revoke all on function public.app_vendor_credit_sale() from public, anon, authenticated;
revoke all on function public.app_vendor_request_payout(uuid, numeric, text, text, numeric) from public, anon, authenticated;
revoke all on function public.app_vendor_resolve_payout(uuid, text, text, text) from public, anon, authenticated;

do $$
declare t text;
begin
  foreach t in array array['app_vendor_payouts', 'app_vendor_wallet_transactions']
  loop
    execute format('alter table public.%I enable row level security', t);
    execute format('revoke all on table public.%I from anon, authenticated', t);
  end loop;
end $$;
