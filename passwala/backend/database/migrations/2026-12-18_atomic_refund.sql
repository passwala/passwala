-- Refund a cancelled wallet booking in ONE step: the money goes back and the
-- booking is marked refunded together, and it can only happen once.
-- (Before, these were two calls: if the second failed the booking stayed "paid".)
-- Returns REFUNDED or NOTHING (not a paid wallet booking / not cancelled / already refunded).
create or replace function public.app_refund_booking(p_booking_id uuid, p_description text)
returns text
language plpgsql
as $$
declare
  v_b       public.app_bookings%rowtype;
  v_balance numeric;
begin
  select * into v_b from public.app_bookings where id = p_booking_id for update;
  if not found then
    raise exception 'BOOKING_NOT_FOUND';
  end if;
  if v_b.status <> 'cancelled' or v_b.payment_method <> 'wallet'
     or v_b.payment_status <> 'paid' or v_b.total <= 0 then
    return 'NOTHING';
  end if;
  select wallet_balance into v_balance from public.app_users where id = v_b.user_id for update;
  if not found then
    return 'NOTHING';
  end if;
  update public.app_users set wallet_balance = v_balance + v_b.total where id = v_b.user_id;
  insert into public.app_wallet_transactions (user_id, booking_id, type, amount, balance_after, description)
  values (v_b.user_id, v_b.id, 'refund', v_b.total, v_balance + v_b.total, p_description);
  update public.app_bookings set payment_status = 'refunded' where id = v_b.id;
  return 'REFUNDED';
end;
$$;

revoke all on function public.app_refund_booking(uuid, text) from public, anon, authenticated;
