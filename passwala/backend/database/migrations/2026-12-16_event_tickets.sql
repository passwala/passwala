-- Events with several ticket types (price + seats each), several dates
-- (multi-day or tour stops) and an event type. Run once in Supabase.
-- Events with no ticket rows keep working exactly as before (app_events.price).

alter table public.app_events add column if not exists event_type text not null default 'single'
  check (event_type in ('single', 'multi_day', 'tour'));

create table if not exists public.app_event_tickets (
  id              uuid primary key default gen_random_uuid(),
  event_id        uuid not null references public.app_events(id) on delete cascade,
  name            text not null check (char_length(name) between 1 and 60),
  price           numeric(10,2) not null default 0 check (price >= 0),
  total_seats     int check (total_seats >= 0),      -- null = unlimited
  available_seats int check (available_seats >= 0),
  sort_order      int not null default 0,
  is_active       boolean not null default true,
  created_at      timestamptz not null default now()
);
create index if not exists app_event_tickets_event_idx on public.app_event_tickets(event_id);

create table if not exists public.app_event_dates (
  id          uuid primary key default gen_random_uuid(),
  event_id    uuid not null references public.app_events(id) on delete cascade,
  starts_at   timestamptz not null,
  ends_at     timestamptz,
  venue       text,
  city        text,
  sort_order  int not null default 0,
  created_at  timestamptz not null default now()
);
create index if not exists app_event_dates_event_idx on public.app_event_dates(event_id, starts_at);

alter table public.app_bookings add column if not exists ticket_id uuid references public.app_event_tickets(id) on delete set null;
alter table public.app_bookings add column if not exists event_date_id uuid references public.app_event_dates(id) on delete set null;
alter table public.app_bookings add column if not exists ticket_name text;

create or replace function public.app_reserve_ticket_seats(p_ticket_id uuid, p_qty int)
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
    from public.app_event_tickets where id = p_ticket_id and is_active for update;
  if not found then
    raise exception 'TICKET_NOT_FOUND';
  end if;
  if v_left is not null then
    if v_left < p_qty then
      raise exception 'NOT_ENOUGH_SEATS';
    end if;
    update public.app_event_tickets set available_seats = available_seats - p_qty where id = p_ticket_id;
  end if;
end;
$$;

create or replace function public.app_release_ticket_seats(p_ticket_id uuid, p_qty int)
returns void
language plpgsql
as $$
begin
  update public.app_event_tickets
     set available_seats = available_seats + p_qty
   where id = p_ticket_id and available_seats is not null;
end;
$$;

alter table public.app_event_tickets enable row level security;
alter table public.app_event_dates enable row level security;
revoke all on table public.app_event_tickets from public, anon, authenticated;
revoke all on table public.app_event_dates from public, anon, authenticated;
revoke all on function public.app_reserve_ticket_seats(uuid, int) from public, anon, authenticated;
revoke all on function public.app_release_ticket_seats(uuid, int) from public, anon, authenticated;
