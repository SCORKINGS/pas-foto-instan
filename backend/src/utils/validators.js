const { badRequest, unprocessable } = require('./errors');
const config = require('../config');

exports.parseId = (value, label = 'ID') => {
  if (!/^[1-9]\d{0,9}$/.test(String(value))) {
    throw badRequest(`${label} harus berupa bilangan bulat positif`);
  }
  const n = Number(value);
  if (n > 4294967295) {
    throw badRequest(`${label} tidak valid`);
  }
  return n;
};

const intField = (v, name, errors, { min, max }) => {
  if (v === undefined || v === null || v === '') return undefined;
  if (!/^\d+$/.test(String(v).trim())) {
    errors[name] = `${name} harus berupa bilangan bulat positif`;
    return undefined;
  }
  const n = Number(v);
  if (n < min || n > max) {
    errors[name] = `${name} harus antara ${min} dan ${max}`;
    return undefined;
  }
  return n;
};

exports.validatePhotoMeta = (body = {}, { required }) => {
  const errors = {};
  const out = {};
  const { minDimension, maxDimension } = config.upload;

  if (body.background_color === undefined || body.background_color === '') {
    if (required) errors.background_color = 'background_color wajib diisi';
  } else if (
    !config.allowedBackgroundColors.includes(
      String(body.background_color).toLowerCase()
    )
  ) {
    errors.background_color = `background_color harus salah satu dari: ${config.allowedBackgroundColors.join(', ')}`;
  } else {
    out.background_color = String(body.background_color).toLowerCase();
  }

  if (body.photo_size === undefined || body.photo_size === '') {
    if (required) errors.photo_size = 'photo_size wajib diisi';
  } else if (
    !config.allowedPhotoSizes.includes(String(body.photo_size).toLowerCase())
  ) {
    errors.photo_size = `photo_size harus salah satu dari: ${config.allowedPhotoSizes.join(', ')}`;
  } else {
    out.photo_size = String(body.photo_size).toLowerCase();
  }

  const w = intField(body.width, 'width', errors, {
    min: minDimension,
    max: maxDimension,
  });
  const h = intField(body.height, 'height', errors, {
    min: minDimension,
    max: maxDimension,
  });
  if (w !== undefined) out.width = w;
  if (h !== undefined) out.height = h;

  if (Object.keys(errors).length) {
    throw unprocessable('Validasi gagal', errors);
  }
  return out;
};
