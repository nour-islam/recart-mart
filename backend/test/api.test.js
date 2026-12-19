'use strict';

const { test, before, after } = require('node:test');
const assert = require('node:assert/strict');
const { createStore } = require('../src/store');
const { createApp } = require('../src/app');
const { CONDITIONS, CATEGORIES } = require('../src/seed');

let server;
let base;

before(async () => {
  const store = createStore({ dataFile: null }); // in-memory, seeded
  const app = createApp({ store, jwtSecret: 'test-secret' });
  await new Promise((resolve) => {
    server = app.listen(0, resolve);
  });
  base = `http://127.0.0.1:${server.address().port}`;
});

after(() => server.close());

async function api(path, { method = 'GET', token, body } = {}) {
  const res = await fetch(`${base}${path}`, {
    method,
    headers: {
      'content-type': 'application/json',
      ...(token ? { authorization: `Bearer ${token}` } : {}),
    },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  return { status: res.status, json: await res.json() };
}

async function registerUser(email) {
  const { status, json } = await api('/auth/register', {
    method: 'POST',
    body: { name: 'Test User', email, password: 'secret123' },
  });
  assert.equal(status, 201);
  return json.data;
}

test('health, categories and conditions respond', async () => {
  const health = await api('/health');
  assert.equal(health.status, 200);
  assert.equal(health.json.data.status, 'ok');
  assert.ok(health.json.data.products >= 320);

  const categories = await api('/categories');
  assert.deepEqual(
    categories.json.data.categories.map((c) => c.name),
    CATEGORIES,
  );

  const conditions = await api('/conditions');
  assert.deepEqual(
    conditions.json.data.conditions.map((c) => c.name),
    CONDITIONS,
  );
});

test('catalogue has at least 10 products per category x condition', async () => {
  for (const category of CATEGORIES) {
    for (const condition of CONDITIONS) {
      const { status, json } = await api(
        `/products?category=${encodeURIComponent(category)}` +
          `&condition=${condition}&limit=100`,
      );
      assert.equal(status, 200);
      assert.ok(
        json.data.pagination.total >= 10,
        `${condition} x ${category}: expected >= 10, got ${json.data.pagination.total}`,
      );
      for (const product of json.data.items) {
        assert.equal(product.category, category);
        assert.equal(product.condition, condition);
        assert.ok(product.price > 0);
        assert.equal(product.currency, 'EGP');
      }
    }
  }
});

test('product search, price filter, sort and pagination work', async () => {
  const search = await api('/products?search=iPhone&limit=100');
  assert.ok(search.json.data.pagination.total >= 4);
  assert.ok(
    search.json.data.items.every((p) => /iphone/i.test(p.name)),
  );

  const cheap = await api('/products?maxPrice=1000&sort=price_asc&limit=100');
  assert.ok(cheap.json.data.items.every((p) => p.price <= 1000));
  const prices = cheap.json.data.items.map((p) => p.price);
  assert.deepEqual(prices, [...prices].sort((a, b) => a - b));

  const page2 = await api('/products?page=2&limit=10');
  assert.equal(page2.json.data.items.length, 10);
  assert.equal(page2.json.data.pagination.page, 2);

  const badFilter = await api('/products?condition=Broken');
  assert.equal(badFilter.status, 400);
});

test('auth flow: register, duplicate email, login, me, bad token', async () => {
  const { user, token } = await registerUser('nour@test.app');
  assert.equal(user.email, 'nour@test.app');
  assert.ok(token);
  assert.equal(user.passwordHash, undefined);

  const duplicate = await api('/auth/register', {
    method: 'POST',
    body: { name: 'Again', email: 'nour@test.app', password: 'secret123' },
  });
  assert.equal(duplicate.status, 409);

  const login = await api('/auth/login', {
    method: 'POST',
    body: { email: 'nour@test.app', password: 'secret123' },
  });
  assert.equal(login.status, 200);
  assert.ok(login.json.data.token);

  const wrongPassword = await api('/auth/login', {
    method: 'POST',
    body: { email: 'nour@test.app', password: 'wrong-password' },
  });
  assert.equal(wrongPassword.status, 401);

  const me = await api('/auth/me', { token });
  assert.equal(me.status, 200);
  assert.equal(me.json.data.user.id, user.id);

  const noToken = await api('/auth/me');
  assert.equal(noToken.status, 401);
  const badToken = await api('/auth/me', { token: 'not-a-token' });
  assert.equal(badToken.status, 401);

  // Seeded demo account works too.
  const demo = await api('/auth/login', {
    method: 'POST',
    body: { email: 'demo@recartmart.app', password: 'demo1234' },
  });
  assert.equal(demo.status, 200);
});

test('cart -> checkout -> orders flow with delivery rule', async () => {
  const { token } = await registerUser('buyer@test.app');

  const list = await api('/products?condition=Used&category=Mobiles&limit=5');
  const [first, second] = list.json.data.items;

  // Empty cart cannot checkout.
  const emptyCheckout = await api('/orders', {
    method: 'POST',
    token,
    body: { name: 'Buyer', phone: '0100', address: 'Street', city: 'Cairo' },
  });
  assert.equal(emptyCheckout.status, 400);

  await api('/cart', {
    method: 'POST',
    token,
    body: { productId: first.id, quantity: 2 },
  });
  const added = await api('/cart', {
    method: 'POST',
    token,
    body: { productId: second.id },
  });
  assert.equal(added.status, 201);
  assert.equal(added.json.data.cart.itemCount, 3);
  assert.equal(
    added.json.data.cart.subtotal,
    first.price * 2 + second.price,
  );
  // Used mobiles x3 is well over EGP 5000 -> free delivery.
  assert.equal(added.json.data.cart.deliveryFee, 0);
  assert.equal(added.json.data.cart.total, added.json.data.cart.subtotal);

  const updated = await api(`/cart/${first.id}`, {
    method: 'PUT',
    token,
    body: { quantity: 1 },
  });
  assert.equal(updated.json.data.cart.itemCount, 2);

  const checkout = await api('/orders', {
    method: 'POST',
    token,
    body: {
      name: 'Test Buyer',
      phone: '01001234567',
      address: '12 Nile Street',
      city: 'Cairo',
      paymentMethod: 'Cash on Delivery',
    },
  });
  assert.equal(checkout.status, 201);
  const order = checkout.json.data.order;
  assert.match(order.orderNumber, /^RCM-\d+$/);
  assert.equal(order.items.length, 2);
  assert.equal(order.total, first.price + second.price);

  // Cart is cleared after checkout, order is listed under my orders.
  const cartAfter = await api('/cart', { token });
  assert.equal(cartAfter.json.data.cart.itemCount, 0);

  const orders = await api('/orders', { token });
  assert.equal(orders.json.data.count, 1);
  assert.equal(orders.json.data.orders[0].id, order.id);

  const oneOrder = await api(`/orders/${order.id}`, { token });
  assert.equal(oneOrder.status, 200);
});

test('delivery fee applies below EGP 5000', async () => {
  const { token } = await registerUser('small-cart@test.app');
  const list = await api(
    '/products?category=Beauty%20%26%20Care&condition=Recycled&sort=price_asc&limit=1',
  );
  const cheap = list.json.data.items[0];
  assert.ok(cheap.price < 5000);

  const added = await api('/cart', {
    method: 'POST',
    token,
    body: { productId: cheap.id },
  });
  assert.equal(added.json.data.cart.deliveryFee, 60);
  assert.equal(added.json.data.cart.total, cheap.price + 60);

  const removed = await api(`/cart/${cheap.id}`, { method: 'DELETE', token });
  assert.equal(removed.json.data.cart.itemCount, 0);
  assert.equal(removed.json.data.cart.deliveryFee, 0);
});

test('wishlist add, list and remove', async () => {
  const { token } = await registerUser('wishlist@test.app');
  const list = await api('/products?limit=1');
  const product = list.json.data.items[0];

  const added = await api('/wishlist', {
    method: 'POST',
    token,
    body: { productId: product.id },
  });
  assert.equal(added.status, 201);
  assert.equal(added.json.data.count, 1);

  // Adding twice does not duplicate.
  const again = await api('/wishlist', {
    method: 'POST',
    token,
    body: { productId: product.id },
  });
  assert.equal(again.json.data.count, 1);

  const missing = await api('/wishlist', {
    method: 'POST',
    token,
    body: { productId: 'does-not-exist' },
  });
  assert.equal(missing.status, 404);

  const removed = await api(`/wishlist/${product.id}`, {
    method: 'DELETE',
    token,
  });
  assert.equal(removed.json.data.count, 0);
});

test('selling: create product, owner-only edit and delete', async () => {
  const seller = await registerUser('seller@test.app');
  const other = await registerUser('other@test.app');

  const created = await api('/products', {
    method: 'POST',
    token: seller.token,
    body: {
      name: 'Used iPhone 12 128GB',
      condition: 'Used',
      category: 'Mobiles',
      price: 14999,
      oldPrice: 18999,
      description: 'Battery health 89%, with box and cable.',
    },
  });
  assert.equal(created.status, 201);
  const product = created.json.data.product;
  assert.equal(product.sellerId, seller.user.id);
  assert.equal(product.sellerName, seller.user.name);
  assert.ok(product.discountPercent > 0);

  // It shows up in the condition x category filter.
  const filtered = await api(
    `/products?condition=Used&category=Mobiles&search=${encodeURIComponent('iPhone 12')}`,
  );
  assert.ok(
    filtered.json.data.items.some((p) => p.id === product.id),
  );

  // Invalid condition is rejected.
  const invalid = await api('/products', {
    method: 'POST',
    token: seller.token,
    body: { name: 'X', condition: 'Broken', category: 'Mobiles', price: 100 },
  });
  assert.equal(invalid.status, 400);

  // Another user cannot edit or delete it.
  const forbiddenEdit = await api(`/products/${product.id}`, {
    method: 'PUT',
    token: other.token,
    body: { price: 1 },
  });
  assert.equal(forbiddenEdit.status, 403);
  const forbiddenDelete = await api(`/products/${product.id}`, {
    method: 'DELETE',
    token: other.token,
  });
  assert.equal(forbiddenDelete.status, 403);

  // Owner can edit and delete.
  const edited = await api(`/products/${product.id}`, {
    method: 'PUT',
    token: seller.token,
    body: { price: 13999 },
  });
  assert.equal(edited.status, 200);
  assert.equal(edited.json.data.product.price, 13999);

  const deleted = await api(`/products/${product.id}`, {
    method: 'DELETE',
    token: seller.token,
  });
  assert.equal(deleted.status, 200);
  const gone = await api(`/products/${product.id}`);
  assert.equal(gone.status, 404);

  // Unauthenticated creation is rejected.
  const anon = await api('/products', {
    method: 'POST',
    body: { name: 'X', condition: 'New', category: 'Mobiles', price: 100 },
  });
  assert.equal(anon.status, 401);
});

test('sellers endpoints', async () => {
  const sellers = await api('/sellers');
  assert.equal(sellers.status, 200);
  assert.ok(sellers.json.data.sellers.length >= 12);

  const first = sellers.json.data.sellers[0];
  const profile = await api(`/sellers/${first.id}`);
  assert.equal(profile.status, 200);
  assert.equal(profile.json.data.seller.id, first.id);
  assert.ok(profile.json.data.seller.listingsCount > 0);

  const products = await api(`/sellers/${first.id}/products?limit=100`);
  assert.equal(
    products.json.data.pagination.total,
    profile.json.data.seller.listingsCount,
  );
  assert.ok(
    products.json.data.items.every((p) => p.sellerId === first.id),
  );

  const missing = await api('/sellers/nope');
  assert.equal(missing.status, 404);
});

test('openapi spec and docs are served', async () => {
  const spec = await fetch(`${base}/openapi.json`).then((r) => r.json());
  assert.equal(spec.openapi, '3.0.3');
  assert.ok(spec.paths['/products']);
  assert.ok(spec.paths['/orders']);

  const docs = await fetch(`${base}/docs`);
  assert.equal(docs.status, 200);
  assert.match(await docs.text(), /SwaggerUIBundle/);
});
