-- Auto-match for own UPI payments: bank credit SMS forwarded to the server.
-- Each open UPI payment gets its own amount (paise), so a credit of that exact
-- amount can only belong to one payment.
create unique index if not exists app_payments_open_upi_amount_idx on public.app_payments(amount)
  where connector = 'upi' and status in ('created', 'processing');

create table if not exists public.app_bank_credits (
  id           uuid primary key default gen_random_uuid(),
  fingerprint  text not null unique,          -- hash of the SMS text: the same SMS is never used twice
  amount       numeric(12,2),
  utr          text,
  payment_id   uuid references public.app_payments(id) on delete set null,
  outcome      text not null,                 -- credited | no_match | utr_mismatch | not_a_credit
  created_at   timestamptz not null default now()
);
alter table public.app_bank_credits enable row level security;
revoke all on table public.app_bank_credits from anon, authenticated;
