-- Demo data for local development, run by `supabase db reset`.
-- ids come from a natural key so rows join by slug instead of literal uuids.

begin;

-- Profiles go with auth.users, so they aren't listed here.

truncate table
  public.product_style_tags,
  public.product_images,
  public.product_variants,
  public.products,
  public.vendors,
  public.categories,
  public.style_tags
  restart identity cascade;

-- Delete, not truncate, because restart identity needs ownership of the auth sequences.
delete from auth.users;

-- Accounts: don't insert profiles directly, the trigger builds them from raw_user_meta_data, and every password is "password123".

insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  -- GoTrue wants empty strings here, not nulls
  confirmation_token, recovery_token, email_change_token_new, email_change
)
select
  '00000000-0000-0000-0000-000000000000',
  md5('user:' || u.email)::uuid,
  'authenticated',
  'authenticated',
  u.email,
  extensions.crypt('password123', extensions.gen_salt('bf')),
  u.joined_at,
  '{"provider":"email","providers":["email"]}',
  jsonb_build_object('display_name', u.display_name, 'role', u.role),
  u.joined_at,
  u.joined_at,
  '', '', '', ''
from (values
  ('maya.chen@example.com',       'Maya Chen',        'shopper', timestamptz '2025-09-14 18:22:00+00'),
  ('denise.whitfield@example.com','Denise Whitfield', 'shopper', timestamptz '2025-11-02 15:10:00+00'),
  ('andre.boateng@example.com',   'Andre Boateng',    'shopper', timestamptz '2026-01-19 21:45:00+00'),
  ('marcus.ellis@example.com',    'Marcus Ellis',     'shopper', timestamptz '2026-03-07 17:05:00+00'),
  -- One owner per vendor in step 4
  ('jordan.reyes@example.com',    'Jordan Reyes',     'vendor',  timestamptz '2025-06-21 14:00:00+00'),
  ('priya.raman@example.com',     'Priya Raman',      'vendor',  timestamptz '2025-07-08 16:30:00+00'),
  ('theo.brandt@example.com',     'Theo Brandt',      'vendor',  timestamptz '2025-08-30 19:15:00+00'),
  ('nadia.okafor@example.com',    'Nadia Okafor',     'vendor',  timestamptz '2025-10-11 13:40:00+00'),
  ('ellis.marchetti@example.com', 'Ellis Marchetti',  'vendor',  timestamptz '2025-12-05 20:05:00+00'),
  ('ruth.delgado@example.com',    'Ruth Delgado',     'vendor',  timestamptz '2026-02-14 12:25:00+00'),
  ('simone.whitaker@example.com', 'Simone Whitaker',  'vendor',  timestamptz '2026-04-02 18:50:00+00')
) as u (email, display_name, role, joined_at);

-- No identity row, no app sign-in.
insert into auth.identities (
  provider_id, user_id, identity_data, provider,
  last_sign_in_at, created_at, updated_at
)
select
  u.id::text,
  u.id,
  jsonb_build_object('sub', u.id::text, 'email', u.email, 'email_verified', true),
  'email',
  u.updated_at,
  u.created_at,
  u.updated_at
from auth.users u;

-- Categories: the top-level names are quiz category ids, and products attach to these, never the children.

insert into public.categories (id, name, slug, parent_id)
select md5('category:' || c.slug)::uuid, c.name, c.slug, null
from (values
  ('Tops',        'tops'),
  ('Bottoms',     'bottoms'),
  ('Outerwear',   'outerwear'),
  ('Dresses',     'dresses'),
  ('Footwear',    'footwear'),
  ('Accessories', 'accessories')
) as c (name, slug);

insert into public.categories (id, name, slug, parent_id)
select
  md5('category:' || c.slug)::uuid,
  c.name,
  c.slug,
  md5('category:' || c.parent_slug)::uuid
from (values
  ('T-Shirts & Tanks',   't-shirts',   'tops'),
  ('Knitwear',           'knitwear',   'tops'),
  ('Jeans',              'jeans',      'bottoms'),
  ('Trousers',           'trousers',   'bottoms'),
  ('Jackets',            'jackets',    'outerwear'),
  ('Skirts',             'skirts',     'dresses'),
  ('Sneakers',           'sneakers',   'footwear'),
  ('Hats & Caps',        'hats',       'accessories'),
  ('Bags',               'bags',       'accessories'),
  ('Jewelry',            'jewelry',    'accessories')
) as c (name, slug, parent_slug);

-- Style tags: these slugs are quiz style ids, so don't rename them.

insert into public.style_tags (id, name, slug)
select md5('style:' || s.slug)::uuid, s.name, s.slug
from (values
  ('Streetwear',  'streetwear'),
  ('Vintage',     'vintage'),
  ('Minimalist',  'minimalist'),
  ('Workwear',    'workwear'),
  ('Athleisure',  'athleisure'),
  ('Y2K',         'y2k'),
  ('Preppy',      'preppy'),
  ('Boho',        'boho'),
  ('Techwear',    'techwear'),
  ('Handmade',    'handmade')
) as s (name, slug);

-- Stores: owner_email must be a vendor account from above.

insert into public.vendors (id, owner_id, name, slug, bio, neighborhood, lat, lng)
select
  md5('vendor:' || v.slug)::uuid,
  md5('user:' || v.owner_email)::uuid,
  v.name,
  v.slug,
  v.bio,
  v.neighborhood,
  v.lat,
  v.lng
from (values
  ('fishtown-thread', 'jordan.reyes@example.com', 'Fishtown Thread Co.', 'Fishtown',
   'I rework vintage denim and canvas out of a spare room on Frankford Ave, mostly one jacket at a time.',
   39.9740, -75.1300),
  ('priya-basics', 'priya.raman@example.com', 'Priya Basics', 'South Philadelphia',
   'Everyday basics and soft workwear, cut in small runs so I can actually keep the sizes in stock.',
   39.9330, -75.1670),
  ('manayunk-minimal', 'theo.brandt@example.com', 'Manayunk Minimal', 'Manayunk',
   'Neutral pieces I wear myself, made in short runs with mills I can visit in person.',
   40.0260, -75.2230),
  ('south-street-basics', 'nadia.okafor@example.com', 'South Street Basics', 'Queen Village',
   'Heavyweight tees and fleece for people who live in the same three hoodies all winter.',
   39.9410, -75.1490),
  ('cedar-park-cloth', 'ellis.marchetti@example.com', 'Cedar Park Cloth', 'Cedar Park',
   'Small-batch hand-dyeing from my kitchen. Every piece comes out a little different and that is the point.',
   39.9540, -75.2320),
  ('northern-liberties-denim', 'ruth.delgado@example.com', 'Northern Liberties Denim', 'Northern Liberties',
   'Denim only. I fit everything on real people and keep the same five cuts for years at a time.',
   39.9620, -75.1400),
  ('temple-professional', 'simone.whitaker@example.com', 'Temple Professional Wear', 'Temple University',
   'Interview-ready pieces for students who need one good blazer and a shirt that survives a full day on campus.',
   39.9812, -75.1554)
) as v (slug, owner_email, name, neighborhood, bio, lat, lng);

commit;
