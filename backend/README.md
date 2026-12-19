# ReCart Mart API

**Buy • Sell • Recycle** — REST API for the ReCart Mart graduation project.

ReCart Mart is a marketplace built around one idea ordinary stores do not
have: **every product has a condition, and you shop by condition first**
(New / Used / Refurbished / Recycled), then by category. This API models
exactly that, and seeds a catalogue of **320 products — 10 in every
condition × category combination** — with realistic brands, EGP prices
scaled by condition, Egyptian sellers and ratings.

- **Stack:** Node.js + Express, JWT auth, bcrypt password hashing
- **Storage:** JSON file (`data/db.json`, created and seeded on first run)
  behind a small data layer (`src/store.js`) that can be swapped for a
  real database later
- **Docs:** interactive Swagger UI at `/docs`, OpenAPI spec at `/openapi.json`
- **Demo account:** `demo@recartmart.app` / `demo1234`
  (seeded seller accounts use the same password)

## Run it locally

```bash
cd backend
npm install
cp .env.example .env   # then set a real JWT_SECRET in .env
npm start
```

The API listens on <http://localhost:3000> (or `$PORT`):

- Health check: <http://localhost:3000/health>
- Interactive docs: <http://localhost:3000/docs>

Run the automated tests (auth, filtering counts, cart → checkout →
orders, wishlist, owner-only product edits):

```bash
npm test
```

## Configuration

| Variable | Default | Meaning |
|---|---|---|
| `PORT` | `3000` | Port to listen on (hosting platforms set this for you) |
| `JWT_SECRET` | dev-only fallback | Secret used to sign login tokens — **always set a long random value in production** |
| `DATA_FILE` | `backend/data/db.json` | Where the JSON database file lives |

No secrets are committed to the repo; `.env` and `data/` are git-ignored.

## Response format

Every response is JSON with the same envelope:

```json
{ "success": true, "data": { } }
```

Errors use proper HTTP status codes (400 validation, 401 unauthorized,
403 forbidden, 404 not found, 409 conflict):

```json
{ "success": false, "error": { "code": "VALIDATION_ERROR", "message": "name is required" } }
```

Authenticated endpoints need the header `Authorization: Bearer <token>`,
where the token comes from register/login. CORS is enabled, so the
Flutter web app and other clients can call the API directly.

## Endpoints

### Meta

| Method | Path | Description |
|---|---|---|
| GET | `/health` | Server status, product/user counts |
| GET | `/categories` | 8 categories with product counts |
| GET | `/conditions` | New / Used / Refurbished / Recycled with counts |
| GET | `/openapi.json` | OpenAPI 3.0 specification |
| GET | `/docs` | Swagger UI |

### Auth

| Method | Path | Description |
|---|---|---|
| POST | `/auth/register` | `{ name, email, password }` → user + JWT |
| POST | `/auth/login` | `{ email, password }` → user + JWT |
| GET | `/auth/me` | Current user (auth) |

### Products

| Method | Path | Description |
|---|---|---|
| GET | `/products` | Filter: `condition`, `category`, `search`, `seller`, `sellerId`, `minPrice`, `maxPrice`, `sort` (`newest`, `price_asc`, `price_desc`, `rating`, `popular`), `page`, `limit` |
| GET | `/products/:id` | Product details |
| POST | `/products` | Publish a product (auth; seller = current user) |
| PUT | `/products/:id` | Edit my product (auth, owner only) |
| DELETE | `/products/:id` | Delete my product (auth, owner only) |

### Sellers

| Method | Path | Description |
|---|---|---|
| GET | `/sellers` | All sellers with rating, sales, listing count |
| GET | `/sellers/:id` | Seller profile |
| GET | `/sellers/:id/products` | Seller's products (paginated) |

### Wishlist, Cart, Orders (auth)

| Method | Path | Description |
|---|---|---|
| GET | `/wishlist` | My wishlist with product details |
| POST | `/wishlist` | `{ productId }` |
| DELETE | `/wishlist/:productId` | Remove from wishlist |
| GET | `/cart` | My cart with subtotal, delivery fee and total |
| POST | `/cart` | `{ productId, quantity? }` |
| PUT | `/cart/:productId` | `{ quantity }` |
| DELETE | `/cart/:productId` | Remove one item |
| DELETE | `/cart` | Clear cart |
| POST | `/orders` | Checkout: `{ name, phone, address, city, email?, paymentMethod? }` — creates the order and clears the cart |
| GET | `/orders` | My orders, newest first |
| GET | `/orders/:id` | One of my orders |

Delivery rule (same as the Flutter app): **free delivery for subtotal
≥ EGP 5,000, otherwise EGP 60**. Payment methods: `Cash on Delivery`
or `Card`.

## Example requests

```bash
# Used electronics - the core ReCart Mart filter
curl "http://localhost:3000/products?condition=Used&category=Electronics&limit=5"

# Login with the demo account and keep the token
TOKEN=$(curl -s -X POST http://localhost:3000/auth/login \
  -H 'Content-Type: application/json' \
  -d '{"email":"demo@recartmart.app","password":"demo1234"}' \
  | python3 -c 'import sys,json;print(json.load(sys.stdin)["data"]["token"])')

# Add a product to the cart and check out
curl -X POST http://localhost:3000/cart \
  -H "Authorization: Bearer $TOKEN" -H 'Content-Type: application/json' \
  -d '{"productId":"seed-mobiles-used-1","quantity":1}'

curl -X POST http://localhost:3000/orders \
  -H "Authorization: Bearer $TOKEN" -H 'Content-Type: application/json' \
  -d '{"name":"Nour Islam","phone":"01001234567","address":"12 Nile Street","city":"Cairo","paymentMethod":"Cash on Delivery"}'

# Publish a product for sale
curl -X POST http://localhost:3000/products \
  -H "Authorization: Bearer $TOKEN" -H 'Content-Type: application/json' \
  -d '{"name":"Used iPhone 12 128GB","condition":"Used","category":"Mobiles","price":14999}'
```

## Deploy it for free (Render or Railway)

The API is a plain Node server with no native dependencies, so it runs
on any free Node hosting. It is **not deployed yet** — these are the
steps to put it online:

### Render (free tier)

1. Push this repo to GitHub (already done for `recart-mart`).
2. On [render.com](https://render.com): **New → Web Service**, connect
   the GitHub repo.
3. Settings:
   - **Root Directory:** `backend`
   - **Build Command:** `npm install`
   - **Start Command:** `npm start`
   - **Instance Type:** Free
4. Under **Environment**, add `JWT_SECRET` with a long random value
   (Render sets `PORT` automatically).
5. Deploy, then open `https://<your-service>.onrender.com/health` and
   `/docs` to verify.

Note: Render's free filesystem is ephemeral, so `data/db.json` resets
to the seeded catalogue on redeploy/restart — fine for a graduation
demo. For permanent data, attach a persistent disk and point
`DATA_FILE` at it, or swap `src/store.js` for a hosted database.

### Railway

1. On [railway.app](https://railway.app): **New Project → Deploy from
   GitHub repo**, pick `recart-mart`.
2. Set the service **Root Directory** to `backend` (Railway detects
   Node and runs `npm start`).
3. Add the `JWT_SECRET` environment variable.
4. Under **Settings → Networking**, generate a public domain and open
   `/health` on it.

After deploying, point the Flutter app at the public URL — see
`lib/services/api_service.dart` and the root README.

## Project structure

```text
backend/
  src/
    server.js        # entry point: config + listen
    app.js           # Express app factory (used by tests too)
    store.js         # JSON-file data layer (swap for a real DB here)
    seed.js          # deterministic 320-product catalogue + demo sellers
    auth.js          # JWT signing + requireAuth middleware
    cart.js          # cart totals + delivery rule
    http.js          # response envelope, validation, pagination helpers
    openapi.js       # OpenAPI 3.0 specification
    routes/          # auth, products, sellers, wishlist, cart, orders
  test/
    api.test.js      # node:test integration tests (npm test)
```

## Honest limits

- JSON-file storage is for demo/development scale; concurrent writes
  and multi-instance hosting need a real database.
- Card payment is recorded as a payment method only — no payment
  gateway is integrated.
- Product photos are not uploaded yet (the app uses category icons).


## Paymob card payments

Endpoints: `POST /payments/paymob/intention`,
`POST /payments/paymob/webhook?hmac=...` (HMAC-SHA512 verified),
`GET /payments/paymob/status/:specialReference`, and the
`GET /payment/complete` redirect landing page.

Set `PAYMOB_SECRET_KEY`, `PAYMOB_PUBLIC_KEY`, `PAYMOB_INTEGRATION_ID`,
`PAYMOB_HMAC_SECRET` and `PUBLIC_BASE_URL` in the hosting dashboard
(see `.env.example`). Without them the intention endpoint returns
`501 PAYMENT_NOT_CONFIGURED` and the app stays in Test Mode.
Full guide: [`../docs/PAYMENT_PAYMOB.md`](../docs/PAYMENT_PAYMOB.md).
