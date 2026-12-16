const fs = require('fs/promises');
const path = require('path');
const crypto = require('crypto');
const sharp = require('sharp');
const config = require('../config');
const { unprocessable } = require('../utils/errors');

exports.ensureStorage = () => fs.mkdir(config.storageDir, { recursive: true });

// Nama file dibuat server (tidak memakai nama dari klien) -> aman dari path traversal & bentrok.
exports.generateFileName = () => `photo_${Date.now()}_${crypto.randomBytes(8).toString('hex')}.jpg`;

// Pastikan path akhir tetap berada di dalam storageDir.
exports.resolveSafe = (fileName) => {
  const base = path.basename(fileName);
  const full = path.resolve(config.storageDir, base);
  if (path.dirname(full) !== config.storageDir) throw new Error('Path tidak valid');
  return full;
};

exports.buildUrl = (fileName, requestBaseUrl) => {
  const base = (process.env.BASE_URL && process.env.BASE_URL.trim())
    ? config.baseUrl
    : (requestBaseUrl || config.baseUrl).replace(/\/+$/, '');
  return `${base}/storage/photos/${encodeURIComponent(fileName)}`;
};

// Validasi isi buffer: harus benar-benar JPEG yang bisa didekode + dimensi wajar.
exports.inspectJpeg = async (buffer) => {
  if (!buffer || buffer.length === 0) throw unprocessable('File foto kosong');
  let meta;
  try {
    meta = await sharp(buffer, { failOn: 'error' }).metadata();
    if (meta.format !== 'jpeg') throw new Error('bukan jpeg');
    await sharp(buffer, { failOn: 'error' }).raw().toBuffer(); // paksa dekode penuh -> deteksi file rusak
  } catch (e) {
    if (meta && meta.format && meta.format !== 'jpeg') throw unprocessable('File harus berupa gambar JPG/JPEG yang valid');
    throw unprocessable('File bukan gambar JPG/JPEG yang valid atau rusak');
  }
  const { minDimension, maxDimension } = config.upload;
  if (meta.width < minDimension || meta.height < minDimension || meta.width > maxDimension || meta.height > maxDimension) {
    throw unprocessable(`Dimensi gambar harus antara ${minDimension}x${minDimension} dan ${maxDimension}x${maxDimension} piksel`);
  }
  return { width: meta.width, height: meta.height, size: buffer.length };
};

exports.save = async (fileName, buffer) => {
  const full = exports.resolveSafe(fileName);
  await fs.writeFile(full, buffer, { flag: 'wx' });
  return full;
};

// Hapus file; tidak error bila file sudah tidak ada.
exports.remove = async (fileName) => {
  try { await fs.unlink(exports.resolveSafe(fileName)); }
  catch (e) { if (e.code !== 'ENOENT') console.error('Gagal menghapus file:', e.code); }
};
