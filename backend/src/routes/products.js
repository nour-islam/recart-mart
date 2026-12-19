'use strict';

const express = require('express');
const crypto = require('crypto');
const {
  ok,
  fail,
  badRequest,
  notFound,
  pagination,
  paged,
  isNonEmptyString,
} = require('../http');
const { requireAuth } = require('../auth');
const { CONDITIONS, CATEGORIES, CONDITION_NOTES } = require('../seed');

function discountPercent(product) {
  if (!product.oldPrice || product.oldPrice <= product.price) return 0;
  return Math.round(
    ((product.oldPrice - product.price) / product.oldPrice) * 100,
  );
}

function publicProduct(product) {
  return { ...product, discountPercent: discountPercent(product) };
}

const SORTS = {
  newest: (a, b) => String(b.createdAt).localeCompare(String(a.createdAt)),
  price_asc: (a, b) => a.price - b.price,
  price_desc: (a, b) => b.price - a.price,
  rating: (a, b) => b.rating - a.rating,
  popular: (a, b) => b.reviews - a.reviews,
};

/** Validate create/update payload. Returns { error } or { fields }. */
function validateProductInput(body, { partial = false } = {}) {
  const fields = {};

  if (!partial || body.name !== undefined) {
    if (!isNonEmptyString(body.name)) {
      return { error: 'name is required' };
    }
    fields.name = body.name.trim();
  }
  if (!partial || body.condition !== undefined) {
    if (!CONDITIONS.includes(body.condition)) {
      return {
        error: `condition must be one of: ${CONDITIONS.join(', ')}`,
      };
    }
    fields.condition = body.condition;
  }
  if (!partial || body.category !== undefined) {
    if (!CATEGORIES.includes(body.category)) {
      return { error: `category must be one of: ${CATEGORIES.join(', ')}` };
    }
    fields.category = body.category;
  }
  if (!partial || body.price !== undefined) {
    const price = Number(body.price);
    if (!Number.isFinite(price) || price <= 0) {
      return { error: 'price must be a positive number (EGP)' };
    }
    fields.price = Math.round(price);
  }
  if (body.oldPrice !== undefined) {
    const oldPrice = Number(body.oldPrice);
    if (!Number.isFinite(oldPrice) || oldPrice < 0) {
      return { error: 'oldPrice must be a non-negative number (EGP)' };
    }
    fields.oldPrice = Math.round(oldPrice);
  }
  if (body.description !== undefined) {
    if (!isNonEmptyString(body.description)) {
      return { error: 'description must be a non-empty string' };
    }
    fields.description = body.description.trim();
  }
  if (body.conditionNote !== undefined) {
    if (!isNonEmptyString(body.conditionNote)) {
      return { error: 'conditionNote must be a non-empty string' };
    }
    fields.conditionNote = body.conditionNote.trim();
  }

  return { fields };
}

function productsRouter(store, secret) {
  const router = express.Router();
  const auth = requireAuth(store, secret);

  // GET /products?condition=&category=&search=&seller=&sellerId=
  //               &minPrice=&maxPrice=&sort=&page=&limit=
  router.get('/', (req, res) => {
    const { condition, category, search, seller, sellerId, sort } = req.query;

    if (condition && !CONDITIONS.includes(condition)) {
      return badRequest(
        res,
        `condition must be one of: ${CONDITIONS.join(', ')}`,
      );
    }
    if (category && !CATEGORIES.includes(category)) {
      return badRequest(
        res,
        `category must be one of: ${CATEGORIES.join(', ')}`,
      );
    }
    if (sort && !SORTS[sort]) {
      return badRequest(
        res,
        `sort must be one of: ${Object.keys(SORTS).join(', ')}`,
      );
    }
    const minPrice =
      req.query.minPrice === undefined ? null : Number(req.query.minPrice);
    const maxPrice =
      req.query.maxPrice === undefined ? null : Number(req.query.maxPrice);
    if (minPrice !== null && !Number.isFinite(minPrice)) {
      return badRequest(res, 'minPrice must be a number');
    }
    if (maxPrice !== null && !Number.isFinite(maxPrice)) {
      return badRequest(res, 'maxPrice must be a number');
    }

    let items = [...store.data.products];
    if (condition) items = items.filter((p) => p.condition === condition);
    if (category) items = items.filter((p) => p.category === category);
    if (sellerId) items = items.filter((p) => p.sellerId === sellerId);
    if (seller) {
      const q = seller.toLowerCase();
      items = items.filter((p) => p.sellerName.toLowerCase().includes(q));
    }
    if (search) {
      const q = search.toLowerCase();
      items = items.filter((p) =>
        [p.name, p.category, p.condition, p.sellerName, p.description]
          .join(' ')
          .toLowerCase()
          .includes(q),
      );
    }
    if (minPrice !== null) items = items.filter((p) => p.price >= minPrice);
    if (maxPrice !== null) items = items.filter((p) => p.price <= maxPrice);

    items.sort(SORTS[sort || 'popular']);
    items = items.map(publicProduct);

    return paged(res, items, pagination(req));
  });

  // GET /products/:id
  router.get('/:id', (req, res) => {
    const product = store.data.products.find((p) => p.id === req.params.id);
    if (!product) return notFound(res, 'Product not found');
    return ok(res, { product: publicProduct(product) });
  });

  // POST /products (auth) - seller is the current user
  router.post('/', auth, (req, res) => {
    const { error, fields } = validateProductInput(req.body || {});
    if (error) return badRequest(res, error);

    const product = {
      id: `product-${crypto.randomUUID()}`,
      name: fields.name,
      condition: fields.condition,
      category: fields.category,
      price: fields.price,
      oldPrice: fields.oldPrice ?? fields.price,
      currency: 'EGP',
      rating: 0,
      reviews: 0,
      description:
        fields.description ||
        `${fields.name} (${fields.condition}) listed on ReCart Mart.`,
      conditionNote:
        fields.conditionNote || CONDITION_NOTES[fields.condition],
      sellerId: req.user.id,
      sellerName: req.user.name,
      sellerRating: 5.0,
      sellerSales: 0,
      createdAt: new Date().toISOString(),
    };
    store.data.products.unshift(product);
    store.save();
    return ok(res, { product: publicProduct(product) }, 201);
  });

  function findOwnedProduct(req, res) {
    const product = store.data.products.find((p) => p.id === req.params.id);
    if (!product) {
      notFound(res, 'Product not found');
      return null;
    }
    if (product.sellerId !== req.user.id) {
      fail(res, 403, 'FORBIDDEN', 'You can only modify your own products');
      return null;
    }
    return product;
  }

  // PUT /products/:id (auth, owner only)
  router.put('/:id', auth, (req, res) => {
    const product = findOwnedProduct(req, res);
    if (!product) return undefined;

    const { error, fields } = validateProductInput(req.body || {}, {
      partial: true,
    });
    if (error) return badRequest(res, error);
    if (Object.keys(fields).length === 0) {
      return badRequest(res, 'Nothing to update');
    }
    Object.assign(product, fields);
    store.save();
    return ok(res, { product: publicProduct(product) });
  });

  // DELETE /products/:id (auth, owner only)
  router.delete('/:id', auth, (req, res) => {
    const product = findOwnedProduct(req, res);
    if (!product) return undefined;

    store.data.products = store.data.products.filter(
      (p) => p.id !== product.id,
    );
    // Keep carts and wishlists consistent.
    for (const userId of Object.keys(store.data.carts)) {
      store.data.carts[userId] = store.data.carts[userId].filter(
        (item) => item.productId !== product.id,
      );
    }
    for (const userId of Object.keys(store.data.wishlists)) {
      store.data.wishlists[userId] = store.data.wishlists[userId].filter(
        (id) => id !== product.id,
      );
    }
    store.save();
    return ok(res, { deleted: true, id: product.id });
  });

  return router;
}

module.exports = { productsRouter, publicProduct };
