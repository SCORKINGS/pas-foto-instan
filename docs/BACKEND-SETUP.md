# Backend Setup — Pas Foto Instan

Stack: **Node.js ≥ 18 (diuji v22) + Express 4 + MySQL** (`mysql2`, `multer`, `sharp`).

> Prototype akademik: API **belum memiliki autentikasi** dan tidak ditujukan untuk penggunaan publik tanpa pengamanan tambahan (auth, HTTPS, rate limiting).

## 1. Instalasi
```bash
cd backend
npm install
cp .env.example .env      # Windows: copy .env.example .env
```

## 2. Konfigurasi `.env`
| Variabel | Keterangan |
|---|---|
| `PORT` | Port server (default 3000) |
| `BASE_URL` | Dasar `photo_url`. Emulator Android: `http://10.0.2.2:3000`; HP fisik: `http://<IP-LAN-laptop>:3000` |
| `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD`, `DB_NAME` | Koneksi MySQL (isi sendiri, jangan di-commit) |
| `MAX_FILE_SIZE_MB` | Batas upload (default 5) |
| `MIN_IMAGE_DIMENSION`, `MAX_IMAGE_DIMENSION` | Batas dimensi piksel (default 100–6000) |
| `STORAGE_DIR` | Folder foto (default `storage/photos`) |

## 3. Database
Pastikan MySQL berjalan dan user di `.env` punya hak membuat database, lalu:
```bash
npm run migrate    # membuat database + tabel registrants & photos
```
(Alternatif: jalankan `database/migrations/001_create_tables.sql` lewat phpMyAdmin/MySQL Workbench pada database kosong.)

## 4. Menjalankan
```bash
npm start          # atau: npm run dev (auto-reload)
```
Cek: `GET http://localhost:3000/api/v1/health`.
Jika Windows Firewall aktif dan Flutter dijalankan di HP fisik, izinkan port 3000.

## 5. Pengujian
- Otomatis: `npm test` (14 test; memakai database `pas_foto_instan_test` dan folder storage sementara, jadi data development aman. User DB perlu hak pada database tersebut, atau set `TEST_DB_NAME`).
- Manual: import `docs/PasFotoInstan.postman_collection.json` ke Postman. Pada request upload, pilih file JPG pada field `photo`. Jalankan berurutan dari atas; ID tersimpan otomatis ke variabel koleksi.
