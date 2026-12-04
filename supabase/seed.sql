-- Seed data (docs/proposal.md §5.8). Safe to re-run.
-- N.U.in locations and mapping are from the official Fall 2026 list:
-- https://nuin.northeastern.edu/getting-started/program-locations/ (checked 2026-12-04).
-- TODO(team): add Dialogue of Civilizations cities once confirmed in the GoGlobal portal.

-- ---------------------------------------------------------------------------
-- Northeastern global campus network
-- ---------------------------------------------------------------------------
insert into public.locations (slug, name, city, country, description) values
  ('boston',         'Boston',         'Boston',         'United States',  'Northeastern''s main campus in the Fenway neighborhood.'),
  ('arlington',      'Arlington',      'Arlington',      'United States',  'Graduate campus in the Washington, D.C. area.'),
  ('burlington',     'Burlington',     'Burlington',     'United States',  'Research and graduate campus north of Boston.'),
  ('charlotte',      'Charlotte',      'Charlotte',      'United States',  'Graduate campus in uptown Charlotte, North Carolina.'),
  ('london',         'London',         'London',         'United Kingdom', 'Northeastern University London, in central London.'),
  ('miami',          'Miami',          'Miami',          'United States',  'Graduate campus in Miami, Florida.'),
  ('nahant',         'Nahant',         'Nahant',         'United States',  'Marine Science Center on the Nahant peninsula.'),
  ('oakland',        'Oakland',        'Oakland',        'United States',  'Mills College at Northeastern University in Oakland, California.'),
  ('portland',       'Portland',       'Portland',       'United States',  'The Roux Institute in Portland, Maine.'),
  ('seattle',        'Seattle',        'Seattle',        'United States',  'Graduate campus in South Lake Union, Seattle.'),
  ('silicon-valley', 'Silicon Valley', 'San Jose',       'United States',  'Graduate campus in San Jose, California.'),
  ('toronto',        'Toronto',        'Toronto',        'Canada',         'Graduate campus in downtown Toronto.'),
  ('vancouver',      'Vancouver',      'Vancouver',      'Canada',         'Campus in downtown Vancouver, British Columbia.')
on conflict (slug) do nothing;

-- ---------------------------------------------------------------------------
-- N.U.in partner locations (Fall 2026)
-- ---------------------------------------------------------------------------
insert into public.locations (slug, name, city, country, description) values
  ('prague',       'Prague',       'Prague',       'Czech Republic', 'N.U.in Czech Republic at the University of New York in Prague (UNYP).'),
  ('berlin',       'Berlin',       'Berlin',       'Germany',        'N.U.in Germany with the Council on International Educational Exchange (CIEE).'),
  ('thessaloniki', 'Thessaloniki', 'Thessaloniki', 'Greece',         'N.U.in Greece at the American College of Thessaloniki (ACT).'),
  ('dublin',       'Dublin',       'Dublin',       'Ireland',        'N.U.in Ireland at University College Dublin (UCD).'),
  ('rome',         'Rome',         'Rome',         'Italy',          'N.U.in Italy at John Cabot University (JCU).'),
  ('belfast',      'Belfast',      'Belfast',      'United Kingdom', 'N.U.in Northern Ireland at Queen''s University Belfast (QUB).'),
  ('glasgow',      'Glasgow',      'Glasgow',      'United Kingdom', 'N.U.in Scotland at the University of Glasgow.'),
  ('madrid',       'Madrid',       'Madrid',       'Spain',          'N.U.in Spain at Saint Louis University – Madrid (SLU).')
on conflict (slug) do nothing;

-- ---------------------------------------------------------------------------
-- Programs
-- ---------------------------------------------------------------------------
insert into public.programs (slug, name, description) values
  ('nuin',     'NUin',                        'First-year program where students start at a campus or partner institution outside Boston.'),
  ('dialogue', 'Dialogue of Civilizations',   'Faculty-led summer study abroad programs.')
on conflict (slug) do nothing;

insert into public.program_locations (program_id, location_id)
select p.id, l.id
from public.programs p
join public.locations l
  on l.slug in ('prague', 'berlin', 'thessaloniki', 'dublin', 'rome', 'belfast', 'glasgow', 'madrid')
where p.slug = 'nuin'
on conflict do nothing;

-- ---------------------------------------------------------------------------
-- Sample reviews (DEMO ONLY) so the site doesn't look empty before real reviews exist.
-- Uses @example.com users (reserved domain, can't receive email or sign in).
-- Inserted as postgres, so the NU-email backstop trigger doesn't apply and the
-- reviews can be inserted already approved.
-- Remove before launch:  delete from auth.users where email like 'seed-%@example.com';
-- (cascades to their profiles, attendance, reviews and ratings)
-- ---------------------------------------------------------------------------
insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, recovery_token, email_change_token_new, email_change
)
select
  '00000000-0000-0000-0000-000000000000', ('00000000-0000-0000-0000-00000000a' || lpad(n::text, 3, '0'))::uuid,
  'authenticated', 'authenticated', 'seed-' || n || '@example.com', '', now(),
  '{"provider":"email","providers":["email"]}', '{}', now(), now(),
  '', '', '', ''
from generate_series(1, 10) as n
on conflict (id) do nothing;

-- One row per review: seed user number, campus, attended term, how long ago it
-- was written, star ratings (omitted category = N/A), and the comment.
-- Each user appears at most 3 times (the attendance cap trigger enforces this).
drop table if exists pg_temp.seed_reviews;
create temporary table seed_reviews (
  n int, slug text, term text, days_ago int, ratings jsonb, comment text
);

insert into seed_reviews values
  -- Boston
  (1, 'boston', 'Fall 2024', 48, '{"food":3,"surroundings":5,"education":4,"campus":5}',
   'Great co-op connections and the Fenway area is beautiful. Dining halls are fine but get repetitive by spring.'),
  (2, 'boston', 'Fall 2025', 21, '{"education":5,"prices":2,"dorm":2}',
   'Classes are demanding but professors are approachable. Housing is expensive and the first-year dorms are small.'),
  (3, 'boston', 'Spring 2025', 35, '{"social":5,"prices":2,"food":3}',
   'Tons of clubs and things to do in the city. Rent and food off campus add up fast, budget carefully.'),
  (4, 'boston', 'Fall 2025', 9, '{"food":4,"social":4,"education":4,"dorm":3,"campus":5}',
   'Coming back to Boston after NUin was an easy transition. The quad is gorgeous in the fall, the library is always packed during finals, and the dining hall stir-fry station saved me more than once.'),
  (5, 'boston', 'Spring 2024', 120, '{"surroundings":4,"social":4,"prices":1,"dorm":3}',
   'The Green Line gets you anywhere, but winters are brutal and everything near campus is pricey. Upperclass housing is a big step up from first-year rooms.'),
  -- London
  (1, 'london', 'Fall 2023', 300, '{"surroundings":5,"education":4,"prices":1,"dorm":2}',
   'Living in central London was incredible. Small class sizes, but everything costs a lot and the dorm was dated.'),
  (4, 'london', 'Fall 2024', 70, '{"surroundings":5,"social":4,"education":3,"prices":2,"food":3}',
   'Museums are free, so I went to a different one almost every weekend. Classes felt lighter than Boston. Grocery shopping and cooking with flatmates kept costs down.'),
  (7, 'london', 'Fall 2025', 14, '{"social":5,"surroundings":5,"dorm":3,"campus":3}',
   'The first-year cohort gets really close because everyone is new to the city together. The campus itself is a couple of buildings, not a traditional quad, so the city is your campus.'),
  (10, 'london', 'Spring 2025', 40, '{"education":4,"prices":2,"food":4,"social":4}',
   'Loved the food scene, especially the markets on weekends. Tube fares add up so get the student travel card on day one. Professors were happy to meet outside class.'),
  -- Oakland
  (5, 'oakland', 'Fall 2024', 80, '{"surroundings":5,"campus":5,"social":3,"dorm":4,"food":3}',
   'The campus is green and quiet, with old buildings and a lake. It feels like a small liberal arts college. Social life is smaller, so you make your own fun or head into San Francisco.'),
  (6, 'oakland', 'Fall 2025', 18, '{"campus":5,"dorm":4,"food":2,"education":4}',
   'Dorms are roomy compared to what my friends in Boston have. Dining options on campus are limited, especially on weekends. Class sizes are tiny and you really get to know your professors.'),
  (9, 'oakland', 'Fall 2023', 330, '{"surroundings":4,"social":3,"prices":3,"campus":4}',
   'Weather is amazing year round. You need a plan for getting around since public transit near campus is not great. Good place if you want a calmer first semester.'),
  -- Vancouver
  (7, 'vancouver', 'Fall 2024', 95, '{"surroundings":5,"social":4,"prices":2,"education":4}',
   'Mountains and ocean right next to downtown, I went hiking almost every weekend. It rains a lot in the fall so bring a real raincoat. Rent is very high.'),
  (8, 'vancouver', 'Fall 2023', 310, '{"surroundings":5,"food":5,"dorm":3,"campus":2}',
   'Some of the best food I have had anywhere, especially the noodle and sushi spots. The campus is a few floors in an office building, so do not expect a quad.'),
  (9, 'vancouver', 'Fall 2025', 12, '{"social":4,"education":3,"prices":2,"surroundings":5}',
   'Easy city to get around on transit and very safe. The cohort is small so you end up friends with almost everyone. Coursework was manageable.'),
  -- Rome
  (3, 'rome', 'Fall 2024', 85, '{"food":5,"surroundings":5,"dorm":2,"prices":3}',
   'The food alone is worth it. Walking past ancient ruins on the way to class never got old. Housing was cramped and the wifi in our apartment kept dropping.'),
  (6, 'rome', 'Fall 2023', 320, '{"food":5,"social":4,"education":3,"surroundings":5}',
   'Classes include a lot of site visits, which made history actually stick. Learning a bit of Italian before going helps a lot with daily life.'),
  (8, 'rome', 'Fall 2025', 16, '{"food":4,"dorm":3,"prices":3,"campus":3,"social":5}',
   'Our group traveled to a new city almost every other weekend since trains are cheap. Campus facilities are basic, so most studying happens in cafes.'),
  -- Dublin
  (2, 'dublin', 'Fall 2024', 90, '{"social":5,"education":4,"food":3,"surroundings":4}',
   'People are incredibly friendly and the social scene is lively. Weather is grey a lot but you get used to it. Classes were solid and well organized.'),
  (7, 'dublin', 'Fall 2025', 20, '{"social":5,"dorm":3,"prices":2,"campus":4}',
   'The campus has a big green space and plenty of student societies to join. Accommodation is expensive and hard to find off campus, so take the housing offered.'),
  (9, 'dublin', 'Fall 2023', 340, '{"surroundings":4,"food":3,"education":4,"social":4}',
   'Day trips to the coast and the countryside were the highlight. The city is walkable and compact. Lectures are bigger than I expected.'),
  -- Madrid
  (2, 'madrid', 'Fall 2025', 25, '{"food":5,"prices":4,"social":5,"surroundings":4}',
   'Dinner at ten at night took some getting used to. Food is affordable and amazing, and the city is packed with things to do on weekends.'),
  (4, 'madrid', 'Fall 2024', 400, '{"food":4,"education":4,"prices":4,"dorm":3}',
   'Taking Spanish alongside my regular courses meant I was using it every day. Classes are small and the campus is easy to get to by metro.'),
  (8, 'madrid', 'Fall 2023', 760, '{"surroundings":4,"social":4,"prices":4,"food":5}',
   'September was still hot, so plan to rest midday like the locals. Parks and plazas are full of people every evening. Great value compared to other European cities.'),
  -- Thessaloniki
  (10, 'thessaloniki', 'Fall 2024', 380, '{"surroundings":5,"food":5,"education":4,"prices":4}',
   'Thessaloniki is a lively student city right on the waterfront. Food is fresh and cheap, and day trips to beaches and historical sites are easy to plan.');

insert into public.user_locations (user_id, location_id, first_term)
select ('00000000-0000-0000-0000-00000000a' || lpad(s.n::text, 3, '0'))::uuid, l.id, s.term
from seed_reviews s
join public.locations l on l.slug = s.slug
on conflict do nothing;

insert into public.reviews (user_id, location_id, attended_term, comment, status, created_at, updated_at)
select ('00000000-0000-0000-0000-00000000a' || lpad(s.n::text, 3, '0'))::uuid, l.id, '', s.comment, 'approved',
       now() - make_interval(days => s.days_ago), now() - make_interval(days => s.days_ago)
from seed_reviews s
join public.locations l on l.slug = s.slug
on conflict (user_id, location_id) do nothing;

insert into public.review_ratings (review_id, category, stars)
select r.id, kv.key::public.rating_category, kv.value::smallint
from seed_reviews s
join public.locations l on l.slug = s.slug
join public.reviews r on r.user_id = ('00000000-0000-0000-0000-00000000a' || lpad(s.n::text, 3, '0'))::uuid
                     and r.location_id = l.id
cross join lateral jsonb_each_text(s.ratings) as kv
on conflict do nothing;

drop table seed_reviews;
