'use strict';

const express = require('express');
const crypto = require('crypto');
const bcrypt = require('bcryptjs');
const { ok, fail, badRequest, isNonEmptyString, isValidEmail } = require('../http');
const { signToken, publicUser, requireAuth } = require('../auth');

function authRouter(store, secret) {
  const router = express.Router();

  // POST /auth/register { name, email, password }
  router.post('/register', async (req, res) => {
    const { name, email, password } = req.body || {};
    if (!isNonEmptyString(name)) return badRequest(res, 'name is required');
    if (!isValidEmail(email)) {
      return badRequest(res, 'a valid email is required');
    }
    if (typeof password !== 'string' || password.length < 6) {
      return badRequest(res, 'password must be at least 6 characters');
    }
    const normalizedEmail = email.trim().toLowerCase();
    const exists = store.data.users.some(
      (u) => u.email.toLowerCase() === normalizedEmail,
    );
    if (exists) {
      return fail(res, 409, 'EMAIL_TAKEN', 'Email is already registered');
    }

    const user = {
      id: `user-${crypto.randomUUID()}`,
      name: name.trim(),
      email: normalizedEmail,
      passwordHash: await bcrypt.hash(password, 10),
      role: 'buyer',
      createdAt: new Date().toISOString(),
    };
    store.data.users.push(user);
    store.save();

    return ok(
      res,
      { user: publicUser(user), token: signToken(user, secret) },
      201,
    );
  });

  // POST /auth/login { email, password }
  router.post('/login', async (req, res) => {
    const { email, password } = req.body || {};
    if (!isValidEmail(email) || typeof password !== 'string') {
      return badRequest(res, 'email and password are required');
    }
    const user = store.data.users.find(
      (u) => u.email.toLowerCase() === email.trim().toLowerCase(),
    );
    const matches =
      user && (await bcrypt.compare(password, user.passwordHash));
    if (!matches) {
      return fail(res, 401, 'INVALID_CREDENTIALS', 'Invalid email or password');
    }
    return ok(res, { user: publicUser(user), token: signToken(user, secret) });
  });

  // GET /auth/me
  router.get('/me', requireAuth(store, secret), (req, res) => {
    return ok(res, { user: publicUser(req.user) });
  });

  return router;
}

module.exports = { authRouter };
