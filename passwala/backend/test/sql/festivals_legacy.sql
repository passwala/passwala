-- Festival greetings: the Passwala app shows a card on Home on these days.
-- Run in Supabase SQL Editor after schema.sql. Safe to run again: it adds
-- missing festivals and never changes ones the admin already edited.
--
-- Lunar festival dates move every year: add next year's dates from the
-- admin panel (Festivals page). Dates below are from panchang calendars for
-- India; regional observance can differ by a day.

create table if not exists public.app_festivals (
  id          uuid primary key default gen_random_uuid(),
  name        text not null check (char_length(name) between 2 and 60),
  greeting    text not null check (char_length(greeting) between 2 and 60),
  message     text not null default '' check (char_length(message) <= 200),
  emoji       text not null default '🎉' check (char_length(emoji) between 1 and 8),
  theme       text not null default 'saffron'
              check (theme in ('saffron', 'marigold', 'rose', 'royal', 'leaf', 'sky', 'tricolour')),
  starts_on   date not null,
  ends_on     date not null,
  is_active   boolean not null default true,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  constraint app_festivals_dates check (ends_on >= starts_on and ends_on - starts_on <= 15),
  constraint app_festivals_name_start unique (name, starts_on)
);

-- Picture on the card: one of the illustrations bundled in the app
-- (passwala/assets/festivals/<art>.png). Empty: the emoji is shown.
alter table public.app_festivals add column if not exists art text;
alter table public.app_festivals drop constraint if exists app_festivals_art;
alter table public.app_festivals add constraint app_festivals_art check (art is null or art ~ '^[a-z0-9_]{2,30}$');

create index if not exists app_festivals_days on public.app_festivals (starts_on, ends_on) where is_active;

drop trigger if exists app_festivals_updated_at on public.app_festivals;
create trigger app_festivals_updated_at before update on public.app_festivals
for each row execute function public.passwala_set_updated_at();

alter table public.app_festivals enable row level security;
revoke all on public.app_festivals from anon, authenticated;

insert into public.app_festivals (name, greeting, message, emoji, theme, starts_on, ends_on) values
  ('Christmas',          'Merry Christmas',          'Joy, cake and warm wishes to you and your family.',                       '🎄', 'leaf',      '2026-12-25', '2026-12-25'),
  ('New Year',           'Happy New Year 2027',      'A fresh start. Wishing you a healthy and happy year ahead.',              '🎉', 'royal',     '2027-01-01', '2027-01-01'),
  ('Uttarayan',          'Happy Uttarayan',          'Kai po che! Clear skies and high kites to you.',                          '🪁', 'sky',       '2027-01-14', '2027-01-15'),
  ('Republic Day',       'Happy Republic Day',       'Proud to be Indian. Jai Hind!',                                           '🇮🇳', 'tricolour', '2027-01-26', '2027-01-26'),
  ('Vasant Panchami',    'Happy Vasant Panchami',    'May Maa Saraswati bless you with wisdom and joy.',                        '🌼', 'marigold',  '2027-02-11', '2027-02-11'),
  ('Maha Shivratri',     'Happy Maha Shivratri',     'Har Har Mahadev! May Lord Shiva bless your home.',                        '🔱', 'royal',     '2027-03-06', '2027-03-06'),
  ('Holi',               'Happy Holi',               'Rang, gulal and lots of smiles. Have a colourful Holi!',                 '🎨', 'rose',      '2027-03-21', '2027-03-22'),
  ('Ram Navami',         'Happy Ram Navami',         'Jai Shri Ram! Wishing you peace and happiness.',                          '🏹', 'saffron',   '2027-04-15', '2027-04-15'),
  ('Independence Day',   'Happy Independence Day',   'Celebrating freedom with pride. Jai Hind!',                               '🇮🇳', 'tricolour', '2027-08-15', '2027-08-15'),
  ('Raksha Bandhan',     'Happy Raksha Bandhan',     'Celebrating the bond of love between brothers and sisters.',              '🪢', 'rose',      '2027-08-17', '2027-08-17'),
  ('Janmashtami',        'Happy Janmashtami',        'Jai Shri Krishna! May Kanha fill your life with joy.',                    '🦚', 'sky',       '2027-08-25', '2027-08-25'),
  ('Ganesh Chaturthi',   'Happy Ganesh Chaturthi',   'Ganpati Bappa Morya! May every new start be blessed.',                    '🐘', 'saffron',   '2027-09-04', '2027-09-04'),
  ('Navratri',           'Happy Navratri',           'Nine nights of garba, devotion and joy. Jai Mata Di!',                    '💃', 'rose',      '2027-09-30', '2027-10-08'),
  ('Gandhi Jayanti',     'Gandhi Jayanti',           'Remembering Bapu: truth, peace and kindness.',                            '🕊️', 'leaf',      '2027-10-02', '2027-10-02'),
  ('Dussehra',           'Happy Dussehra',           'Victory of good over evil. Happy Vijayadashami!',                         '🏹', 'saffron',   '2027-10-09', '2027-10-09'),
  ('Dhanteras',          'Happy Dhanteras',          'Wishing you health, wealth and good fortune.',                            '🪙', 'marigold',  '2027-10-27', '2027-10-27'),
  ('Diwali',             'Happy Diwali',             'May the festival of lights bring joy and prosperity to your home.',       '🪔', 'marigold',  '2027-10-28', '2027-10-29'),
  ('Gujarati New Year',  'Saal Mubarak',             'Nutan Varshabhinandan! Wishing you a wonderful new year.',                '✨', 'saffron',   '2027-10-30', '2027-10-30'),
  ('Bhai Dooj',          'Happy Bhai Dooj',          'Love and blessings to every brother and sister.',                         '🪔', 'rose',      '2027-10-31', '2027-10-31'),
  ('Christmas',          'Merry Christmas',          'Joy, cake and warm wishes to you and your family.',                       '🎄', 'leaf',      '2027-12-25', '2027-12-25')
on conflict (name, starts_on) do nothing;

-- A picture for every festival above (only where none was picked yet).
update public.app_festivals f set art = v.art
from (values
  ('Christmas', 'christmas'), ('New Year', 'newyear'), ('Uttarayan', 'uttarayan'), ('Republic Day', 'republic'),
  ('Vasant Panchami', 'vasant'), ('Maha Shivratri', 'shivratri'), ('Holi', 'holi'), ('Ram Navami', 'ramnavami'),
  ('Independence Day', 'independence'), ('Raksha Bandhan', 'raksha'), ('Janmashtami', 'janmashtami'),
  ('Ganesh Chaturthi', 'ganesh'), ('Navratri', 'navratri'), ('Gandhi Jayanti', 'gandhi'), ('Dussehra', 'dussehra'),
  ('Dhanteras', 'dhanteras'), ('Diwali', 'diwali'), ('Gujarati New Year', 'saalmubarak'), ('Bhai Dooj', 'bhaidooj')
) as v(name, art)
where f.name = v.name and f.art is null;