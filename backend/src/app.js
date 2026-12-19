'use strict';

const express = require('express');
const cors = require('cors');
const { ok, fail } = require('./http');
const { CONDITIONS, CATEGORIES, CONDITION_NOTES } = require('./seed');
const { openapi } = require('./openapi');
const { authRouter } = require('./routes/auth');
const { productsRouter } = require('./routes/products');
const { sellersRouter } = require('./routes/sellers');
const { wishlistRouter } = require('./routes/wishlist');
const { cartRouter } = require('./routes/cart');
const { ordersRouter } = require('./routes/orders');
const { paymentsRouter } = require('./routes/payments');

/**
 * Build the Express app around a store + JWT secret.
 * Kept separate from server.js so tests can run it on an ephemeral port.
 */
function createApp({ store, jwtSecret }) {
  const app = express();

  app.use(cors()); // Flutter web / mobile clients
  app.use(express.json({ limit: '1mb' }));

  // ---- Meta -------------------------------------------------------------
  app.get('/', (req, res) =>
    ok(res, {
      service: 'recart-mart-api',
      tagline: 'Buy • Sell • Recycle',
      docs: '/docs',
      openapi: '/openapi.json',
      health: '/health',
    }),
  );

  app.get('/health', (req, res) =>
    ok(res, {
      status: 'ok',
      service: 'recart-mart-api',
      products: store.data.products.length,
      users: store.data.users.length,
      uptimeSeconds: Math.round(process.uptime()),
    }),
  );

  app.get('/categories', (req, res) =>
    ok(res, {
      categories: CATEGORIES.map((name) => ({
        name,
        productCount: store.data.products.filter((p) => p.category === name)
          .length,
      })),
    }),
  );

  app.get('/conditions', (req, res) =>
    ok(res, {
      conditions: CONDITIONS.map((name) => ({
        name,
        note: CONDITION_NOTES[name],
        productCount: store.data.products.filter((p) => p.condition === name)
          .length,
      })),
    }),
  );

  app.get('/openapi.json', (req, res) => res.json(openapi));

  app.get('/docs', (req, res) => {
    res.type('html').send(`<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>ReCart Mart API Docs</title>
  <link rel="stylesheet" href="https://unpkg.com/swagger-ui-dist@5/swagger-ui.css" />
  <style>body { margin: 0; background: #fafafa; }</style>
</head>
<body>
  <div id="swagger-ui"></div>
  <script src="https://unpkg.com/swagger-ui-dist@5/swagger-ui-bundle.js"></script>
  <script>
    window.onload = () => {
      window.ui = SwaggerUIBundle({ url: '/openapi.json', dom_id: '#swagger-ui' });
    };
  </script>
</body>
</html>`);
  });

  // ---- API --------------------------------------------------------------
  app.use('/auth', authRouter(store, jwtSecret));
  app.use('/products', productsRouter(store, jwtSecret));
  app.use('/sellers', sellersRouter(store));
  app.use('/wishlist', wishlistRouter(store, jwtSecret));
  app.use('/cart', cartRouter(store, jwtSecret));
  app.use('/orders', ordersRouter(store, jwtSecret));
  app.use('/payments', paymentsRouter(store));

  // Landing page after Paymob Unified Checkout redirect. The webhook,
  // not this page, decides whether an order is paid.
  app.get('/payment/complete', (req, res) => {
    res.type('html').send(
      '<!DOCTYPE html><html><head><meta charset="utf-8">' +
        '<title>ReCart Mart Payment</title></head><body>' +
        '<h1>Thank you</h1><p>Your payment is being confirmed. ' +
        'You can return to the ReCart Mart app and check My Orders.</p>' +
        '</body></html>',
    );
  });

  // ---- Fallbacks ----------------------------------------------------------
  app.use((req, res) =>
    fail(res, 404, 'NOT_FOUND', `No route for ${req.method} ${req.path}`),
  );

  // eslint-disable-next-line no-unused-vars
  app.use((err, req, res, next) => {
    if (err.type === 'entity.parse.failed' || err instanceof SyntaxError) {
      return fail(res, 400, 'INVALID_JSON', 'Request body is not valid JSON');
    }
    console.error(err);
    return fail(res, 500, 'INTERNAL_ERROR', 'Something went wrong');
  });

  return app;
}

module.exports = { createApp };
