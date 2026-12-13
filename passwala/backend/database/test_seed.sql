-- =====================================================================
--  TEST DATA ONLY. Never run this in the real Supabase project.
--  Used by test/e2e.mjs (and the vendor API test) after schema.sql, so the
--  tests have shops, products, services and events to work with.
-- =====================================================================
insert into public.app_shops (category_id, name, description, phone, address, city, opens_at, closes_at, delivery_fee, rating, rating_count)
select c.id, v.name, v.description, v.phone, v.address, 'Ahmedabad', v.opens::time, v.closes::time, v.fee, v.rating, v.cnt
from (values
  ('Grocery', 'City Mart Supermarket', 'Daily groceries, fruits and household essentials.', '9000000001', 'CG Road, Navrangpura', '08:00', '22:00', 20, 4.8, 0),
  ('Pharmacy', 'Wellness Pharmacy', 'Medicines and health care products.', '9000000002', 'Satellite Road', '09:00', '23:00', 0, 4.6, 0),
  ('Bakery', 'Fresh Bake House', 'Fresh breads, cakes and snacks every morning.', '9000000003', 'Prahlad Nagar', '07:00', '21:00', 15, 4.7, 0)
) as v(cat, name, description, phone, address, opens, closes, fee, rating, cnt)
join public.app_categories c on c.kind = 'shop' and c.name = v.cat
where not exists (select 1 from public.app_shops);

-- Map position of the starter shops (only where it is still empty).
update public.app_shops s set latitude = v.lat, longitude = v.lng
from (values
  ('City Mart Supermarket', 23.0270, 72.5585),
  ('Wellness Pharmacy', 23.0285, 72.5170),
  ('Fresh Bake House', 23.0115, 72.5110)
) as v(name, lat, lng)
where s.name = v.name and s.latitude is null;

insert into public.app_products (shop_id, name, unit, price, mrp)
select s.id, v.name, v.unit, v.price, v.mrp
from (values
  ('City Mart Supermarket', 'Basmati Rice', '1 kg', 120, 140),
  ('City Mart Supermarket', 'Toor Dal', '1 kg', 160, 175),
  ('City Mart Supermarket', 'Amul Milk', '500 ml', 33, 33),
  ('Wellness Pharmacy', 'Hand Sanitizer', '200 ml', 95, 110),
  ('Fresh Bake House', 'Brown Bread', '400 g', 45, 50),
  ('Fresh Bake House', 'Chocolate Cake', '500 g', 380, 420)
) as v(shop, name, unit, price, mrp)
join public.app_shops s on s.name = v.shop
where not exists (select 1 from public.app_products);

insert into public.app_services (category_id, name, description, provider_name, base_price, duration_min, city, rating)
select c.id, v.name, v.description, v.provider, v.price, v.duration, 'Ahmedabad', v.rating
from (values
  ('Home Cleaning', 'Full Home Deep Cleaning', 'Kitchen, bathrooms and all rooms cleaned by trained staff.', 'Express Home Services', 2499, 240, 4.9),
  ('Electrician', 'Fan & Light Repair', 'Repair or install fans, lights and switches.', 'Express Home Services', 199, 45, 4.7),
  ('Plumbing', 'Tap & Leak Repair', 'Fix leaking taps, pipes and flush tanks.', 'QuickFix Plumbers', 249, 60, 4.6),
  ('Beauty & Salon', 'Haircut at Home', 'Professional haircut at your doorstep.', 'Glow Salon', 299, 45, 4.8)
) as v(cat, name, description, provider, price, duration, rating)
join public.app_categories c on c.kind = 'service' and c.name = v.cat
where not exists (select 1 from public.app_services);

insert into public.app_events (category_id, title, description, venue, city, starts_at, ends_at, organizer_name, price, total_seats, available_seats, tags)
select c.id, v.title, v.description, v.venue, 'Ahmedabad',
       now() + (v.days || ' days')::interval,
       now() + (v.days || ' days')::interval + interval '3 hours',
       v.organizer, v.price, v.seats, v.seats, v.tags
from (values
  ('Music', 'Sunday Acoustic Evening', 'Live acoustic music by local artists.', 'Riverfront Amphitheatre', 7, 'Passwala Events', 299, 200, array['music','live']),
  ('Workshops', 'Pottery for Beginners', 'Hands-on pottery workshop, all material included.', 'Kala Studio, Bodakdev', 10, 'Kala Studio', 799, 20, array['workshop','art']),
  ('Food & Drinks', 'Street Food Festival', 'Taste the best street food of the city.', 'Law Garden', 14, 'Passwala Events', 0, null, array['food','family'])
) as v(cat, title, description, venue, days, organizer, price, seats, tags)
join public.app_categories c on c.kind = 'event' and c.name = v.cat
where not exists (select 1 from public.app_events);
