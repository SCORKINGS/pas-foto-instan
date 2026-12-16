const { test, before, after } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('fs');
const os = require('os');
const path = require('path');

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

const jpeg = (w = 354, h = 472, color = '#0B4EA2') =>
  sharp({ create: { width: w, height: h, channels: 3, background: color } })
    .jpeg()
    .toBuffer();
const files = () => fs.readdirSync(tmpStorage);
const api = (p) => `/api/v1${p}`;

let photoId;
let photoFile;

before(async () => {
  const conn = await mysql.createConnection({
    ...config.db,
    database: undefined,
    multipleStatements: true,
  });
  await conn.query(`CREATE DATABASE IF NOT EXISTS \`${config.db.database}\``);
  await conn.query(`USE \`${config.db.database}\``);
  await conn.query('DROP TABLE IF EXISTS photos; DROP TABLE IF EXISTS registrants;');
  await conn.query(
    fs.readFileSync(
      path.join(__dirname, '../database/migrations/001_create_tables.sql'),
      'utf8'
    )
  );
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

test('2. upload foto valid + file tersimpan + URL dapat diakses', async () => {
  const buf = await jpeg();
  const r = await request(app)
    .post(api('/photos'))
    .field('background_color', 'Blue')
    .field('photo_size', '3x4')
    .field('width', '354')
    .field('height', '472')
    .attach('photo', buf, {
      filename: '../../evil name.jpg',
      contentType: 'image/jpeg',
    })
    .expect(201);

  const p = r.body.data;
  photoId = p.id;
  photoFile = p.file_name;
  assert.equal(p.background_color, 'blue');
  assert.equal(p.photo_size, '3x4');
  assert.equal(p.width, 354);
  assert.equal(p.height, 472);
  assert.equal(p.file_size, buf.length);
  assert.match(
    p.photo_url,
    /^http:\/\/test\.local\/storage\/photos\/photo_\d+_[0-9a-f]{16}\.jpg$/
  );
  assert.ok(fs.existsSync(path.join(tmpStorage, photoFile)));
  assert.ok(!photoFile.includes('evil'));

  const img = await request(app).get(new URL(p.photo_url).pathname).expect(200);
  assert.equal(img.headers['content-type'], 'image/jpeg');
});

test('3. upload tanpa width/height memakai dimensi asli', async () => {
  const r = await request(app)
    .post(api('/photos'))
    .field('background_color', 'red')
    .field('photo_size', '4x6')
    .attach('photo', await jpeg(472, 709), {
      filename: 'a.jpg',
      contentType: 'image/jpeg',
    })
    .expect(201);
  assert.equal(r.body.data.width, 472);
  assert.equal(r.body.data.height, 709);
  await request(app).delete(api(`/photos/${r.body.data.id}`)).expect(200);
});

test('4. validasi upload tidak valid', async () => {
  const before = files().length;
  const post = () => request(app).post(api('/photos'));
  const meta = (r) =>
    r.field('background_color', 'white').field('photo_size', '3x4');

  await meta(post()).expect(400);

  const png = await sharp({
    create: { width: 200, height: 200, channels: 3, background: '#fff' },
  })
    .png()
    .toBuffer();
  await meta(post())
    .attach('photo', png, { filename: 'a.png', contentType: 'image/png' })
    .expect(400);
  await meta(post())
    .attach('photo', png, { filename: 'a.jpg', contentType: 'image/jpeg' })
    .expect(422);
  await meta(post())
    .attach('photo', Buffer.alloc(0), {
      filename: 'a.jpg',
      contentType: 'image/jpeg',
    })
    .expect(422);

  const good = await jpeg(400, 400);
  const r = await meta(post())
    .attach('photo', good.subarray(0, 300), {
      filename: 'a.jpg',
      contentType: 'image/jpeg',
    })
    .expect(422);
  assert.ok(!JSON.stringify(r.body).includes('sharp'));

  await meta(post())
    .attach('photo', await jpeg(50, 50), {
      filename: 'a.jpg',
      contentType: 'image/jpeg',
    })
    .expect(422);
  await meta(post())
    .field('width', '999')
    .attach('photo', good, { filename: 'a.jpg', contentType: 'image/jpeg' })
    .expect(422);

  const big = await sharp(require('crypto').randomBytes(1500 * 1500 * 3), {
    raw: { width: 1500, height: 1500, channels: 3 },
  })
    .jpeg({ quality: 100 })
    .toBuffer();
  assert.ok(big.length > 1024 * 1024);
  await meta(post())
    .attach('photo', big, { filename: 'big.jpg', contentType: 'image/jpeg' })
    .expect(413);

  await request(app)
    .post(api('/photos'))
    .field('background_color', 'magenta')
    .field('photo_size', '3x4')
    .attach('photo', good, { filename: 'a.jpg', contentType: 'image/jpeg' })
    .expect(422);
  await request(app)
    .post(api('/photos'))
    .field('background_color', 'red')
    .field('photo_size', '9x9')
    .attach('photo', good, { filename: 'a.jpg', contentType: 'image/jpeg' })
    .expect(422);

  assert.equal(files().length, before);
});

test('5. list dan detail foto + validasi ID', async () => {
  const l = await request(app).get(api('/photos')).expect(200);
  assert.equal(l.body.data.length, 1);
  assert.equal(l.body.data[0].id, photoId);

  const d = await request(app).get(api(`/photos/${photoId}`)).expect(200);
  assert.equal(d.body.data.id, photoId);

  await request(app).get(api('/photos/999999')).expect(404);
  await request(app).get(api('/photos/abc')).expect(400);
  await request(app).get(api('/photos/0')).expect(400);
  await request(app).put(api('/photos/999999')).send({ photo_size: '3x4' }).expect(404);
  await request(app).delete(api('/photos/999999')).expect(404);
});

test('6. update foto: metadata saja, lalu ganti file', async () => {
  const m = await request(app)
    .put(api(`/photos/${photoId}`))
    .send({ background_color: 'red', photo_size: '4x6' })
    .expect(200);
  assert.equal(m.body.data.background_color, 'red');
  assert.equal(m.body.data.photo_size, '4x6');
  assert.equal(m.body.data.file_name, photoFile);

  const newBuf = await jpeg(472, 709, '#DB1514');
  const r = await request(app)
    .put(api(`/photos/${photoId}`))
    .field('background_color', 'white')
    .attach('photo', newBuf, { filename: 'new.jpg', contentType: 'image/jpeg' })
    .expect(200);
  assert.notEqual(r.body.data.file_name, photoFile);
  assert.equal(r.body.data.width, 472);
  assert.equal(r.body.data.height, 709);
  assert.equal(r.body.data.file_size, newBuf.length);
  assert.ok(!fs.existsSync(path.join(tmpStorage, photoFile)));
  assert.ok(fs.existsSync(path.join(tmpStorage, r.body.data.file_name)));
  photoFile = r.body.data.file_name;

  await request(app)
    .put(api(`/photos/${photoId}`))
    .attach('photo', Buffer.from('bukan gambar'), {
      filename: 'x.jpg',
      contentType: 'image/jpeg',
    })
    .expect(422);
  await request(app).put(api(`/photos/${photoId}`)).send({}).expect(400);
  assert.deepEqual(files(), [photoFile]);
});

test('7. delete foto menghapus file fisik', async () => {
  await request(app).delete(api(`/photos/${photoId}`)).expect(200);
  assert.equal(files().length, 0);
  await request(app).get(api(`/photos/${photoId}`)).expect(404);
  await request(app).get(`/storage/photos/${photoFile}`).expect(404);
});

test('8. path traversal pada static file ditolak', async () => {
  const r = await request(app).get('/storage/photos/..%2F..%2F.env');
  assert.ok([400, 403, 404].includes(r.status));
});
