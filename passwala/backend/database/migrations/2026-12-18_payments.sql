-- Passwala Pay: wallet top-ups through a payment connector, wallet-to-wallet
-- transfers, and the ledger columns they need. Safe to run more than once.
-- Run in the Supabase SQL editor (also included at the end of schema.sql).

-- ---------------------------------------------------------------------
--  Payments (one row per payment attempt, like a Hyperswitch payment intent)
-- ---------------------------------------------------------------------
create table if not exists public.app_payments (
  id                    uuid primary key default gen_random_uuid(),
  reference             text not null unique,            -- shown to the user, e.g. PAY-7K2Q9X
  user_id               uuid not null references public.app_users(id) on delete cascade,
  purpose               text not null default 'wallet_topup' check (purpose in ('wallet_topup')),
  amount                numeric(12,2) not null check (amount > 0),
  currency              text not null default 'INR',
  status                text not null default 'created'
                        check (status in ('created', 'processing', 'succeeded', 'failed', 'cancelled', 'expired')),
  connector             text not null,                   -- 'razorpay' | 'sandbox'
  connector_ref         text,                            -- the connector's own id (payment link / order)
  connector_payment_id  text,                            -- the connector's payment id once paid
  redirect_url          text,                            -- hosted checkout page, when the connector has one
  idempotency_key       text,
  failure_reason        text,
  expires_at            timestamptz not null default (now() + interval '30 minutes'),
  settled_at            timestamptz,
  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now()
);
create index if not exists app_payments_user_idx on public.app_payments(user_id, created_at desc);
create unique index if not exists app_payments_idem_idx on public.app_payments(user_id, idempotency_key)
  where idempotency_key is not null;
create unique index if not exists app_payments_connector_ref_idx on public.app_payments(connector, connector_ref)
  where connector_ref is not null;

drop trigger if exists app_payments_updated on public.app_payments;
create trigger app_payments_updated before update on public.app_payments
  for each row execute function public.passwala_set_updated_at();

-- Webhook events already handled, so a connector that retries cannot credit twice.
create table if not exists public.app_payment_events (
  connector   text not null,
  event_id    text not null,
  payment_id  uuid references public.app_payments(id) on delete set null,
  created_at  timestamptz not null default now(),
  primary key (connector, event_id)
);

-- ---------------------------------------------------------------------
--  Wallet ledger: new entry types and links
-- ---------------------------------------------------------------------
alter table public.app_wallet_transactions drop constraint if exists app_wallet_transactions_type_check;
alter table public.app_wallet_transactions add constraint app_wallet_transactions_type_check
  check (type in ('credit', 'debit', 'refund', 'topup', 'transfer_in', 'transfer_out'));
alter table public.app_wallet_transactions add column if not exists payment_id uuid
  references public.app_payments(id) on delete set null;
alter table public.app_wallet_transactions add column if not exists counterparty_id uuid
  references public.app_users(id) on delete set null;
create index if not exists app_wallet_tx_payment_idx on public.app_wallet_transactions(payment_id)
  where payment_id is not null;

-- ---------------------------------------------------------------------
--  Money movement (all-or-nothing, rows locked)
-- ---------------------------------------------------------------------

-- A payment was confirmed by the connector: mark it paid and add the money.
-- Safe to call many times (webhook retries, app polling): only the first call credits.
-- Returns CREDITED or ALREADY.
create or replace function public.app_payment_settle(
  p_payment_id uuid,
  p_connector_payment_id text default null
)
returns text
language plpgsql
as $$
declare
  v_pay     public.app_payments%rowtype;
  v_balance numeric;
begin
  select * into v_pay from public.app_payments where id = p_payment_id for update;
  if not found then
    raise exception 'PAYMENT_NOT_FOUND';
  end if;
  if v_pay.status = 'succeeded' then
    return 'ALREADY';
  end if;
  -- Money really reached the connector, so even a payment we gave up on is credited.
  update public.app_payments
     set status = 'succeeded', settled_at = now(), failure_reason = null,
         connector_payment_id = coalesce(p_connector_payment_id, connector_payment_id)
   where id = p_payment_id;

  select wallet_balance into v_balance from public.app_users where id = v_pay.user_id for update;
  if not found then
    raise exception 'USER_NOT_FOUND';
  end if;
  update public.app_users set wallet_balance = v_balance + v_pay.amount where id = v_pay.user_id;
  insert into public.app_wallet_transactions (user_id, payment_id, type, amount, balance_after, description)
  values (v_pay.user_id, v_pay.id, 'topup', v_pay.amount, v_balance + v_pay.amount,
          'Added money to wallet (' || v_pay.reference || ')');
  return 'CREDITED';
end;
$$;

-- Send money from one wallet to another. Both rows are locked in id order so
-- two opposite transfers can never deadlock. Returns the sender's new balance.
-- Errors: INVALID_AMOUNT, SAME_USER, USER_NOT_FOUND, INSUFFICIENT_BALANCE,
--         DAILY_LIMIT, RECEIVER_LIMIT
create or replace function public.app_wallet_transfer(
  p_from uuid,
  p_to uuid,
  p_amount numeric,
  p_note text,
  p_daily_limit numeric default 25000,
  p_balance_cap numeric default 100000
)
returns numeric
language plpgsql
as $$
declare
  v_from_bal numeric;
  v_to_bal   numeric;
  v_sent_24h numeric;
  v_from_name text;
  v_to_name   text;
begin
  if p_amount is null or p_amount <= 0 then
    raise exception 'INVALID_AMOUNT';
  end if;
  if p_from = p_to then
    raise exception 'SAME_USER';
  end if;

  perform 1 from public.app_users where id in (p_from, p_to) order by id for update;
  select wallet_balance, coalesce(nullif(full_name, ''), 'Passwala user')
    into v_from_bal, v_from_name from public.app_users where id = p_from and is_active;
  if not found then raise exception 'USER_NOT_FOUND'; end if;
  select wallet_balance, coalesce(nullif(full_name, ''), 'Passwala user')
    into v_to_bal, v_to_name from public.app_users where id = p_to and is_active;
  if not found then raise exception 'USER_NOT_FOUND'; end if;

  if v_from_bal < p_amount then
    raise exception 'INSUFFICIENT_BALANCE';
  end if;
  select coalesce(sum(amount), 0) into v_sent_24h from public.app_wallet_transactions
   where user_id = p_from and type = 'transfer_out' and created_at > now() - interval '24 hours';
  if v_sent_24h + p_amount > p_daily_limit then
    raise exception 'DAILY_LIMIT';
  end if;
  if v_to_bal + p_amount > p_balance_cap then
    raise exception 'RECEIVER_LIMIT';
  end if;

  update public.app_users set wallet_balance = v_from_bal - p_amount where id = p_from;
  update public.app_users set wallet_balance = v_to_bal + p_amount where id = p_to;
  insert into public.app_wallet_transactions (user_id, counterparty_id, type, amount, balance_after, description)
  values
    (p_from, p_to, 'transfer_out', p_amount, v_from_bal - p_amount,
     'Sent to ' || v_to_name || coalesce(' – ' || p_note, '')),
    (p_to, p_from, 'transfer_in', p_amount, v_to_bal + p_amount,
     'Received from ' || v_from_name || coalesce(' – ' || p_note, ''));
  return v_from_bal - p_amount;
end;
$$;

revoke all on function public.app_payment_settle(uuid, text) from public, anon, authenticated;
revoke all on function public.app_wallet_transfer(uuid, uuid, numeric, text, numeric, numeric) from public, anon, authenticated;

do $$
declare t text;
begin
  foreach t in array array['app_payments', 'app_payment_events']
  loop
    execute format('alter table public.%I enable row level security', t);
    execute format('revoke all on table public.%I from anon, authenticated', t);
  end loop;
end $$;
