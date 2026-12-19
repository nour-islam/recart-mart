# ReCart Mart

**Buy • Sell • Recycle** — *More than a store.. A smarter choice*

ReCart Mart is a Flutter e-commerce graduation project: a marketplace in the
spirit of Noon and Amazon, built around one idea that ordinary stores do not
have — **every product has a condition, and you shop by condition first**.

## The Core Idea: Condition × Category

In a normal store you pick a category and get only new products. In
ReCart Mart you first choose the product **condition**, then the
**category**:

| Condition | Meaning |
|---|---|
| **New** | Brand new, sealed, with official warranty |
| **Used** | Pre-owned products sold by other users at lower prices |
| **Refurbished** | Professionally repaired, tested and certified, with warranty |
| **Recycled** | Made from recycled or upcycled materials |

So choosing **Used → Electronics** shows used electronics, while
**Recycled → Fashion** shows recycled fashion. One marketplace serves
budget shoppers, quality seekers and environmentally conscious buyers at
the same time — and keeps good products in use instead of in landfill.

## Features

- **Splash screen** with animated logo and brand identity
  (Deep Navy `#0B1F44`, Energy Orange `#F57C00`, Eco Green `#22C55E`)
- **Login / Register** with Firebase Auth (local demo fallback), form validation, password visibility toggle and real password-reset email in Firebase mode
- **Home** with fixed header and bottom navigation, search, cart badge,
  condition shortcuts and trending products
- **Categories** — shop by condition first, then by category
  (Electronics, Fashion, Home & Furniture, Appliances, Mobiles,
  Accessories, Sports, Beauty & Care)
- **Products** filtered by condition × category, with condition filter chips
- **Search** across product name, category, condition and seller,
  with condition filters
- **Product Details** with rating, discount, condition note, quantity
  picker, seller card and similar products
- **Seller Profile** with rating, sales, listings and follow button
- **Wishlist** — favorites stay saved and in sync on every screen,
  even after closing the app
- **Cart** — add from anywhere, change quantities, remove items,
  subtotal / delivery / total (free delivery on orders of EGP 5,000+);
  the cart survives app restarts
- **Checkout** — delivery form with validation, Cash on Delivery or
  **Card via Paymob** (clearly-labelled Test Mode until merchant keys
  are configured; see `docs/PAYMENT_PAYMOB.md`), order confirmation
  with order number and payment status
- **Account** — profile header, stats, my orders with full details,
  links to cart, wishlist and selling, and logout
- **Sell / Seller Dashboard** — publish a product by choosing its
  condition and category; your listings immediately appear on Home,
  in category filters, search and your seller profile
- **Notifications** — order updates, live listings and eco tips
- Prices in **EGP** with realistic sample data: **347 products**, with at
  least **10 products in every condition × category combination**
  (4 conditions × 8 categories), from credible Egyptian sellers — so any
  filter you tap shows a full grid, never an empty page

## Demo Flow

1. Splash → Login (or Register to create an account)
2. On Home, tap **Used Products**, then **Electronics** — only used
   electronics are shown
3. Open a product, read its condition note, visit the seller profile
4. Tap the heart — the product is saved in the Wishlist everywhere
5. Add products to the cart, open the cart and adjust quantities
6. Checkout with Cash on Delivery and see the order confirmation
7. Open **Account** to find the order under *My Orders*
8. Open **Sell**, publish your own product (pick its condition and
   category), then find it live on Home and in its category

## Tech Stack

- **Flutter / Dart** (Material 3)
- **Firebase / Firestore (primary backend)**: Firebase Auth,
  Cloud Firestore (`products`, `users`, `orders`, wishlist/cart/following
  subcollections) and Firebase Storage for listing photos. Setup and
  the one-tap 347-product seed are in
  [`docs/FIREBASE_SETUP.md`](docs/FIREBASE_SETUP.md); security rules are
  in `firestore.rules` / `storage.rules`
- **Paymob card payments**: Intention API + Unified Checkout via the
  backend, HMAC-verified webhook, secret keys only in backend env vars.
  Test Mode demo works today; live activation steps and required keys
  are in [`docs/PAYMENT_PAYMOB.md`](docs/PAYMENT_PAYMOB.md)
- **Node.js + Express REST API** in [`backend/`](backend/README.md):
  JWT authentication, products filtered by condition × category,
  sellers, wishlist, cart, orders and Paymob payment endpoints — with
  Swagger docs at `/docs` and a seeded catalogue of 320 products
  (10 per condition × category)
- **shared_preferences** local demo fallback: favorites, cart, orders
  and user listings are stored on the device, so the app demo works
  fully offline even before Firebase config is generated
- Clean structure: `lib/core` (colors, theme, currency),
  `lib/models`, `lib/data`, `lib/services`, `lib/features/screens`

## Getting Started

```bash
flutter pub get
flutter run
```

Run the checks:

```bash
flutter analyze
flutter test
```

## Backend API

The REST API lives in [`backend/`](backend/README.md) (Node.js +
Express, JWT auth, JSON-file storage, OpenAPI/Swagger docs, automated
tests). Run it locally:

```bash
cd backend
npm install
npm start        # http://localhost:3000  (docs at /docs)
npm test
```

Demo account: `demo@recartmart.app` / `demo1234`. Try the core filter:

```bash
curl "http://localhost:3000/products?condition=Used&category=Electronics"
```

The Flutter client for the API is `lib/services/api_service.dart`.
The app uses its built-in local catalogue by default, so the demo
never breaks if no server is hosted yet. Once the API is deployed
(free-tier steps for Render/Railway are in
[`backend/README.md`](backend/README.md)), point the app at it with:

```bash
flutter run --dart-define=RECART_API_URL=https://your-api.onrender.com
```

## Roadmap

- **Finish Firebase activation**: enable Email/Password, publish
  `firestore.rules`, run `flutterfire configure --project=recart-mart`,
  commit the generated config, then tap "Seed 347 products to
  Firestore" in Account (see `docs/FIREBASE_SETUP.md`)
- **Activate live Paymob payments** with merchant keys on a deployed
  backend (see `docs/PAYMENT_PAYMOB.md`)
- Product photos uploaded by sellers (Storage layer + rules are ready)
- Order tracking and delivery status updates

---

*ReCart Mart — graduation project. Buy • Sell • Recycle.*
