const { fail } = require('../utils/response');

exports.notFoundHandler = (req, res) => fail(res, 404, 'Endpoint tidak ditemukan');

// eslint-disable-next-line no-unused-vars
exports.errorHandler = (err, req, res, next) => {
  if (err.type === 'entity.parse.failed') return fail(res, 400, 'Body JSON tidak valid');
  if (err.type === 'entity.too.large') return fail(res, 413, 'Body request terlalu besar');
  if (err.status && err.status < 500) return fail(res, err.status, err.message, err.details);
  console.error('[ERROR]', err.code || err.name, err.message);
  return fail(res, 500, 'Terjadi kesalahan pada server');
};
