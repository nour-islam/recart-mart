'use strict';

const express = require('express');
const crypto = require('crypto');
const { ok, fail, badRequest, isNonEmptyString, isValidEmail } = require('../http');

/**
 * Paymob (Egypt) card payments — Intention API + Unified Checkout.
 *
 * Secret material comes ONLY from environment variables:
 *   PAYMOB_SECRET_KEY      egy_sk_test_... / egy_sk_live_...  (server only)
 *   PAYMOB_PUBLIC_KEY      egy_pk_test_... / egy_pk_live_...
 *   PAYMOB_INTEGRATION_ID  numeric online-card integration id
 *   PAYMOB_HMAC_SECRET     webhook verification secret        (server only)
 *   PUBLIC_BASE_URL        https://your-backend.example.com
 *
 * Without them, intention creation returns 501 PAYMENT_NOT_CONFIGURED
 * and the Flutter app stays in its clearly-labelled Test Mode.
 * See docs/PAYMENT_PAYMOB.md.
 */

const PAYMOB_BASE = process.env.PAYMOB_BASE_URL || 'https://accept.paymob.com';

function paymobConfig(env = process.env) {
  return {
    secretKey: env.PAYMOB_SECRET_KEY || '',
    publicKey: env.PAYMOB_PUBLIC_KEY || '',
    integrationId: Number(env.PAYMOB_INTEGRATION_ID) || null,
    hmacSecret: env.PAYMOB_HMAC_SECRET || '',
    publicBaseUrl: (env.PUBLIC_BASE_URL || '').replace(/\/$/, ''),
  };
}

function isConfigured(config) {
  return Boolean(
    config.secretKey && config.publicKey && config.integrationId,
  );
}

/** The 20 callback fields, in Paymob's exact HMAC order. */
const HMAC_FIELDS = [
  'amount_cents',
  'created_at',
  'currency',
  'error_occured',
  'has_parent_transaction',
  'id',
  'integration_id',
  'is_3d_secure',
  'is_auth',
  'is_capture',
  'is_refunded',
  'is_standalone_payment',
  'is_voided',
  'order.id',
  'owner',
  'pending',
  'source_data.pan',
  'source_data.sub_type',
  'source_data.type',
  'success',
];

function hmacValue(obj, path) {
  const value = path
    .split('.')
    .reduce((acc, key) => (acc == null ? acc : acc[key]), obj);
  if (value === null || value === undefined) return '';
  return String(value); // booleans -> 'true'/'false'
}

function computeHmac(obj, secret) {
  const concatenated = HMAC_FIELDS.map((field) => hmacValue(obj, field)).join(
    '',
  );
  return crypto
    .createHmac('sha512', secret)
    .update(concatenated)
    .digest('hex');
}

function verifyHmac(obj, received, secret) {
  if (!received || !secret) return false;
  const expected = computeHmac(obj, secret);
  const a = Buffer.from(expected.toLowerCase());
  const b = Buffer.from(String(received).toLowerCase());
  return a.length === b.length && crypto.timingSafeEqual(a, b);
}

function splitName(fullName) {
  const parts = String(fullName || 'ReCart Customer').trim().split(/\s+/);
  return {
    firstName: parts[0] || 'ReCart',
    lastName: parts.slice(1).join(' ') || 'Customer',
  };
}

function paymentsRouter(store, { env = process.env, fetchImpl = fetch } = {}) {
  const router = express.Router();
  if (!Array.isArray(store.data.payments)) store.data.payments = [];

  // POST /payments/paymob/intention
  // Body: { amountEgp, specialReference, customerName, email, phone, city }
  router.post('/paymob/intention', async (req, res) => {
    const config = paymobConfig(env);
    if (!isConfigured(config)) {
      return fail(
        res,
        501,
        'PAYMENT_NOT_CONFIGURED',
        'Paymob is not configured on the server. Set PAYMOB_SECRET_KEY, ' +
          'PAYMOB_PUBLIC_KEY and PAYMOB_INTEGRATION_ID (see docs/PAYMENT_PAYMOB.md).',
      );
    }
    const body = req.body || {};
    const amountEgp = Number(body.amountEgp);
    if (!Number.isFinite(amountEgp) || amountEgp <= 0) {
      return badRequest(res, 'amountEgp must be a positive number');
    }
    if (!isNonEmptyString(body.specialReference)) {
      return badRequest(res, 'specialReference is required');
    }
    if (!isValidEmail(body.email || '')) {
      return badRequest(res, 'a valid email is required');
    }
    if (!isNonEmptyString(body.phone)) {
      return badRequest(res, 'phone is required');
    }

    const amountCents = Math.round(amountEgp * 100);
    const { firstName, lastName } = splitName(body.customerName);
    const payload = {
      amount: amountCents,
      currency: 'EGP',
      payment_methods: [config.integrationId],
      items: [
        {
          name: 'ReCart Mart order',
          amount: amountCents,
          description: `Order ${body.specialReference}`,
          quantity: 1,
        },
      ],
      billing_data: {
        first_name: firstName,
        last_name: lastName,
        email: body.email,
        phone_number: body.phone,
        apartment: 'NA',
        floor: 'NA',
        street: 'NA',
        building: 'NA',
        shipping_method: 'NA',
        postal_code: 'NA',
        city: body.city || 'Cairo',
        country: 'EGY',
        state: 'NA',
      },
      customer: {
        first_name: firstName,
        last_name: lastName,
        email: body.email,
      },
      special_reference: body.specialReference,
      ...(config.publicBaseUrl
        ? {
            notification_url: `${config.publicBaseUrl}/payments/paymob/webhook`,
            redirection_url: `${config.publicBaseUrl}/payment/complete`,
          }
        : {}),
    };

    let paymobResponse;
    try {
      paymobResponse = await fetchImpl(`${PAYMOB_BASE}/v1/intention/`, {
        method: 'POST',
        headers: {
          Authorization: `Token ${config.secretKey}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify(payload),
      });
    } catch (err) {
      return fail(res, 502, 'PAYMENT_GATEWAY_UNREACHABLE', err.message);
    }
    const data = await paymobResponse.json().catch(() => ({}));
    if (!paymobResponse.ok || !data.client_secret) {
      return fail(
        res,
        502,
        'PAYMENT_GATEWAY_ERROR',
        `Paymob intention failed (HTTP ${paymobResponse.status})`,
      );
    }

    const payment = {
      specialReference: body.specialReference,
      intentionId: data.id || null,
      paymobOrderId: data.intention_order_id || null,
      amountCents,
      currency: 'EGP',
      status: 'pending',
      createdAt: new Date().toISOString(),
    };
    store.data.payments.unshift(payment);
    store.save();

    return ok(
      res,
      {
        clientSecret: data.client_secret,
        publicKey: config.publicKey,
        checkoutUrl:
          `https://eg.checkout.paymob.com/?publicKey=${config.publicKey}` +
          `&clientSecret=${data.client_secret}`,
        specialReference: body.specialReference,
        status: 'pending',
      },
      201,
    );
  });

  // POST /payments/paymob/webhook?hmac=<hex>
  // Server-to-server callback; the only source of payment truth.
  router.post('/paymob/webhook', (req, res) => {
    const config = paymobConfig(env);
    const obj = (req.body && req.body.obj) || {};
    if (!verifyHmac(obj, req.query.hmac, config.hmacSecret)) {
      return fail(res, 401, 'INVALID_HMAC', 'Webhook HMAC verification failed');
    }
    const specialReference = obj.order && obj.order.merchant_order_id;
    const success = obj.success === true && obj.pending !== true;
    let payment = store.data.payments.find(
      (p) =>
        p.specialReference === specialReference ||
        String(p.paymobOrderId) === String(obj.order && obj.order.id),
    );
    if (!payment) {
      payment = {
        specialReference: specialReference || null,
        paymobOrderId: (obj.order && obj.order.id) || null,
        amountCents: obj.amount_cents || null,
        currency: obj.currency || 'EGP',
        createdAt: new Date().toISOString(),
      };
      store.data.payments.unshift(payment);
    }
    // Idempotent: a repeated callback for the same transaction is fine.
    payment.transactionId = obj.id;
    payment.status = success ? 'paid' : obj.pending ? 'pending' : 'failed';
    payment.updatedAt = new Date().toISOString();
    store.save();
    return ok(res, { received: true, status: payment.status });
  });

  // GET /payments/paymob/status/:specialReference
  router.get('/paymob/status/:specialReference', (req, res) => {
    const payment = store.data.payments.find(
      (p) => p.specialReference === req.params.specialReference,
    );
    if (!payment) {
      return ok(res, {
        specialReference: req.params.specialReference,
        status: 'unknown',
      });
    }
    return ok(res, {
      specialReference: payment.specialReference,
      status: payment.status,
      amountCents: payment.amountCents,
      currency: payment.currency,
    });
  });

  return router;
}

module.exports = {
  paymentsRouter,
  paymobConfig,
  isConfigured,
  computeHmac,
  verifyHmac,
  HMAC_FIELDS,
};
