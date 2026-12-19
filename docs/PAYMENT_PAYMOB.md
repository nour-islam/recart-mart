# Card Payment (Paymob) — Test vs Live

ReCart Mart card payment uses **Paymob** (Egypt) with the current
**Intention API + Unified Checkout** flow. The old
auth-token → order → payment-key → iframe flow is deprecated; do not
build on it.

## What works today: Test Mode (graduation demo)

With no merchant account/keys, Checkout → **Card (Paymob)** opens a
clearly-labelled **TEST MODE** gateway:

- Paymob sandbox Mastercard: `5123 4567 8901 2346`, expiry `01/39`, CVC `123`
- Paymob sandbox Visa: `4111 1111 1111 1111`, expiry `01/39`, CVC `123`
- Simulated decline (to show the failure state): `4000 0000 0000 0002`,
  any future expiry, any CVC
- Success marks the order **"Paid (Test Mode)"**; decline/cancel keeps
  the cart so the buyer can retry.
- No real money moves and no card number leaves the device or is stored.

## Live mode architecture

```
Flutter app ──▶ ReCart backend (holds SECRET key) ──▶ Paymob Intention API
     │                                                        │
     └──── opens Unified Checkout (public key + client_secret) ┘
Backend ◀── Paymob webhook (HMAC-SHA512 verified) ── marks order paid
```

- The **secret key lives only in backend environment variables**,
  never in the Flutter app. Card numbers are typed on Paymob's page,
  never in ReCart Mart and never stored.
- Amounts are sent in **piasters** (EGP 100.00 = `10000`), currency `EGP`.
- Payment truth is the **HMAC-verified webhook**, not the browser redirect.

Backend endpoints (in `backend/`, see `backend/src/routes/payments.js`):

| Endpoint | Purpose |
|---|---|
| `POST /payments/paymob/intention` | Creates a Paymob intention, returns `clientSecret` + `checkoutUrl` |
| `POST /payments/paymob/webhook?hmac=...` | Paymob server callback; verifies HMAC-SHA512, records payment status |
| `GET /payments/paymob/status/:specialReference` | Poll payment status by our order reference |
| `GET /payment/complete` | Simple landing page after Unified Checkout redirect |

## What Nour must provide to activate real card payments

1. A **Paymob merchant account** (business activation may require
   documents; test mode works before full activation).
2. From Paymob Dashboard → Settings:
   - **Secret Key** (`egy_sk_test_...` / `egy_sk_live_...`) — backend env only
   - **Public Key** (`egy_pk_test_...` / `egy_pk_live_...`)
   - **Online Card Integration ID** (numeric; different for test vs live)
   - **HMAC Secret** (Settings → Account Info → HMAC) — backend env only
   - (Iframe ID / API Key are legacy-flow only; not needed.)
3. A **public HTTPS backend URL** (deploy `backend/` to Render/Railway;
   Paymob cannot call `localhost`). Set env vars there — see
   `backend/.env.example`: `PAYMOB_SECRET_KEY`, `PAYMOB_PUBLIC_KEY`,
   `PAYMOB_INTEGRATION_ID`, `PAYMOB_HMAC_SECRET`, `PUBLIC_BASE_URL`.
4. Build/run the app pointing at it:

```bash
flutter run \
  --dart-define=RECART_API_URL=https://your-backend.onrender.com \
  --dart-define=PAYMOB_PUBLIC_KEY=egy_pk_test_xxxxxxxx
```

Start with **test keys + test integration ID** and the sandbox cards
above, verify the webhook marks the payment paid, then swap in live
keys/integration ID. Test and live credentials must not be mixed.

## Honest status

Until steps 1–4 are done with real Paymob credentials, card payment is
**Test Mode only** — perfect for the graduation demo, not real charging.
