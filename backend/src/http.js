'use strict';

/** Consistent JSON responses: { success, data } / { success, error }. */

function ok(res, data, status = 200) {
  return res.status(status).json({ success: true, data });
}

function fail(res, status, code, message) {
  return res
    .status(status)
    .json({ success: false, error: { code, message } });
}

function badRequest(res, message) {
  return fail(res, 400, 'VALIDATION_ERROR', message);
}

function notFound(res, message = 'Not found') {
  return fail(res, 404, 'NOT_FOUND', message);
}

/** Parse ?page=&limit= with safe bounds. */
function pagination(req) {
  const page = Math.max(1, parseInt(req.query.page, 10) || 1);
  const limit = Math.min(
    100,
    Math.max(1, parseInt(req.query.limit, 10) || 20),
  );
  return { page, limit, offset: (page - 1) * limit };
}

function paged(res, items, { page, limit, offset }) {
  return ok(res, {
    items: items.slice(offset, offset + limit),
    pagination: {
      page,
      limit,
      total: items.length,
      totalPages: Math.max(1, Math.ceil(items.length / limit)),
    },
  });
}

function isNonEmptyString(value) {
  return typeof value === 'string' && value.trim().length > 0;
}

function isValidEmail(value) {
  return (
    typeof value === 'string' && /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value)
  );
}

module.exports = {
  ok,
  fail,
  badRequest,
  notFound,
  pagination,
  paged,
  isNonEmptyString,
  isValidEmail,
};
