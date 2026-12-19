'use strict';

const express = require('express');
const { ok, badRequest, notFound, isNonEmptyString } = require('../http');
const { requireAuth } = require('../auth');
const { cartItems, cartView } = require('../cart');

function parseQuantity(value, fallback) {
  if (value === undefined) return fallback;
  const quantity = Number(value);
  if (!Number.isInteger(quantity) || quantity < 1 || quantity > 99) {
    return null;
  }
  return quantity;
}

function cartRouter(store, secret) {
  const router = express.Router();
  router.use(requireAuth(store, secret));

  // GET /cart
  router.get('/', (req, res) => ok(res, { cart: cartView(store, req.user.id) }));

  // POST /cart { productId, quantity? } - adds (or increases) an item
  router.post('/', (req, res) => {
    const { productId } = req.body || {};
    if (!isNonEmptyString(productId)) {
      return badRequest(res, 'productId is required');
    }
    const quantity = parseQuantity(req.body.quantity, 1);
    if (quantity === null) {
      return badRequest(res, 'quantity must be an integer between 1 and 99');
    }
    const product = store.data.products.find((p) => p.id === productId);
    if (!product) return notFound(res, 'Product not found');

    const items = cartItems(store, req.user.id);
    const existing = items.find((item) => item.productId === productId);
    if (existing) {
      existing.quantity = Math.min(99, existing.quantity + quantity);
    } else {
      items.push({ productId, quantity });
    }
    store.save();
    return ok(res, { cart: cartView(store, req.user.id) }, 201);
  });

  // PUT /cart/:productId { quantity } - set exact quantity
  router.put('/:productId', (req, res) => {
    const quantity = parseQuantity((req.body || {}).quantity, null);
    if (quantity === null) {
      return badRequest(res, 'quantity must be an integer between 1 and 99');
    }
    const items = cartItems(store, req.user.id);
    const existing = items.find(
      (item) => item.productId === req.params.productId,
    );
    if (!existing) return notFound(res, 'Item not in cart');
    existing.quantity = quantity;
    store.save();
    return ok(res, { cart: cartView(store, req.user.id) });
  });

  // DELETE /cart/:productId - remove one item
  router.delete('/:productId', (req, res) => {
    store.data.carts[req.user.id] = cartItems(store, req.user.id).filter(
      (item) => item.productId !== req.params.productId,
    );
    store.save();
    return ok(res, { cart: cartView(store, req.user.id) });
  });

  // DELETE /cart - clear the whole cart
  router.delete('/', (req, res) => {
    store.data.carts[req.user.id] = [];
    store.save();
    return ok(res, { cart: cartView(store, req.user.id) });
  });

  return router;
}

module.exports = { cartRouter };
