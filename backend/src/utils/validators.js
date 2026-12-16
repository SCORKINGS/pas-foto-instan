const { badRequest, unprocessable } = require('./errors');
const config = require('../config');

exports.parseId = (value, label = 'ID') => {
  if (!/^[1-9]\d{0,9}$/.test(String(value))) throw badRequest(`${label} harus berupa bilangan bulat positif`);
  const n = Number(value);
  if (n > 4294967295) throw badRequest(`${label} tidak valid`);
  return n;
};

const isStr = (v) => typeof v === 'string';

// partial=false -> full_name wajib (POST/PUT). Mengembalikan data bersih.
exports.validateRegistrant = (body = {}) => {
  const errors = {};
  const out = {};
  if (!isStr(body.full_name) || body.full_name.trim() === '') errors.full_name = 'Nama lengkap wajib diisi';
  else if (body.full_name.trim().length > 100) errors.full_name = 'Nama lengkap maksimal 100 karakter';
  else out.full_name = body.full_name.trim();

  if (body.phone === undefined || body.phone === null || body.phone === '') out.phone = null;
  else if (!isStr(body.phone) && typeof body.phone !== 'number') errors.phone = 'Nomor telepon tidak valid';
  else {
    const p = String(body.phone).trim();
    if (!/^\+?[0-9][0-9\s-]{5,18}$/.test(p)) errors.phone = 'Nomor telepon harus 6-20 karakter angka (boleh diawali +, spasi, atau -)';
    else out.phone = p;
  }
  if (Object.keys(errors).length) throw unprocessable('Validasi gagal', errors);
  return out;
};

const intField = (v, name, errors, { min, max }) => {
  if (v === undefined || v === null || v === '') return undefined;
  if (!/^\d+$/.test(String(v).trim())) { errors[name] = `${name} harus berupa bilangan bulat positif`; return undefined; }
  const n = Number(v);
  if (n < min || n > max) { errors[name] = `${name} harus antara ${min} dan ${max}`; return undefined; }
  return n;
};

// Validasi metadata foto. required=true untuk upload baru.
exports.validatePhotoMeta = (body = {}, { required }) => {
  const errors = {};
  const out = {};
  const { minDimension, maxDimension } = config.upload;

  if (body.background_color === undefined || body.background_color === '') {
    if (required) errors.background_color = 'background_color wajib diisi';
  } else if (!config.allowedBackgroundColors.includes(String(body.background_color).toLowerCase())) {
    errors.background_color = `background_color harus salah satu dari: ${config.allowedBackgroundColors.join(', ')}`;
  } else out.background_color = String(body.background_color).toLowerCase();

  if (body.photo_size === undefined || body.photo_size === '') {
    if (required) errors.photo_size = 'photo_size wajib diisi';
  } else if (!config.allowedPhotoSizes.includes(String(body.photo_size).toLowerCase())) {
    errors.photo_size = `photo_size harus salah satu dari: ${config.allowedPhotoSizes.join(', ')}`;
  } else out.photo_size = String(body.photo_size).toLowerCase();

  const w = intField(body.width, 'width', errors, { min: minDimension, max: maxDimension });
  const h = intField(body.height, 'height', errors, { min: minDimension, max: maxDimension });
  if (w !== undefined) out.width = w;
  if (h !== undefined) out.height = h;

  if (Object.keys(errors).length) throw unprocessable('Validasi gagal', errors);
  return out;
};
