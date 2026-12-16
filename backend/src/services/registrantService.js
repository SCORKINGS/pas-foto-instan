const registrantModel = require('../models/registrantModel');
const photoModel = require('../models/photoModel');
const files = require('./fileService');
const { notFound } = require('../utils/errors');

exports.get = async (id) => {
  const r = await registrantModel.findById(id);
  if (!r) throw notFound('Registrant tidak ditemukan');
  return r;
};
exports.update = async (id, data) => { await exports.get(id); return registrantModel.update(id, data); };
// FK ON DELETE CASCADE menghapus record foto; file fisiknya dibersihkan di sini.
exports.remove = async (id) => {
  await exports.get(id);
  const photos = await photoModel.findByRegistrant(id);
  await registrantModel.remove(id);
  await Promise.all(photos.map((p) => files.remove(p.file_name)));
  return { deleted_photos: photos.length };
};
