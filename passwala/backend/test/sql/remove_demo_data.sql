-- =====================================================================
--  Remove the old made-up starter listings from the real Supabase project.
--
--  Older versions of schema.sql added 3 sample shops (phones 9000000001-3),
--  their 6 products, 4 services and 3 events. Run this ONCE:
--  Supabase → SQL Editor → New query → paste → Run.
--
--  Only those exact rows are touched (matched by name AND phone / provider /
--  organiser). A row that already has a booking is hidden instead of deleted,
--  so no order history breaks. Categories stay. Safe to run again.
-- =====================================================================

begin;

create temporary table demo_shops on commit drop as
  select id from public.app_shops
   where (name, phone) in (('City Mart Supermarket', '9000000001'),
                           ('Wellness Pharmacy', '9000000002'),
                           ('Fresh Bake House', '9000000003'));

create temporary table demo_services on commit drop as
  select id from public.app_services
   where (name, provider_name) in (('Full Home Deep Cleaning', 'Express Home Services'),
                                   ('Fan & Light Repair', 'Express Home Services'),
                                   ('Tap & Leak Repair', 'QuickFix Plumbers'),
                                   ('Haircut at Home', 'Glow Salon'));

create temporary table demo_events on commit drop as
  select id from public.app_events
   where (title, organizer_name) in (('Sunday Acoustic Evening', 'Passwala Events'),
                                     ('Pottery for Beginners', 'Kala Studio'),
                                     ('Street Food Festival', 'Passwala Events'));

-- Saved items and reviews pointing at them (these have no foreign key).
delete from public.app_saved_items
 where (item_type = 'shop'    and item_id in (select id from demo_shops))
    or (item_type = 'service' and item_id in (select id from demo_services))
    or (item_type = 'event'   and item_id in (select id from demo_events))
    or (item_type = 'product' and item_id in (select id from public.app_products where shop_id in (select id from demo_shops)));
delete from public.app_reviews
 where (target_type = 'shop'    and target_id in (select id from demo_shops))
    or (target_type = 'service' and target_id in (select id from demo_services))
    or (target_type = 'event'   and target_id in (select id from demo_events))
    or (target_type = 'product' and target_id in (select id from public.app_products where shop_id in (select id from demo_shops)));

-- With bookings: hide. Without: delete (a shop's products go with it).
update public.app_shops set is_active = false
 where id in (select id from demo_shops) and exists (select 1 from public.app_bookings b where b.shop_id = app_shops.id);
update public.app_products set in_stock = false
 where shop_id in (select id from demo_shops where exists (select 1 from public.app_bookings b where b.shop_id = demo_shops.id));
delete from public.app_shops
 where id in (select id from demo_shops) and not exists (select 1 from public.app_bookings b where b.shop_id = app_shops.id);

update public.app_services set is_active = false
 where id in (select id from demo_services) and exists (select 1 from public.app_bookings b where b.service_id = app_services.id);
delete from public.app_services
 where id in (select id from demo_services) and not exists (select 1 from public.app_bookings b where b.service_id = app_services.id);

update public.app_events set is_active = false
 where id in (select id from demo_events) and exists (select 1 from public.app_bookings b where b.event_id = app_events.id);
delete from public.app_events
 where id in (select id from demo_events) and not exists (select 1 from public.app_bookings b where b.event_id = app_events.id);

commit;

-- What is left (should be only real listings added by vendors):
select 'shops' as what, count(*) from public.app_shops where is_active
union all select 'services', count(*) from public.app_services where is_active
union all select 'events', count(*) from public.app_events where is_active;
