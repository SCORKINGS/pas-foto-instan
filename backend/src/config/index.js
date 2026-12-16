const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '../../.env') });

const root = path.join(__dirname, '../..');
const num = (v, d) => (v !== undefined && v !== '' && !Number.isNaN(Number(v)) ? Number(v) : d);

module.exports = {
  port: num(process.env.PORT, 3000),
  env: process.env.NODE_ENV || 'development',
  baseUrl: (process.env.BASE_URL || `http://localhost:${num(process.env.PORT, 3000)}`).replace(/\/+$/, ''),
  db: {
    host: process.env.DB_HOST || '127.0.0.1',
    port: num(process.env.DB_PORT, 3306),
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    database: process.env.DB_NAME || 'pas_foto_instan',
  },
  upload: {
    maxFileSizeBytes: num(process.env.MAX_FILE_SIZE_MB, 5) * 1024 * 1024,
    minDimension: num(process.env.MIN_IMAGE_DIMENSION, 100),
    maxDimension: num(process.env.MAX_IMAGE_DIMENSION, 6000),
  },
  storageDir: path.resolve(root, process.env.STORAGE_DIR || 'storage/photos'),
  allowedBackgroundColors: [
    'red',
    'blue',
    'white',
    'navy',
    'sky',
    'green',
    'yellow',
    'gray',
    'beach',
    'ocean',
    'mountain',
    'sunset',
  ],
  allowedPhotoSizes: ['2x3', '3x4', '4x6'],
};
