'use strict';

const express = require('express');
const { ok, notFound, pagination, paged } = require('../http');
const { publicProduct } = require('./products');

function sellerProfile(store, user) {
  const listings = store.data.products.filter((p) => p.sellerId === user.id);
  const rated = listings.filter((p) => p.reviews > 0);
  const rating = rated.length
    ? Number(
        (
          rated.reduce((sum, p) => sum + p.sellerRating, 0) / rated.length
        ).toFixed(1),
      )
    : 5.0;
  return {
    id: user.id,
    name: user.name,
    role: user.role,
    rating,
    sales: listings.reduce((max, p) => Math.max(max, p.sellerSales || 0), 0),
    listingsCount: listings.length,
    memberSince: user.createdAt,
  };
}

function sellersRouter(store) {
  const router = express.Router();

  // GET /sellers - every user who has at least one listing
  router.get('/', (req, res) => {
    const sellerIds = new Set(store.data.products.map((p) => p.sellerId));
    const sellers = store.data.users
      .filter((u) => sellerIds.has(u.id))
      .map((u) => sellerProfile(store, u))
      .sort((a, b) => b.listingsCount - a.listingsCount);
    return ok(res, { sellers });
  });

  // GET /sellers/:id
  router.get('/:id', (req, res) => {
    const user = store.data.users.find((u) => u.id === req.params.id);
    if (!user) return notFound(res, 'Seller not found');
    return ok(res, { seller: sellerProfile(store, user) });
  });

  // GET /sellers/:id/products?page=&limit=
  router.get('/:id/products', (req, res) => {
    const user = store.data.users.find((u) => u.id === req.params.id);
    if (!user) return notFound(res, 'Seller not found');
    const items = store.data.products
      .filter((p) => p.sellerId === user.id)
      .map(publicProduct);
    return paged(res, items, pagination(req));
  });

  return router;
}

module.exports = { sellersRouter };
