'use strict';

const express = require('express');
const crypto = require('crypto');
const { ok, badRequest, notFound, isNonEmptyString, isValidEmail } = require('../http');
const { requireAuth } = require('../auth');
const { cartView } = require('../cart');

const PAYMENT_METHODS = ['Cash on Delivery', 'Card'];

function ordersRouter(store, secret) {
  const router = express.Router();
  router.use(requireAuth(store, secret));

  // POST /orders - checkout: turn the current cart into an order.
  // Body: { name, phone, address, city, email?, paymentMethod? }
  router.post('/', (req, res) => {
    const body = req.body || {};
    for (const field of ['name', 'phone', 'address', 'city']) {
      if (!isNonEmptyString(body[field])) {
        return badRequest(res, `${field} is required`);
      }
    }
    if (body.email !== undefined && !isValidEmail(body.email)) {
      return badRequest(res, 'email must be valid if provided');
    }
    const paymentMethod = body.paymentMethod || 'Cash on Delivery';
    if (!PAYMENT_METHODS.includes(paymentMethod)) {
      return badRequest(
        res,
        `paymentMethod must be one of: ${PAYMENT_METHODS.join(', ')}`,
      );
    }

    const cart = cartView(store, req.user.id);
    if (cart.items.length === 0) {
      return badRequest(res, 'Your cart is empty');
    }

    store.data.counters.order += 1;
    const order = {
      id: `order-${crypto.randomUUID()}`,
      orderNumber: `RCM-${store.data.counters.order}`,
      userId: req.user.id,
      items: cart.items.map((item) => ({
        productId: item.product.id,
        name: item.product.name,
        condition: item.product.condition,
        category: item.product.category,
        price: item.product.price,
        quantity: item.quantity,
        lineTotal: item.lineTotal,
        sellerId: item.product.sellerId,
        sellerName: item.product.sellerName,
      })),
      itemCount: cart.itemCount,
      subtotal: cart.subtotal,
      deliveryFee: cart.deliveryFee,
      total: cart.total,
      currency: 'EGP',
      paymentMethod,
      status: 'Placed',
      delivery: {
        name: body.name.trim(),
        phone: body.phone.trim(),
        email: body.email ? body.email.trim() : req.user.email,
        address: body.address.trim(),
        city: body.city.trim(),
      },
      createdAt: new Date().toISOString(),
    };

    store.data.orders.unshift(order);
    store.data.carts[req.user.id] = []; // checkout clears the cart
    store.save();

    return ok(res, { order }, 201);
  });

  // GET /orders - my orders, newest first
  router.get('/', (req, res) => {
    const orders = store.data.orders.filter((o) => o.userId === req.user.id);
    return ok(res, { orders, count: orders.length });
  });

  // GET /orders/:id - one of my orders
  router.get('/:id', (req, res) => {
    const order = store.data.orders.find(
      (o) => o.id === req.params.id && o.userId === req.user.id,
    );
    if (!order) return notFound(res, 'Order not found');
    return ok(res, { order });
  });

  return router;
}

module.exports = { ordersRouter };
