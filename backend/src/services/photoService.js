const path = require('path');
const photoModel = require('../models/photoModel');
const registrantModel = require('../models/registrantModel');
const files = require('./fileService');
const { validatePhotoMeta } = require('../utils/validators');
const { badRequest, notFound, unprocessable } = require('../utils/errors');

const relPath = (fileName) => path.posix.join('storage/photos', fileName);

const assertDimsMatch = (meta, w, h) => {
  const errors = {};
  if (meta.width !== undefined && meta.width !== w) errors.width = `width (${meta.width}) tidak sesuai dimensi sebenarnya (${w})`;
  if (meta.height !== undefined && meta.height !== h) errors.height = `height (${meta.height}) tidak sesuai dimensi sebenarnya (${h})`;
  if (Object.keys(errors).length) throw unprocessable('Validasi gagal', errors);
};

exports.upload = async (registrantId, body, file) => {
  const meta = validatePhotoMeta(body, { required: true });
  if (!file) throw badRequest('File foto wajib diunggah pada field "photo"');
  if (!(await registrantModel.findById(registrantId))) throw notFound('Registrant tidak ditemukan');

  const info = await files.inspectJpeg(file.buffer);
  assertDimsMatch(meta, info.width, info.height);

  const fileName = files.generateFileName();
  await files.save(fileName, file.buffer);
  try {
    return await photoModel.create({
      registrant_id: registrantId,
      file_name: fileName,
      file_path: relPath(fileName),
      photo_url: files.buildUrl(fileName),
      background_color: meta.background_color,
      photo_size: meta.photo_size,
      width: info.width,
      height: info.height,
      file_size: info.size,
    });
  } catch (e) {
    await files.remove(fileName); // rollback file bila insert DB gagal (mis. registrant terhapus bersamaan)
    throw e;
  }
};

exports.listByRegistrant = async (registrantId) => {
  if (!(await registrantModel.findById(registrantId))) throw notFound('Registrant tidak ditemukan');
  return photoModel.findByRegistrant(registrantId);
};

exports.get = async (id) => {
  const photo = await photoModel.findById(id);
  if (!photo) throw notFound('Foto tidak ditemukan');
  return photo;
};

exports.update = async (id, body, file) => {
  const existing = await exports.get(id);
  const meta = validatePhotoMeta(body, { required: false });
  if (!file && !Object.keys(meta).length) throw badRequest('Tidak ada data yang diubah: kirim file "photo" dan/atau metadata');

  const changes = {};
  if (meta.background_color) changes.background_color = meta.background_color;
  if (meta.photo_size) changes.photo_size = meta.photo_size;

  let newName = null;
  if (file) {
    const info = await files.inspectJpeg(file.buffer);
    assertDimsMatch(meta, info.width, info.height);
    newName = files.generateFileName();
    await files.save(newName, file.buffer);
    Object.assign(changes, {
      file_name: newName,
      file_path: relPath(newName),
      photo_url: files.buildUrl(newName),
      width: info.width,
      height: info.height,
      file_size: info.size,
    });
  } else {
    assertDimsMatch(meta, existing.width, existing.height);
  }

  let updated;
  try {
    updated = await photoModel.update(id, changes);
  } catch (e) {
    if (newName) await files.remove(newName);
    throw e;
  }
  if (newName) await files.remove(existing.file_name); // file lama dihapus setelah DB sukses
  return updated;
};

exports.remove = async (id) => {
  const photo = await exports.get(id);
  await photoModel.remove(id);
  await files.remove(photo.file_name);
};
