'use strict';

const fs = require('fs');
const path = require('path');
const bcrypt = require('bcryptjs');
const { SEED_SELLERS, seedProducts } = require('./seed');

/**
 * Tiny JSON-file data layer.
 *
 * All persistence goes through this module, so swapping the JSON file
 * for a real database (PostgreSQL, MongoDB, Firestore, ...) later only
 * means re-implementing these functions - the routes never touch the
 * file directly.
 *
 * Pass { dataFile: null } for a purely in-memory store (used by tests).
 */

const DEMO_PASSWORD = 'demo1234';

function seededData() {
  // One shared hash: every seeded demo account uses the same password.
  const passwordHash = bcrypt.hashSync(DEMO_PASSWORD, 10);
  const now = '2026-12-19T00:00:00.000Z';

  const users = SEED_SELLERS.map((seller) => ({
    id: seller.id,
    name: seller.name,
    email: seller.email,
    passwordHash,
    role: 'seller',
    createdAt: now,
  }));

  // A ready-made buyer account for demos: demo@recartmart.app / demo1234
  users.push({
    id: 'user-demo-buyer',
    name: 'Demo Buyer',
    email: 'demo@recartmart.app',
    passwordHash,
    role: 'buyer',
    createdAt: now,
  });

  return {
    users,
    products: seedProducts(),
    wishlists: {}, // userId -> [productId, ...]
    carts: {}, // userId -> [{ productId, quantity }, ...]
    orders: [],
    payments: [],
    counters: { order: 1000 },
  };
}

function createStore({ dataFile } = {}) {
  let data;

  if (dataFile && fs.existsSync(dataFile)) {
    data = JSON.parse(fs.readFileSync(dataFile, 'utf8'));
  } else {
    data = seededData();
  }

  if (!Array.isArray(data.payments)) data.payments = [];

  function save() {
    if (!dataFile) return;
    fs.mkdirSync(path.dirname(dataFile), { recursive: true });
    const tmp = `${dataFile}.tmp-${process.pid}`;
    fs.writeFileSync(tmp, JSON.stringify(data, null, 2));
    fs.renameSync(tmp, dataFile);
  }

  if (dataFile && !fs.existsSync(dataFile)) save();

  return { data, save };
}

module.exports = { createStore, DEMO_PASSWORD };
