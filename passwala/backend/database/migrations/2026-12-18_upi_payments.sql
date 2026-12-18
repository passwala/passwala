-- Own UPI payments: the customer pays your UPI ID and sends the UTR (bank
-- reference); an admin checks it against the bank and approves.
-- One UTR can only ever be used once, even after a rejection.
alter table public.app_payments add column if not exists utr text;
alter table public.app_payments add column if not exists utr_submitted_at timestamptz;
create unique index if not exists app_payments_utr_idx on public.app_payments(utr) where utr is not null;
