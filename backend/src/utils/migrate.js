const fs = require('fs');
const path = require('path');
const mysql = require('mysql2/promise');
const config = require('../config');

(async () => {
  const conn = await mysql.createConnection({ ...config.db, database: undefined, multipleStatements: true });
  const db = conn.escapeId(config.db.database);
  await conn.query(`CREATE DATABASE IF NOT EXISTS ${db} CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci`);
  await conn.query(`USE ${db}`);
  const dir = path.join(__dirname, '../../database/migrations');
  for (const f of fs.readdirSync(dir).filter((x) => x.endsWith('.sql')).sort()) {
    await conn.query(fs.readFileSync(path.join(dir, f), 'utf8'));
    console.log('Migrasi dijalankan:', f);
  }
  await conn.end();
})().catch((e) => { console.error('Migrasi gagal:', e.code || e.message); process.exit(1); });
