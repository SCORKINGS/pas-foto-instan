const { test, before, after } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('fs');
const os = require('os');
const path = require('path');

// Konfigurasi test: database & storage terpisah dari data development.
const tmpStorage = fs.mkdtempSync(path.join(os.tmpdir(), 'pasfoto-test-'));
process.env.DB_NAME = process.env.TEST_DB_NAME || 'pas_foto_instan_test';
process.env.STORAGE_DIR = tmpStorage;
process.env.BASE_URL = 'http://test.local';
process.env.MAX_FILE_SIZE_MB = '1';

const request = require('supertest');
const sharp = require('sharp');
const mysql = require('mysql2/promise');
const config = require('../src/config');
const app = require('../src/app');
const pool = require('../src/config/db');

const jpeg = (w = 300, h = 400, color = '#0B4EA2') =>
  sharp({ create: { width: w, height: h, channels: 3, background: color } }).jpeg().toBuffer();
const files = () => fs.readdirSync(tmpStorage);
const api = (p) => `/api/v1${p}`;

let regId;
let photoId;
let photoFile;

before(async () => {
  const conn = await mysql.createConnection({ ...config.db, database: undefined, multipleStatements: true });
  await conn.query(`CREATE DATABASE IF NOT EXISTS \`${config.db.database}\``);
  await conn.query(`USE \`${config.db.database}\``);
  await conn.query('DROP TABLE IF EXISTS photos; DROP TABLE IF EXISTS registrants;');
  await conn.query(fs.readFileSync(path.join(__dirname, '../database/migrations/001_create_tables.sql'), 'utf8'));
  await conn.end();
});

after(async () => {
  await pool.end();
  fs.rmSync(tmpStorage, { recursive: true, force: true });
});

test('1. health check', async () => {
  const r = await request(app).get(api('/health')).expect(200);
  assert.equal(r.body.success, true);
  assert.equal(r.body.data.database, 'connected');
});

test('2. create registrant (+ validasi)', async () => {
  const r = await request(app).post(api('/registrants')).send({ full_name: '  Budi Santoso ', phone: '081234567890' }).expect(201);
  assert.equal(r.body.data.full_name, 'Budi Santoso');
  regId = r.body.data.id;
  const noPhone = await request(app).post(api('/registrants')).send({ full_name: 'Tanpa Telepon' }).expect(201);
  assert.equal(noPhone.body.data.phone, null);
  const bad = await request(app).post(api('/registrants')).send({ full_name: '   ' }).expect(422);
  assert.ok(bad.body.errors.full_name);
  await request(app).post(api('/registrants')).send({ full_name: 'X', phone: 'abc' }).expect(422);
  await request(app).post(api('/registrants')).set('Content-Type', 'application/json').send('{bad json').expect(400);
});

test('3. list & 4. detail registrant', async () => {
  const l = await request(app).get(api('/registrants')).expect(200);
  assert.ok(l.body.data.length >= 2);
  const d = await request(app).get(api(`/registrants/${regId}`)).expect(200);
  assert.equal(d.body.data.id, regId);
});

test('5. update registrant', async () => {
  const r = await request(app).put(api(`/registrants/${regId}`)).send({ full_name: 'Budi S.', phone: null }).expect(200);
  assert.equal(r.body.data.full_name, 'Budi S.');
  assert.equal(r.body.data.phone, null);
  await request(app).put(api(`/registrants/${regId}`)).send({}).expect(422);
});

test('7. upload foto valid + file tersimpan + URL dapat diakses', async () => {
  const buf = await jpeg();
  const r = await request(app).post(api(`/registrants/${regId}/photos`))
    .field('background_color', 'Blue').field('photo_size', '3x4').field('width', '300').field('height', '400')
    .attach('photo', buf, { filename: '../../evil name.jpg', contentType: 'image/jpeg' }).expect(201);
  const p = r.body.data;
  photoId = p.id; photoFile = p.file_name;
  assert.equal(p.background_color, 'blue');
  assert.equal(p.width, 300); assert.equal(p.height, 400);
  assert.equal(p.file_size, buf.length);
  assert.match(p.photo_url, /^http:\/\/test\.local\/storage\/photos\/photo_\d+_[0-9a-f]{16}\.jpg$/);
  assert.ok(fs.existsSync(path.join(tmpStorage, photoFile)));
  assert.ok(!photoFile.includes('evil'));
  const img = await request(app).get(new URL(p.photo_url).pathname).expect(200);
  assert.equal(img.headers['content-type'], 'image/jpeg');
});

test('7b. upload tanpa width/height memakai dimensi asli', async () => {
  const r = await request(app).post(api(`/registrants/${regId}/photos`))
    .field('background_color', 'red').field('photo_size', '4x6').attach('photo', await jpeg(200, 300), { filename: 'a.jpg', contentType: 'image/jpeg' }).expect(201);
  assert.equal(r.body.data.width, 200);
  await request(app).delete(api(`/photos/${r.body.data.id}`)).expect(200);
});

test('12. upload tidak valid', async () => {
  const before = files().length;
  const post = () => request(app).post(api(`/registrants/${regId}/photos`));
  const meta = (r) => r.field('background_color', 'white').field('photo_size', '3x4');
  // tanpa file
  await meta(post()).expect(400);
  // MIME bukan jpeg
  const png = await sharp({ create: { width: 200, height: 200, channels: 3, background: '#fff' } }).png().toBuffer();
  await meta(post()).attach('photo', png, { filename: 'a.png', contentType: 'image/png' }).expect(400);
  // MIME jpeg tapi isi PNG
  await meta(post()).attach('photo', png, { filename: 'a.jpg', contentType: 'image/jpeg' }).expect(422);
  // file kosong
  await meta(post()).attach('photo', Buffer.alloc(0), { filename: 'a.jpg', contentType: 'image/jpeg' }).expect(422);
  // jpeg rusak (dipotong)
  const good = await jpeg(400, 400);
  const r = await meta(post()).attach('photo', good.subarray(0, 300), { filename: 'a.jpg', contentType: 'image/jpeg' }).expect(422);
  assert.ok(!JSON.stringify(r.body).includes('sharp'));
  // dimensi terlalu kecil
  await meta(post()).attach('photo', await jpeg(50, 50), { filename: 'a.jpg', contentType: 'image/jpeg' }).expect(422);
  // width tidak cocok dengan isi
  await meta(post()).field('width', '999').attach('photo', good, { filename: 'a.jpg', contentType: 'image/jpeg' }).expect(422);
  // terlalu besar (>1MB, batas test)
  const big = await sharp(require('crypto').randomBytes(1500 * 1500 * 3), { raw: { width: 1500, height: 1500, channels: 3 } }).jpeg({ quality: 100 }).toBuffer();
  assert.ok(big.length > 1024 * 1024);
  await meta(post()).attach('photo', big, { filename: 'big.jpg', contentType: 'image/jpeg' }).expect(413);
  // metadata salah
  await request(app).post(api(`/registrants/${regId}/photos`)).field('background_color', 'green').field('photo_size', '3x4')
    .attach('photo', good, { filename: 'a.jpg', contentType: 'image/jpeg' }).expect(422);
  await request(app).post(api(`/registrants/${regId}/photos`)).field('background_color', 'red').field('photo_size', '9x9')
    .attach('photo', good, { filename: 'a.jpg', contentType: 'image/jpeg' }).expect(422);
  assert.equal(files().length, before, 'tidak boleh ada file yatim setelah upload gagal');
});

test('13. ID tidak valid / tidak ditemukan', async () => {
  await request(app).get(api('/registrants/999999')).expect(404);
  await request(app).get(api('/registrants/abc')).expect(400);
  await request(app).get(api('/registrants/0')).expect(400);
  await request(app).get(api('/registrants/1;DROP')).expect(400);
  await request(app).put(api('/registrants/999999')).send({ full_name: 'x' }).expect(404);
  await request(app).delete(api('/registrants/999999')).expect(404);
  await request(app).get(api('/registrants/999999/photos')).expect(404);
  await request(app).get(api('/photos/999999')).expect(404);
  await request(app).put(api('/photos/999999')).send({ photo_size: '3x4' }).expect(404);
  await request(app).delete(api('/photos/999999')).expect(404);
  await request(app).get(api('/photos/abc')).expect(400);
  const jp = await jpeg();
  await request(app).post(api('/registrants/999999/photos')).field('background_color', 'red').field('photo_size', '3x4')
    .attach('photo', jp, { filename: 'a.jpg', contentType: 'image/jpeg' }).expect(404);
  await request(app).get(api('/tidak-ada')).expect(404);
  assert.equal(files().length, 1);
});

test('8. riwayat foto & 9. detail foto', async () => {
  const l = await request(app).get(api(`/registrants/${regId}/photos`)).expect(200);
  assert.equal(l.body.data.length, 1);
  const d = await request(app).get(api(`/photos/${photoId}`)).expect(200);
  assert.equal(d.body.data.registrant_id, regId);
});

test('10. update foto: metadata saja, lalu ganti file', async () => {
  const m = await request(app).put(api(`/photos/${photoId}`)).send({ background_color: 'red', photo_size: '4x6' }).expect(200);
  assert.equal(m.body.data.background_color, 'red');
  assert.equal(m.body.data.file_name, photoFile);

  const newBuf = await jpeg(500, 600, '#DB1514');
  const r = await request(app).put(api(`/photos/${photoId}`)).field('background_color', 'white')
    .attach('photo', newBuf, { filename: 'new.jpg', contentType: 'image/jpeg' }).expect(200);
  assert.notEqual(r.body.data.file_name, photoFile);
  assert.equal(r.body.data.width, 500);
  assert.equal(r.body.data.file_size, newBuf.length);
  assert.ok(!fs.existsSync(path.join(tmpStorage, photoFile)), 'file lama harus terhapus');
  assert.ok(fs.existsSync(path.join(tmpStorage, r.body.data.file_name)));
  photoFile = r.body.data.file_name;
  await request(app).get(new URL(r.body.data.photo_url).pathname).expect(200);

  // file baru invalid -> data & file lama tidak berubah
  await request(app).put(api(`/photos/${photoId}`)).attach('photo', Buffer.from('bukan gambar'), { filename: 'x.jpg', contentType: 'image/jpeg' }).expect(422);
  await request(app).put(api(`/photos/${photoId}`)).send({}).expect(400);
  await request(app).put(api(`/photos/${photoId}`)).send({ background_color: 'pink' }).expect(422);
  assert.deepEqual(files(), [photoFile]);
});

test('11. delete foto menghapus file fisik', async () => {
  await request(app).delete(api(`/photos/${photoId}`)).expect(200);
  assert.equal(files().length, 0);
  await request(app).get(api(`/photos/${photoId}`)).expect(404);
  await request(app).get(`/storage/photos/${photoFile}`).expect(404);
});

test('foreign key: DB menolak foto untuk registrant yang tidak ada', async () => {
  await assert.rejects(pool.execute(
    "INSERT INTO photos (registrant_id,file_name,file_path,photo_url,background_color,photo_size,width,height,file_size) VALUES (999999,'x','x','x','red','3x4',1,1,1)"
  ), (e) => e.code === 'ER_NO_REFERENCED_ROW_2');
});

test('6. delete registrant menghapus foto (cascade) dan file-nya', async () => {
  const jp = await jpeg();
  for (let i = 0; i < 2; i++) {
    await request(app).post(api(`/registrants/${regId}/photos`)).field('background_color', 'red').field('photo_size', '3x4')
      .attach('photo', jp, { filename: 'a.jpg', contentType: 'image/jpeg' }).expect(201);
  }
  assert.equal(files().length, 2);
  const r = await request(app).delete(api(`/registrants/${regId}`)).expect(200);
  assert.equal(r.body.data.deleted_photos, 2);
  assert.equal(files().length, 0);
  const [rows] = await pool.query('SELECT COUNT(*) c FROM photos WHERE registrant_id = ?', [regId]);
  assert.equal(rows[0].c, 0);
  await request(app).get(api(`/registrants/${regId}`)).expect(404);
});

test('path traversal pada static file ditolak', async () => {
  const r = await request(app).get('/storage/photos/..%2F..%2F.env');
  assert.ok([400, 403, 404].includes(r.status));
});
