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
- **Login / Register** with form validation and password visibility toggle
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
- **Checkout** — delivery form with validation, Cash on Delivery or Card,
  order confirmation with order number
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
- **shared_preferences** for local persistence: favorites, cart, orders
  and user listings are stored on the device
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

## Roadmap

- **Firebase backend** (next step): Firebase Authentication for real
  accounts, Cloud Firestore for products, orders and listings shared
  between users, and Firebase Storage for product photos:

  ```bash
  flutter pub add firebase_core firebase_auth cloud_firestore
  ```

- Product photos uploaded by sellers
- Online card payment gateway
- Order tracking and delivery status updates

---

*ReCart Mart — graduation project. Buy • Sell • Recycle.*
