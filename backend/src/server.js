const app = require('./app');
const config = require('./config');
const pool = require('./config/db');
const { ensureStorage } = require('./services/fileService');

(async () => {
  await ensureStorage();
  try {
    await pool.query('SELECT 1');
    console.log('Database MySQL terhubung');
  } catch (e) {
    console.error('Gagal terhubung ke database:', e.code || e.message, '- periksa .env dan jalankan "npm run migrate"');
  }
  app.listen(config.port, '0.0.0.0', () => console.log(`Pas Foto Instan API berjalan di port ${config.port} (${config.baseUrl})`));
})();
