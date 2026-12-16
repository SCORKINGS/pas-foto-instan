exports.ok = (res, data, message = 'Berhasil', status = 200) =>
  res.status(status).json({ success: true, message, data });
exports.created = (res, data, message = 'Data berhasil dibuat') => exports.ok(res, data, message, 201);
exports.fail = (res, status, message, errors) =>
  res.status(status).json({ success: false, message, ...(errors ? { errors } : {}) });
