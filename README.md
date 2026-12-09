# clothingPlace

A marketplace for discovering independent clothing brands in Philadelphia, built
with Expo, React Native, and Supabase.

Shoppers browse a live catalog of local brands, search by item, brand, style, or
neighborhood, inspect a product's available sizes and colors (with sold-out
options disabled), save favorites to a wishlist, set up a style profile through
a 6-step quiz, and switch into Vendor mode to create a brand profile and publish
listings.

## Live Release

- **Web App:** <https://clothingplace.vercel.app>
- **Demo Video (30s):** [Watch `clothingplace-promo-30s.mp4`](https://github.com/cis3296-f26/clothingPlace/releases/download/v1.0.1/clothingplace-promo-30s.mp4)
- **Login:** Not required — the app opens directly in demo mode.

> **Note on iOS distribution:** Due to Apple's App Store and code-signing
> policies (requiring a paid Apple Developer account and TestFlight/App Store
> review for standalone `.ipa` distribution), an installable iOS binary cannot
> be run on an end-user device without a local development environment (Xcode /
> Expo Go). For this reason, we deliberately chose Expo and React Native for
> cross-platform compatibility—allowing us to deliver the same application as a
> live web release at <https://clothingplace.vercel.app> so any end user can
> access and use every implemented feature directly in a desktop or mobile
> browser with no setup required.

### How to use

1. **Browse & Search (`Home` / `Discover`):** Scroll the featured row and full
   catalog of 47 Philadelphia brand listings, or use the search bar to filter by
   item name, brand, neighborhood, category, or style tag.
2. **Product Details & Wishlist:** Tap any product card to view details, select
   available sizes and colors (sold-out combinations are disabled and crossed
   out), and tap **Save to Wishlist**. Open the **Wishlist** tab to revisit or
   remove saved items.
3. **Buyer Profile & Style Quiz (`Profile` -> `Buyer`):** Edit your display
   name, preferred neighborhood, profile photo (camera/webcam or photo library),
   and style tags, or tap **Take style quiz** to complete the 6-step style quiz.
4. **Vendor Dashboard (`Profile` -> `Vendor`):** Switch to **Vendor** mode at
   the top of the Profile tab to create a brand profile and tap **Add a Product**
   to photograph and publish a listing to your dashboard.

## Stack

| | |
| --- | --- |
| App | Expo SDK 58, React Native 0.88, React Native Web, TypeScript |
| Backend | Supabase (Postgres, REST) |
| Hosting | Vercel (web build) |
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
variants. The app itself runs directly in demo mode with no login screen; the
accounts below are seeded into Supabase Postgres for database/Studio reference
(password `password123`).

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

- Saved items, shopper profile, style quiz answers, and vendor listings are
  stored locally on the device (`AsyncStorage`), so they do not sync across
  devices. Vendor listings appear in the Vendor Dashboard rather than the shared
  catalog feed.
- User authentication, in-app cart, and checkout are not implemented in this
  release (size/color selections are preview-only, and vendor orders/sales are
  placeholders).
- The featured row at the top of the feed displays the first five catalog
  products rather than ranking by the shopper's style quiz tags.
- No row-level-security policies are configured on the demo catalog tables.
- Product photos are Unsplash URLs stored in `product_images.storage_path`. The
  schema intends those columns to hold Storage keys, so this is a demo shortcut.

## More context

- [ProjectProposal.md](ProjectProposal.md) — problem and intended users
- [Personas.md](Personas.md) — the people the demo data is modelled on
