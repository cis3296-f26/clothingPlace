# clothingPlace

A marketplace for discovering independent clothing brands in Philadelphia, built
with Expo and Supabase.

Shoppers set up a style profile through a short quiz, browse a feed of local
brands, filter by size and price, save what they like, and open a product's
sizes and colors. Vendors get a profile and can publish listings.

## Stack

| | |
| --- | --- |
| App | Expo SDK 58, React Native 0.88, TypeScript |
| Backend | Supabase (Postgres, Auth, REST) |
| Local DB | Docker via the Supabase CLI |

## Requirements

- Node.js LTS
- Docker Desktop, running
- Supabase CLI: `brew install supabase/tap/supabase`
- Expo Go on a phone, or a browser for the web build

## Setup

```bash
git clone https://github.com/cis3296-f26/clothingPlace.git
cd clothingPlace

# Start Postgres, Auth, and Studio in Docker
supabase start

# Apply the schema, then seed the demo catalog
supabase db reset
```

`supabase db reset` prints the local API URL and anon key. Copy them into the app's
environment file:

```bash
cd mobile
cp .env.example .env
```

```
EXPO_PUBLIC_SUPABASE_URL=http://127.0.0.1:54321
EXPO_PUBLIC_SUPABASE_ANON_KEY=<anon key from supabase status>
```

Install and run:

```bash
npm install
npx expo start
```

Press `w` for the web build, or scan the QR code with Expo Go. On a phone,
`127.0.0.1` points at the phone itself, so set the URL to your machine's LAN
address instead, for example `http://192.168.1.190:54321`. Both devices must be on
the same Wi-Fi.

## Demo data

The seed creates 7 Philadelphia brands, 47 products, and 394 size and color
variants. Every account uses the password `password123`.

| Email | Role |
| --- | --- |
| maya.chen@example.com | shopper |
| denise.whitfield@example.com | shopper |
| andre.boateng@example.com | shopper |
| marcus.ellis@example.com | shopper |
| jordan.reyes@example.com | vendor, Fishtown Thread Co. |
| priya.raman@example.com | vendor, Priya Basics |
| theo.brandt@example.com | vendor, Manayunk Minimal |
| nadia.okafor@example.com | vendor, South Street Basics |
| ellis.marchetti@example.com | vendor, Cedar Park Cloth |
| ruth.delgado@example.com | vendor, Northern Liberties Denim |
| simone.whitaker@example.com | vendor, Temple Professional Wear |

Studio runs at <http://127.0.0.1:54323> for browsing the tables.

## Commands

Run from `mobile/`:

| Command | What it does |
| --- | --- |
| `npx expo start` | Dev server; press `w`, `i`, or `a` to open a target |
| `npx tsc --noEmit` | Typecheck |
| `npm test` | Catalog mapper and style quiz tests |
| `npx expo export` | Production bundle |

When you are done for the day:

```bash
supabase stop
```

## How it fits together

```
Supabase Postgres
  products, variants, images, style tags, vendors, categories
        |
        | REST via @supabase/supabase-js
        v
mobile/src/api/catalog.ts      one nested select
mobile/data/mapCatalog.ts      row -> app product
mobile/src/catalog/            CatalogContext, loads on launch
        v
ProductFeed -> ProductCard -> ProductDetailSheet
```

Saved items, the shopper profile, style quiz answers, and vendor listings are
stored on the device with AsyncStorage, not in Supabase. Each has a context in
`mobile/src/` and a separate `*Storage.ts` module that would be the place to swap
in database calls.

The style quiz lives in `mobile/src/quiz/`. Its option ids are the same values
seeded into `style_tags.slug` and the top-level `categories.name`, which is what
lets quiz answers be compared to products.

## Project layout

| Path | Contents |
| --- | --- |
| `mobile/App.tsx` | Tab shell and providers |
| `mobile/components/` | Feed, cards, search, product detail sheet |
| `mobile/src/screens/` | Wishlist and buyer/vendor profile screens |
| `mobile/data/` | Catalog types, row mapping, sample data |
| `mobile/tests/` | Mapper and quiz tests |
| `supabase/migrations/` | Schema |
| `supabase/seed.sql` | Demo catalog |

## Known limitations

- Saved items, profile, quiz answers, and vendor listings are device-local, so
  they do not follow a user across devices.
- "Recommended for your style" shows the first five products rather than ranking
  by the shopper's style tags. The quiz already produces the input for it.
- No row-level-security policies, so the anon key can read and write every table.
- Product photos are Unsplash URLs stored in `product_images.storage_path`. The
  schema intends those columns to hold Storage keys, so this is a demo shortcut.
- The seed runs against a local database only. Point `EXPO_PUBLIC_SUPABASE_URL`
  at a cloud project and it will show whatever that project already contains.

## More context

- [ProjectProposal.md](ProjectProposal.md) — problem and intended users
- [Personas.md](Personas.md) — the people the demo data is modelled on
- [DesignStyleGuide.md](DesignStyleGuide.md) — visual conventions
