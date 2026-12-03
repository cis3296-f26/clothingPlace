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

-- Products
-- One row per product here, then the inserts below expand it into a product,
-- its size/color variants, its photos, and its tags. Colors with spaces need quotes.

create temp table _spec (
  slug text, vendor_slug text, category_slug text,
  name text, description text, price_cents int,
  sizes text[], colors text[], tags text[], images text[]
) on commit drop;

insert into _spec values
  ('washed-denim-jacket', 'fishtown-thread', 'outerwear', 'Washed Denim Jacket',
   'Boxy trucker cut from deadstock denim, washed until it feels like it has been yours for years.',
   7800, '{S,M,L,XL}', '{Indigo,"Washed Black"}', '{vintage,workwear}', '{1543076447-215ad9ba6923}'),
  ('canvas-chore-coat', 'fishtown-thread', 'outerwear', 'Canvas Chore Coat',
   'Twelve-ounce canvas with deep pockets and rivets where they matter. Softens after a month of wear.',
   12500, '{S,M,L,XL}', '{Tobacco,Olive}', '{workwear,vintage}', '{1591047139829-d91aecb6caea}'),
  ('reworked-carpenter-pant', 'fishtown-thread', 'bottoms', 'Reworked Carpenter Pant',
   'Vintage work pants taken in at the waist with a hammer loop left where it was.',
   7200, '{28,30,32,34,36}', '{Olive,"Faded Indigo"}', '{workwear,vintage}', '{1624378439575-d8705ad7ae80}'),
  ('corduroy-overshirt', 'fishtown-thread', 'outerwear', 'Corduroy Overshirt',
   'Eight-wale corduroy with a boxy body, warm enough to wear as a jacket until about November.',
   5900, '{S,M,L,XL}', '{Brown,Olive}', '{vintage}', '{1564859228273-274232fdb516}'),
  ('selvedge-work-shirt', 'fishtown-thread', 'tops', 'Selvedge Work Shirt',
   'Heavy cotton chambray with a selvedge edge left visible on the inside placket.',
   6800, '{S,M,L,XL}', '{Indigo,Natural}', '{workwear,vintage}', '{1602810318383-e386cc2a3ccf}'),
  ('bandana-hem-tee', 'fishtown-thread', 'tops', 'Bandana Hem Tee',
   'Tee cut short at the hem and finished with a bandana panel from a 1970s print run.',
   3400, '{S,M,L,XL,XXL}', '{White,"Faded Red"}', '{vintage,streetwear}', '{1620799140408-edc6dcb6d633}'),
  ('waxed-canvas-tote', 'fishtown-thread', 'accessories', 'Waxed Canvas Tote',
   'Waxed canvas with leather handles, stiff at first and soft after a season of groceries.',
   4800, '{One Size}', '{Tan,Black}', '{workwear,handmade}', '{1594633312681-425c7b97ccd1}'),

  ('essential-oxford-shirt', 'priya-basics', 'tops', 'Essential Oxford Shirt',
   'Soft-washed oxford that works under a blazer and still looks fine rumpled on a Saturday.',
   5400, '{XS,S,M,L,XL}', '{White,Blue}', '{minimalist,workwear}', '{1596755094514-f87e34085b2c}'),
  ('tailored-wide-leg-trouser', 'priya-basics', 'bottoms', 'Tailored Wide-Leg Trouser',
   'High waist, deep pleat, and a hem that falls clean without needing a tailor.',
   6600, '{XS,S,M,L,XL}', '{Black,Charcoal}', '{minimalist,workwear}', '{1517445312882-bc9910d016b7}'),
  ('cropped-knit-cardigan', 'priya-basics', 'tops', 'Cropped Knit Cardigan',
   'Fine cotton knit that hits right at the waistband, light enough for an office in summer.',
   6200, '{XS,S,M,L}', '{Oatmeal,Navy}', '{minimalist}', '{1626497764746-6dc36546b388}'),
  ('silk-touch-shell-blouse', 'priya-basics', 'tops', 'Silk-Touch Shell Blouse',
   'Washable weave that reads like silk but survives a washing machine.',
   4200, '{XS,S,M,L,XL}', '{Ivory,Sage}', '{minimalist,preppy}', '{1483985988355-763728e1935b}'),
  ('midi-wrap-skirt', 'priya-basics', 'dresses', 'Midi Wrap Skirt',
   'True wrap with a generous overlap, so it stays closed when you sit down.',
   5800, '{XS,S,M,L}', '{Black,Camel}', '{minimalist,workwear}', '{1560243563-062bfc001d68}'),
  ('everyday-crew-tee', 'priya-basics', 'tops', 'Everyday Crew Tee',
   'Midweight cotton that holds its shape past the tenth wash. The one I restock first.',
   2800, '{XS,S,M,L,XL,XXL}', '{White,Black,Grey}', '{minimalist}', '{1521572163474-6864f9cf17ab}'),
  ('soft-shoulder-blazer', 'priya-basics', 'outerwear', 'Soft-Shoulder Blazer',
   'Unstructured stretch blazer with no shoulder pad, for people who hate shoulder pads.',
   11800, '{XS,S,M,L,XL}', '{Navy,Black}', '{workwear,minimalist}', '{1509319117193-57bab727e09d}'),

  ('linen-button-up', 'manayunk-minimal', 'tops', 'Linen Button-Up Shirt',
   'European linen with a relaxed body. Creases are part of the deal.',
   5400, '{S,M,L,XL}', '{White,Beige}', '{minimalist}', '{1602293589930-45aad59ba3ab}'),
  ('relaxed-poplin-trouser', 'manayunk-minimal', 'bottoms', 'Relaxed Poplin Trouser',
   'Cotton poplin with an elastic back waistband, so sizing stays forgiving.',
   6900, '{XS,S,M,L,XL}', '{Stone,Black}', '{minimalist}', '{1490481651871-ab68de25d43d}'),
  ('merino-crew-sweater', 'manayunk-minimal', 'tops', 'Merino Crew Sweater',
   'Fourteen-gauge merino, fine enough to layer under a coat without bulk.',
   8900, '{S,M,L,XL}', '{Charcoal,Oatmeal}', '{minimalist,preppy}', '{1434389677669-e08b4cac3105}'),
  ('boxy-cotton-overshirt', 'manayunk-minimal', 'outerwear', 'Boxy Cotton Overshirt',
   'Dense cotton twill with a straight hem. Cut short so it sits above a trouser waist.',
   7400, '{S,M,L,XL}', '{Ecru,Navy}', '{minimalist}', '{1445205170230-053b83016050}'),
  ('straight-leg-crop-jean', 'manayunk-minimal', 'bottoms', 'Straight-Leg Crop Jean',
   'Non-stretch denim with a cropped hem that shows a little ankle.',
   7200, '{24,26,28,30,32}', '{"Light Wash","Mid Wash"}', '{minimalist,vintage}', '{1576995853123-5a10305d93c0}'),
  ('ribbed-knit-beanie', 'manayunk-minimal', 'accessories', 'Ribbed Knit Beanie',
   'Lambswool rib that does not stretch out by February.',
   2200, '{One Size}', '{Black,Grey,Cream}', '{minimalist,streetwear}', '{1544022613-e87ca75a784a}'),

  ('oversized-graphic-tee', 'south-street-basics', 'tops', 'Oversized Graphic Tee',
   'Heavyweight cotton with a screen print that cracks the right way after a few washes.',
   3200, '{S,M,L,XL,XXL}', '{Black,White}', '{streetwear}', '{1576871337622-98d48d1cf531}'),
  ('heavyweight-fleece-hoodie', 'south-street-basics', 'tops', 'Heavyweight Fleece Hoodie',
   'Brushed fleece at fourteen ounces, with a hood that actually stays up.',
   4800, '{S,M,L,XL,XXL}', '{Black,Grey,Navy}', '{streetwear,athleisure}', '{1556821840-3a63f95609a7}'),
  ('fleece-jogger-sweatpant', 'south-street-basics', 'bottoms', 'Fleece Jogger Sweatpant',
   'Tapered leg with a cuff that holds, matched to the hoodie fleece.',
   4200, '{S,M,L,XL,XXL}', '{Black,"Heather Grey"}', '{athleisure,streetwear}', '{1554568218-0f1715e72254}'),
  ('quilted-liner-jacket', 'south-street-basics', 'outerwear', 'Quilted Liner Jacket',
   'Diamond-quilted shell that works alone in October and under a coat in January.',
   12800, '{S,M,L,XL}', '{Black,Olive}', '{streetwear,workwear}', '{1525507119028-ed4c629a60a3}'),
  ('boxy-crop-hoodie', 'south-street-basics', 'tops', 'Boxy Crop Hoodie',
   'Cropped to the waist with dropped shoulders, cut from the same fleece as the full length.',
   4600, '{XS,S,M,L}', '{Lilac,Black}', '{y2k,streetwear}', '{1542060748-10c28b62716f}'),
  ('low-rise-cargo-pant', 'south-street-basics', 'bottoms', 'Low-Rise Cargo Pant',
   'Low rise, wide leg, and six pockets that are all actually usable.',
   5400, '{XS,S,M,L,XL}', '{Khaki,Black}', '{y2k,streetwear}', '{1552374196-c4e7ffc6e126}'),
  ('retro-track-jacket', 'south-street-basics', 'outerwear', 'Retro Track Jacket',
   'Two-tone nylon with a full zip and a collar that stands up on its own.',
   7800, '{S,M,L,XL}', '{Blue,Cream}', '{y2k,athleisure}', '{1519058082700-08a0b56da9b4}'),
  ('technical-shell-anorak', 'south-street-basics', 'outerwear', 'Technical Shell Anorak',
   'Sealed seams and a taped half zip. Keeps rain out and still packs down to nothing.',
   14800, '{S,M,L,XL}', '{Black,Slate}', '{techwear,streetwear}', '{1608063615781-e2ef8c73d114}'),

  ('hand-dyed-crewneck', 'cedar-park-cloth', 'tops', 'Hand-Dyed Crewneck',
   'Dyed in small batches in a stock pot, so no two come out the same shade.',
   6400, '{S,M,L,XL}', '{Indigo,"Faded Clay"}', '{handmade,boho}', '{1487222477894-8943e31ef7b2}'),
  ('shibori-band-tee', 'cedar-park-cloth', 'tops', 'Shibori Band Tee',
   'Bound and dyed by hand, with the pattern marks left where the ties were.',
   3800, '{S,M,L,XL}', '{Indigo,Charcoal}', '{handmade}', '{1475180098004-ca77a66827be}'),
  ('naturally-dyed-silk-scarf', 'cedar-park-cloth', 'accessories', 'Naturally Dyed Silk Scarf',
   'Dyed with madder root and onion skin, with the unevenness that comes with it.',
   3600, '{One Size}', '{Madder,Sage}', '{handmade,boho}', '{1495121605193-b116b5b9c5fe}'),
  ('patchwork-midi-dress', 'cedar-park-cloth', 'dresses', 'Patchwork Midi Dress',
   'Cut from scraps of past dye runs, pieced until the panels line up.',
   9800, '{XS,S,M,L}', '{"Multi Earth"}', '{boho,handmade}', '{1503341504253-dff4815485f1}'),
  ('hand-knit-sweater-vest', 'cedar-park-cloth', 'tops', 'Hand-Knit Sweater Vest',
   'Knitted on a machine I run myself, finished by hand at the neck and arms.',
   8200, '{S,M,L,XL}', '{Oatmeal,Rust}', '{handmade,boho}', '{1516762689617-e1cffcef479d}'),
  ('clay-dyed-maxi-skirt', 'cedar-park-cloth', 'dresses', 'Clay-Dyed Maxi Skirt',
   'Cotton voile dyed to a warm clay, with a hem that moves when you walk.',
   6200, '{XS,S,M,L}', '{Clay,Sand}', '{boho,handmade}', '{1523381210434-271e8be1f52b}'),

  ('straight-leg-denim', 'northern-liberties-denim', 'bottoms', 'Straight-Leg Denim Jeans',
   'Rigid denim with a straight leg from hip to hem. Breaks in fast and stays there.',
   8800, '{28,30,32,34,36}', '{"Light Wash","Dark Wash"}', '{vintage,minimalist}', '{1578587018452-892bacefd3f2}'),
  ('rigid-denim-trucker', 'northern-liberties-denim', 'outerwear', 'Rigid Denim Trucker Jacket',
   'Unwashed indigo that fades to your shape. Stiff for two weeks, then perfect.',
   11200, '{S,M,L,XL}', '{"Raw Indigo","Washed Black"}', '{vintage,workwear}', '{1600185365483-26d7a4cc7519}'),
  ('high-rise-stovepipe-jean', 'northern-liberties-denim', 'bottoms', 'High-Rise Stovepipe Jean',
   'Sits at the natural waist with a straight stovepipe leg. The cut I fit most often.',
   9200, '{24,26,28,30,32}', '{"Rinse Wash"}', '{vintage,minimalist}', '{1595341888016-a392ef81b7de}'),
  ('denim-chore-shirt', 'northern-liberties-denim', 'tops', 'Denim Chore Shirt',
   'Lightweight indigo chambray with patch pockets and a straight hem.',
   7600, '{S,M,L,XL}', '{Indigo,Stone}', '{workwear,vintage}', '{1517841905240-472988babdf9}'),
  ('denim-mini-skirt', 'northern-liberties-denim', 'dresses', 'Denim Mini Skirt',
   'A-line mini with a raw hem, cut from offcuts of the stovepipe run.',
   5800, '{XS,S,M,L}', '{"Mid Wash","Washed Black"}', '{y2k,vintage}', '{1509631179647-0177331693ae}'),
  ('upcycled-denim-tote', 'northern-liberties-denim', 'accessories', 'Upcycled Denim Tote',
   'Sewn from returns and offcuts, so the panel layout changes with every bag.',
   4400, '{One Size}', '{Indigo Patchwork}', '{handmade,streetwear}', '{1496747611176-843222e1e57c}'),

  ('structured-interview-blazer', 'temple-professional', 'outerwear', 'Structured Interview Blazer',
   'Light shoulder structure and a clean front, cut to read sharp on a video call.',
   12800, '{XS,S,M,L,XL}', '{Navy,Charcoal}', '{workwear,preppy}', '{1485462537746-965f33f7f6a7}'),
  ('non-iron-dress-shirt', 'temple-professional', 'tops', 'Non-Iron Dress Shirt',
   'Comes out of a dorm dryer ready to wear, which is the whole point.',
   5400, '{S,M,L,XL}', '{White,Blue}', '{preppy,workwear}', '{1550614000-4895a10e1bfd}'),
  ('tapered-dress-pant', 'temple-professional', 'bottoms', 'Tapered Dress Pant',
   'Stretch twill with a crease that holds through a full day of walking to class.',
   6200, '{28,30,32,34,36}', '{Black,Navy}', '{workwear,preppy}', '{1544441893-675973e31985}'),
  ('pleated-a-line-skirt', 'temple-professional', 'dresses', 'Pleated A-Line Skirt',
   'Knife pleats in a matte weave, sitting just below the knee.',
   5200, '{XS,S,M,L,XL}', '{Navy,Black}', '{preppy,workwear}', '{1567401893414-76b7b1e5a7a5}'),
  ('knit-polo', 'temple-professional', 'tops', 'Knit Polo Shirt',
   'Sweater-knit polo with a soft collar, dressy enough for an interview without a jacket.',
   4600, '{S,M,L,XL}', '{Navy,Sage}', '{preppy,minimalist}', '{1584917865442-de89df76afd3}'),
  ('leather-penny-loafer', 'temple-professional', 'footwear', 'Leather Penny Loafer',
   'Blake-stitched leather with a rubber topsole, so it grips a wet campus sidewalk.',
   11800, '{8,9,10,11,12}', '{Black,Brown}', '{preppy,minimalist}', '{1591195853828-11db59a44f6b}'),
  ('wool-blend-topcoat', 'temple-professional', 'outerwear', 'Wool-Blend Topcoat',
   'Single-breasted and long enough to cover a blazer without swallowing it.',
   16800, '{S,M,L,XL}', '{Camel,Charcoal}', '{workwear,minimalist}', '{1598032895397-b9472444bf93}');

insert into public.products (id, vendor_id, category_id, name, description)
select
  md5('product:' || s.slug)::uuid,
  md5('vendor:' || s.vendor_slug)::uuid,
  md5('category:' || s.category_slug)::uuid,
  s.name,
  s.description
from _spec s;

-- One row per size and color, with extended sizes costing a little more.
insert into public.product_variants (product_id, size, color, sku, price_cents, stock_qty)
select
  md5('product:' || s.slug)::uuid,
  sz.size,
  cl.color,
  upper(left(s.slug, 3)) || '-' || upper(left(replace(cl.color, ' ', ''), 2)) || '-' || sz.size,
  s.price_cents
    + case when sz.size = 'XL' then 200 when sz.size = 'XXL' then 400 else 0 end,
  case
    when r.h % 13 = 0 then 0
    when r.h % 7 = 0 then 1 + r.h % 2
    else 3 + r.h % 10
  end
from _spec s
cross join lateral unnest(s.sizes) as sz (size)
cross join lateral unnest(s.colors) as cl (color)
cross join lateral (
  select ('x' || substr(md5(s.slug || sz.size || cl.color), 1, 6))::bit(24)::int as h
) as r;

insert into public.product_images (product_id, storage_path, position)
select
  md5('product:' || s.slug)::uuid,
  'https://images.unsplash.com/photo-' || img.photo_id || '?w=600&h=800&fit=crop&q=80',
  img.ord - 1
from _spec s
cross join lateral unnest(s.images) with ordinality as img (photo_id, ord);

insert into public.product_style_tags (product_id, style_tag_id)
select distinct
  md5('product:' || s.slug)::uuid,
  md5('style:' || t.tag)::uuid
from _spec s
cross join lateral unnest(s.tags) as t (tag);

-- Shoppers: style tags stand in for a completed quiz, and weight marks their favorite.

update public.profiles set style_quiz_completed = true
where role = 'shopper';

insert into public.profile_style_tags (profile_id, style_tag_id, weight)
select
  md5('user:' || s.email)::uuid,
  md5('style:' || s.tag)::uuid,
  s.weight
from (values
  ('maya.chen@example.com',        'streetwear', 3),
  ('maya.chen@example.com',        'vintage',    2),
  ('maya.chen@example.com',        'y2k',        1),
  ('denise.whitfield@example.com', 'minimalist', 3),
  ('denise.whitfield@example.com', 'preppy',     2),
  ('andre.boateng@example.com',    'minimalist', 3),
  ('andre.boateng@example.com',    'workwear',   2),
  ('andre.boateng@example.com',    'techwear',   1),
  ('marcus.ellis@example.com',     'streetwear', 3),
  ('marcus.ellis@example.com',     'vintage',    2),
  ('marcus.ellis@example.com',     'handmade',   1)
) as s (email, tag, weight);

commit;
