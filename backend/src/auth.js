'use strict';

const jwt = require('jsonwebtoken');
const { fail } = require('./http');

function signToken(user, secret) {
  return jwt.sign(
    { sub: user.id, email: user.email, name: user.name },
    secret,
    { expiresIn: '7d' },
  );
}

/** Public view of a user - never leaks the password hash. */
function publicUser(user) {
  return {
    id: user.id,
    name: user.name,
    email: user.email,
    role: user.role,
    createdAt: user.createdAt,
  };
}

/** Express middleware: requires `Authorization: Bearer <token>`. */
function requireAuth(store, secret) {
  return (req, res, next) => {
    const header = req.get('authorization') || '';
    const [scheme, token] = header.split(' ');
    if (scheme !== 'Bearer' || !token) {
      return fail(
        res,
        401,
        'UNAUTHORIZED',
        'Missing or invalid Authorization header. Use: Bearer <token>',
      );
    }
    try {
      const payload = jwt.verify(token, secret);
      const user = store.data.users.find((u) => u.id === payload.sub);
      if (!user) {
        return fail(res, 401, 'UNAUTHORIZED', 'User no longer exists');
      }
      req.user = user;
      return next();
    } catch (err) {
      return fail(res, 401, 'UNAUTHORIZED', 'Invalid or expired token');
    }
  };
}

module.exports = { signToken, publicUser, requireAuth };
