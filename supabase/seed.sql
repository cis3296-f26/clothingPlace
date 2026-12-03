-- ===== BLOCK 1: USERS =====
-- We insert into auth.users (the login system). A trigger automatically
-- creates each person's public.profiles row — so we never touch profiles directly
-- Vendors get "role":"vendor"; shoppers get no role (defaults to shopper)

insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at
) values
  -- Jordan — vendor (indie label)
  ('00000000-0000-0000-0000-000000000000', '11111111-1111-1111-1111-111111111111',
   'authenticated', 'authenticated', 'jordan@example.com',
   extensions.crypt('password123', extensions.gen_salt('bf')), now(),
   '{"provider":"email","providers":["email"]}',
   '{"display_name":"Jordan","role":"vendor"}', now(), now()),

  -- Priya — vendor (South Philly boutique)
  ('00000000-0000-0000-0000-000000000000', '22222222-2222-2222-2222-222222222222',
   'authenticated', 'authenticated', 'priya@example.com',
   extensions.crypt('password123', extensions.gen_salt('bf')), now(),
   '{"provider":"email","providers":["email"]}',
   '{"display_name":"Priya","role":"vendor"}', now(), now()),

  -- Maya — shopper (Temple student)
  ('00000000-0000-0000-0000-000000000000', '33333333-3333-3333-3333-333333333333',
   'authenticated', 'authenticated', 'maya@example.com',
   extensions.crypt('password123', extensions.gen_salt('bf')), now(),
   '{"provider":"email","providers":["email"]}',
   '{"display_name":"Maya"}', now(), now()),

  -- Andre — shopper (new to Philly)
  ('00000000-0000-0000-0000-000000000000', '44444444-4444-4444-4444-444444444444',
   'authenticated', 'authenticated', 'andre@example.com',
   extensions.crypt('password123', extensions.gen_salt('bf')), now(),
   '{"provider":"email","providers":["email"]}',
   '{"display_name":"Andre"}', now(), now());

-- Identities — lets these users actually log in from the app.
insert into auth.identities (provider_id, user_id, identity_data, provider,
                             last_sign_in_at, created_at, updated_at)
select u.id::text, u.id,
       jsonb_build_object('sub', u.id::text, 'email', u.email, 'email_verified', true),
       'email', now(), now(), now()
from auth.users u;

-- ===== BLOCK 2: CATEGORIES & STYLE TAGS =====
-- Simple label tables. Categories can nest via parent_id (e.g. T-Shirts under Tops)
-- Fixed UUIDs so products can reference them by a readable id later

-- Top-level categories
insert into public.categories (id, name, slug, parent_id) values
  ('c0000000-0000-0000-0000-000000000001', 'Tops',        'tops',        null),
  ('c0000000-0000-0000-0000-000000000002', 'Bottoms',     'bottoms',     null),
  ('c0000000-0000-0000-0000-000000000003', 'Outerwear',   'outerwear',   null),
  ('c0000000-0000-0000-0000-000000000004', 'Accessories', 'accessories', null);

-- A couple of nested sub-categories (parent_id points at a top-level category)
insert into public.categories (id, name, slug, parent_id) values
  ('c0000000-0000-0000-0000-000000000005', 'T-Shirts', 't-shirts', 'c0000000-0000-0000-0000-000000000001'),
  ('c0000000-0000-0000-0000-000000000006', 'Jeans',    'jeans',    'c0000000-0000-0000-0000-000000000002');

-- Style tags (used by the quiz + recommendations)
insert into public.style_tags (id, name, slug) values
  ('57000000-0000-0000-0000-000000000001', 'Streetwear',   'streetwear'),
  ('57000000-0000-0000-0000-000000000002', 'Minimalist',   'minimalist'),
  ('57000000-0000-0000-0000-000000000003', 'Vintage',      'vintage'),
  ('57000000-0000-0000-0000-000000000004', 'Workwear',     'workwear'),
  ('57000000-0000-0000-0000-000000000005', 'Formal',       'formal'),
  ('57000000-0000-0000-0000-000000000006', 'Casual',       'casual');

  -- ===== BLOCK 3: VENDORS =====
-- A vendor is a brand owned by a vendor-role user (owner_id -> profiles.id)
-- Real Philadelphia neighborhoods + coordinates so local discovery works

insert into public.vendors (id, owner_id, name, slug, bio, neighborhood, logo_path, lat, lng) values
  -- Jordan's indie label
  ('d0000000-0000-0000-0000-000000000001',
   '11111111-1111-1111-1111-111111111111',
   'Jordan Made', 'jordan-made',
   'Small-batch streetwear designed and sewn in Philadelphia.',
   'Fishtown', null, 39.9700, -75.1300),

  -- Priya's boutique
  ('d0000000-0000-0000-0000-000000000002',
   '22222222-2222-2222-2222-222222222222',
   'Priya Basics', 'priya-basics',
   'Everyday basics and workwear from a South Philly boutique.',
   'South Philadelphia', null, 39.9330, -75.1670);
   -- ===== BLOCK 4: PRODUCTS =====
-- Each product belongs to a vendor and (optionally) a category
-- No price here — price/stock live on product_variants (next block)
-- Vendor IDs: Jordan Made = d...01, Priya Basics = d...02

insert into public.products (id, vendor_id, category_id, name, description) values
  -- Jordan Made (streetwear)
  ('b0000000-0000-0000-0000-000000000001',
   'd0000000-0000-0000-0000-000000000001', 'c0000000-0000-0000-0000-000000000005',
   'Heavyweight Boxy Tee', 'Oversized heavyweight cotton tee with a boxy fit.'),

  ('b0000000-0000-0000-0000-000000000002',
   'd0000000-0000-0000-0000-000000000001', 'c0000000-0000-0000-0000-000000000003',
   'Patchwork Hoodie', 'Hand-finished hoodie made from reclaimed fabric.'),

  ('b0000000-0000-0000-0000-000000000003',
   'd0000000-0000-0000-0000-000000000001', 'c0000000-0000-0000-0000-000000000002',
   'Wide-Leg Cargo', 'Relaxed wide-leg cargo pants with roomy pockets.'),

  -- Priya Basics (basics + workwear)
  ('b0000000-0000-0000-0000-000000000004',
   'd0000000-0000-0000-0000-000000000002', 'c0000000-0000-0000-0000-000000000005',
   'Everyday Crew Tee', 'Soft cotton crewneck tee in a classic fit.'),

  ('b0000000-0000-0000-0000-000000000005',
   'd0000000-0000-0000-0000-000000000002', 'c0000000-0000-0000-0000-000000000006',
   'Canvas Work Jacket', 'Durable cotton canvas chore jacket for everyday wear.'),

  ('b0000000-0000-0000-0000-000000000006',
   'd0000000-0000-0000-0000-000000000002', 'c0000000-0000-0000-0000-000000000006',
   'Straight-Leg Jean', 'Mid-weight denim in a timeless straight cut.');

   -- ===== BLOCK 5: VARIANTS =====
-- One row per size+color of a product. price_cents is CENTS (2800 = $28.00)
-- Each product needs at least one variant or it has no price to show
-- Product IDs: b...01 Boxy Tee, 02 Hoodie, 03 Cargo, 04 Crew Tee, 05 Work Jacket, 06 Jean

insert into public.product_variants (id, product_id, size, color, sku, price_cents, stock_qty) values
  -- Heavyweight Boxy Tee ($38)
  ('a0000000-0000-0000-0000-000000000001', 'b0000000-0000-0000-0000-000000000001', 'M', 'Black', 'JM-TEE-M-BLK', 3800, 12),
  ('a0000000-0000-0000-0000-000000000002', 'b0000000-0000-0000-0000-000000000001', 'L', 'Black', 'JM-TEE-L-BLK', 3800, 8),
  ('a0000000-0000-0000-0000-000000000003', 'b0000000-0000-0000-0000-000000000001', 'M', 'Bone',  'JM-TEE-M-BON', 3800, 5),

  -- Patchwork Hoodie ($95)
  ('a0000000-0000-0000-0000-000000000004', 'b0000000-0000-0000-0000-000000000002', 'M', 'Multi', 'JM-HOOD-M', 9500, 4),
  ('a0000000-0000-0000-0000-000000000005', 'b0000000-0000-0000-0000-000000000002', 'L', 'Multi', 'JM-HOOD-L', 9500, 3),

  -- Wide-Leg Cargo ($72)
  ('a0000000-0000-0000-0000-000000000006', 'b0000000-0000-0000-0000-000000000003', '32', 'Olive', 'JM-CARGO-32', 7200, 6),
  ('a0000000-0000-0000-0000-000000000007', 'b0000000-0000-0000-0000-000000000003', '34', 'Olive', 'JM-CARGO-34', 7200, 6),

  -- Everyday Crew Tee ($24)
  ('a0000000-0000-0000-0000-000000000008', 'b0000000-0000-0000-0000-000000000004', 'S', 'White', 'PB-CREW-S-WHT', 2400, 20),
  ('a0000000-0000-0000-0000-000000000009', 'b0000000-0000-0000-0000-000000000004', 'M', 'White', 'PB-CREW-M-WHT', 2400, 20),
  ('a0000000-0000-0000-0000-000000000010', 'b0000000-0000-0000-0000-000000000004', 'M', 'Navy',  'PB-CREW-M-NVY', 2400, 15),

  -- Canvas Work Jacket ($128)
  ('a0000000-0000-0000-0000-000000000011', 'b0000000-0000-0000-0000-000000000005', 'M', 'Tan', 'PB-JACK-M-TAN', 12800, 5),
  ('a0000000-0000-0000-0000-000000000012', 'b0000000-0000-0000-0000-000000000005', 'L', 'Tan', 'PB-JACK-L-TAN', 12800, 4),

  -- Straight-Leg Jean ($89)
  ('a0000000-0000-0000-0000-000000000013', 'b0000000-0000-0000-0000-000000000006', '30', 'Indigo', 'PB-JEAN-30', 8900, 7),
  ('a0000000-0000-0000-0000-000000000014', 'b0000000-0000-0000-0000-000000000006', '32', 'Indigo', 'PB-JEAN-32', 8900, 7);

-- ===== BLOCK 6: PRODUCT STYLE TAGS =====
-- Links products to style tags (many-to-many). Powers filtering + recommendations
-- Style tag IDs: 57...01 Streetwear, 02 Minimalist, 03 Vintage, 04 Workwear, 05 Formal, 06 Casual

insert into public.product_style_tags (product_id, style_tag_id) values
  -- Boxy Tee -> Streetwear, Minimalist
  ('b0000000-0000-0000-0000-000000000001', '57000000-0000-0000-0000-000000000001'),
  ('b0000000-0000-0000-0000-000000000001', '57000000-0000-0000-0000-000000000002'),
  -- Patchwork Hoodie -> Streetwear, Vintage
  ('b0000000-0000-0000-0000-000000000002', '57000000-0000-0000-0000-000000000001'),
  ('b0000000-0000-0000-0000-000000000002', '57000000-0000-0000-0000-000000000003'),
  -- Wide-Leg Cargo -> Streetwear, Workwear
  ('b0000000-0000-0000-0000-000000000003', '57000000-0000-0000-0000-000000000001'),
  ('b0000000-0000-0000-0000-000000000003', '57000000-0000-0000-0000-000000000004'),
  -- Everyday Crew Tee -> Minimalist, Casual
  ('b0000000-0000-0000-0000-000000000004', '57000000-0000-0000-0000-000000000002'),
  ('b0000000-0000-0000-0000-000000000004', '57000000-0000-0000-0000-000000000006'),
  -- Canvas Work Jacket -> Workwear, Casual
  ('b0000000-0000-0000-0000-000000000005', '57000000-0000-0000-0000-000000000004'),
  ('b0000000-0000-0000-0000-000000000005', '57000000-0000-0000-0000-000000000006'),
  -- Straight-Leg Jean -> Minimalist, Workwear
  ('b0000000-0000-0000-0000-000000000006', '57000000-0000-0000-0000-000000000002'),
  ('b0000000-0000-0000-0000-000000000006', '57000000-0000-0000-0000-000000000004');

  -- ===== BLOCK 7: SHOPPER STYLE PREFERENCES =====
-- Gives shoppers style tastes (as if they finished the quiz)
-- This is what the recommendation feature matches products against
-- Maya = 3333..., Andre = 4444...

insert into public.profile_style_tags (profile_id, style_tag_id, weight) values
  -- Maya likes Streetwear + Vintage
  ('33333333-3333-3333-3333-333333333333', '57000000-0000-0000-0000-000000000001', 2),
  ('33333333-3333-3333-3333-333333333333', '57000000-0000-0000-0000-000000000003', 1),
  -- Andre likes Minimalist + Workwear
  ('44444444-4444-4444-4444-444444444444', '57000000-0000-0000-0000-000000000002', 2),
  ('44444444-4444-4444-4444-444444444444', '57000000-0000-0000-0000-000000000004', 1);

  