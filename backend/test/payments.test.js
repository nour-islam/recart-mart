'use strict';

const { test, before, after } = require('node:test');
const assert = require('node:assert/strict');
const { createStore } = require('../src/store');
const { createApp } = require('../src/app');
const {
  computeHmac,
  verifyHmac,
  paymobConfig,
  isConfigured,
} = require('../src/routes/payments');

let server;
let base;
const savedEnv = { ...process.env };

before(async () => {
  // No Paymob keys in tests: intention must say "not configured",
  // never pretend a live charge happened.
  delete process.env.PAYMOB_SECRET_KEY;
  delete process.env.PAYMOB_PUBLIC_KEY;
  delete process.env.PAYMOB_INTEGRATION_ID;
  process.env.PAYMOB_HMAC_SECRET = 'test-hmac-secret';

  const store = createStore({ dataFile: null });
  const app = createApp({ store, jwtSecret: 'test-secret' });
  await new Promise((resolve) => {
    server = app.listen(0, resolve);
  });
  base = `http://127.0.0.1:${server.address().port}`;
});

after(() => {
  server.close();
  process.env = savedEnv;
});

test('paymob config is incomplete without merchant keys', () => {
  assert.equal(isConfigured(paymobConfig({})), false);
  assert.equal(
    isConfigured(
      paymobConfig({
        PAYMOB_SECRET_KEY: 'egy_sk_test_x',
        PAYMOB_PUBLIC_KEY: 'egy_pk_test_x',
        PAYMOB_INTEGRATION_ID: '123456',
      }),
    ),
    true,
  );
});

test('intention endpoint refuses when Paymob is not configured', async () => {
  const res = await fetch(`${base}/payments/paymob/intention`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({
      amountEgp: 100,
      specialReference: 'RM-TEST-1',
      customerName: 'Nour Islam',
      email: 'nour@example.com',
      phone: '01012345678',
      city: 'Cairo',
    }),
  });
  assert.equal(res.status, 501);
  const json = await res.json();
  assert.equal(json.error.code, 'PAYMENT_NOT_CONFIGURED');
});

test('webhook rejects a bad HMAC', async () => {
  const res = await fetch(`${base}/payments/paymob/webhook?hmac=deadbeef`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ type: 'TRANSACTION', obj: { success: true } }),
  });
  assert.equal(res.status, 401);
});

test('webhook with valid HMAC marks payment paid and status reads it back', async () => {
  const obj = {
    amount_cents: 40900,
    created_at: '2026-12-19T12:00:00.000000',
    currency: 'EGP',
    error_occured: false,
    has_parent_transaction: false,
    id: 987654,
    integration_id: 123456,
    is_3d_secure: true,
    is_auth: false,
    is_capture: false,
    is_refunded: false,
    is_standalone_payment: true,
    is_voided: false,
    order: { id: 555, merchant_order_id: 'RM-TEST-2' },
    owner: 42,
    pending: false,
    source_data: { pan: '2346', sub_type: 'MasterCard', type: 'card' },
    success: true,
  };
  const hmac = computeHmac(obj, 'test-hmac-secret');
  assert.equal(verifyHmac(obj, hmac, 'test-hmac-secret'), true);
  assert.equal(verifyHmac(obj, hmac, 'wrong-secret'), false);

  const res = await fetch(`${base}/payments/paymob/webhook?hmac=${hmac}`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ type: 'TRANSACTION', obj }),
  });
  assert.equal(res.status, 200);

  const statusRes = await fetch(`${base}/payments/paymob/status/RM-TEST-2`);
  const statusJson = await statusRes.json();
  assert.equal(statusJson.data.status, 'paid');
  assert.equal(statusJson.data.amountCents, 40900);
});

test('payment complete landing page responds', async () => {
  const res = await fetch(`${base}/payment/complete`);
  assert.equal(res.status, 200);
  assert.match(await res.text(), /payment is being confirmed/i);
});
