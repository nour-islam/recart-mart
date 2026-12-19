'use strict';

const path = require('path');
const { createStore } = require('./store');
const { createApp } = require('./app');

const PORT = Number(process.env.PORT) || 3000;
const JWT_SECRET = process.env.JWT_SECRET || 'dev-only-secret-change-me';
const DATA_FILE =
  process.env.DATA_FILE || path.join(__dirname, '..', 'data', 'db.json');

if (!process.env.JWT_SECRET) {
  console.warn(
    'WARNING: JWT_SECRET is not set - using a development secret. ' +
      'Set JWT_SECRET in production (see .env.example).',
  );
}

const store = createStore({ dataFile: DATA_FILE });
const app = createApp({ store, jwtSecret: JWT_SECRET });

app.listen(PORT, () => {
  console.log(`ReCart Mart API listening on http://localhost:${PORT}`);
  console.log(`Docs:    http://localhost:${PORT}/docs`);
  console.log(`Health:  http://localhost:${PORT}/health`);
  console.log(`Catalogue: ${store.data.products.length} products seeded`);
});
