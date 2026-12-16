const path = require('path');
const photoModel = require('../models/photoModel');
const files = require('./fileService');
const { validatePhotoMeta } = require('../utils/validators');
const { badRequest, notFound, unprocessable } = require('../utils/errors');

const relPath = (fileName) => path.posix.join('storage/photos', fileName);

const assertDimsMatch = (meta, w, h) => {
  const errors = {};
  if (meta.width !== undefined && meta.width !== w) {
    errors.width = `width (${meta.width}) tidak sesuai dimensi sebenarnya (${w})`;
  }
  if (meta.height !== undefined && meta.height !== h) {
    errors.height = `height (${meta.height}) tidak sesuai dimensi sebenarnya (${h})`;
  }
  if (Object.keys(errors).length) {
    throw unprocessable('Validasi gagal', errors);
  }
};

exports.upload = async (body, file, requestBaseUrl) => {
  const meta = validatePhotoMeta(body, { required: true });
  if (!file) {
    throw badRequest('File foto wajib diunggah pada field "photo"');
  }

  const info = await files.inspectJpeg(file.buffer);
  assertDimsMatch(meta, info.width, info.height);

  await files.ensureStorage();
  const fileName = files.generateFileName();
  await files.save(fileName, file.buffer);
  try {
    return await photoModel.create({
      file_name: fileName,
      file_path: relPath(fileName),
      photo_url: files.buildUrl(fileName, requestBaseUrl),
      background_color: meta.background_color,
      photo_size: meta.photo_size,
      width: info.width,
      height: info.height,
      file_size: info.size,
    });
  } catch (e) {
    await files.remove(fileName);
    throw e;
  }
};

exports.list = () => photoModel.findAll();

exports.get = async (id) => {
  const photo = await photoModel.findById(id);
  if (!photo) throw notFound('Foto tidak ditemukan');
  return photo;
};

exports.update = async (id, body, file, requestBaseUrl) => {
  const existing = await exports.get(id);
  const meta = validatePhotoMeta(body, { required: false });
  if (!file && !Object.keys(meta).length) {
    throw badRequest(
      'Tidak ada data yang diubah: kirim file "photo" dan/atau metadata'
    );
  }

  const changes = {};
  if (meta.background_color) changes.background_color = meta.background_color;
  if (meta.photo_size) changes.photo_size = meta.photo_size;

  let newName = null;
  if (file) {
    const info = await files.inspectJpeg(file.buffer);
    assertDimsMatch(meta, info.width, info.height);
    await files.ensureStorage();
    newName = files.generateFileName();
    await files.save(newName, file.buffer);
    Object.assign(changes, {
      file_name: newName,
      file_path: relPath(newName),
      photo_url: files.buildUrl(newName, requestBaseUrl),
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
  if (newName) await files.remove(existing.file_name);
  return updated;
};

exports.remove = async (id) => {
  const photo = await exports.get(id);
  await photoModel.remove(id);
  await files.remove(photo.file_name);
};
