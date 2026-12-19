'use strict';

const { publicProduct } = require('./routes/products');

/** Same delivery rule as the Flutter app. */
const FREE_DELIVERY_THRESHOLD = 5000; // EGP
const DELIVERY_FEE = 60; // EGP

function cartItems(store, userId) {
  if (!store.data.carts[userId]) store.data.carts[userId] = [];
  return store.data.carts[userId];
}

/** Cart with product details and totals, ready to return as JSON. */
function cartView(store, userId) {
  const items = cartItems(store, userId)
    .map((item) => {
      const product = store.data.products.find(
        (p) => p.id === item.productId,
      );
      if (!product) return null;
      return {
        product: publicProduct(product),
        quantity: item.quantity,
        lineTotal: product.price * item.quantity,
      };
    })
    .filter(Boolean);

  const subtotal = items.reduce((sum, item) => sum + item.lineTotal, 0);
  const deliveryFee =
    subtotal === 0 || subtotal >= FREE_DELIVERY_THRESHOLD ? 0 : DELIVERY_FEE;

  return {
    items,
    itemCount: items.reduce((sum, item) => sum + item.quantity, 0),
    subtotal,
    deliveryFee,
    freeDeliveryThreshold: FREE_DELIVERY_THRESHOLD,
    total: subtotal + deliveryFee,
    currency: 'EGP',
  };
}

module.exports = { cartItems, cartView, FREE_DELIVERY_THRESHOLD, DELIVERY_FEE };
