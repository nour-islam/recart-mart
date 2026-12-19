'use strict';

const express = require('express');
const { ok, badRequest, notFound, isNonEmptyString } = require('../http');
const { requireAuth } = require('../auth');
const { publicProduct } = require('./products');

function wishlistRouter(store, secret) {
  const router = express.Router();
  router.use(requireAuth(store, secret));

  function wishlistIds(userId) {
    if (!store.data.wishlists[userId]) store.data.wishlists[userId] = [];
    return store.data.wishlists[userId];
  }

  function wishlistView(userId) {
    const ids = wishlistIds(userId);
    const products = ids
      .map((id) => store.data.products.find((p) => p.id === id))
      .filter(Boolean)
      .map(publicProduct);
    return { productIds: ids, products, count: products.length };
  }

  // GET /wishlist
  router.get('/', (req, res) => ok(res, wishlistView(req.user.id)));

  // POST /wishlist { productId }
  router.post('/', (req, res) => {
    const { productId } = req.body || {};
    if (!isNonEmptyString(productId)) {
      return badRequest(res, 'productId is required');
    }
    const product = store.data.products.find((p) => p.id === productId);
    if (!product) return notFound(res, 'Product not found');

    const ids = wishlistIds(req.user.id);
    if (!ids.includes(productId)) {
      ids.push(productId);
      store.save();
    }
    return ok(res, wishlistView(req.user.id), 201);
  });

  // DELETE /wishlist/:productId
  router.delete('/:productId', (req, res) => {
    const ids = wishlistIds(req.user.id);
    store.data.wishlists[req.user.id] = ids.filter(
      (id) => id !== req.params.productId,
    );
    store.save();
    return ok(res, wishlistView(req.user.id));
  });

  return router;
}

module.exports = { wishlistRouter };
