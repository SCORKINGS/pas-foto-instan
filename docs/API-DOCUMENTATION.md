# API Documentation — Pas Foto Instan

Base URL: `{BASE_URL}/api/v1` (contoh lokal: `http://localhost:3000/api/v1`; emulator Android: `http://10.0.2.2:3000/api/v1`).

> **Prototype akademik.** Belum ada autentikasi; jangan dipublikasikan tanpa pengamanan tambahan.

## Format Response

Sukses:
```json
{ "success": true, "message": "…", "data": { } }
```
Error:
```json
{ "success": false, "message": "…", "errors": { "field": "pesan" } }
```
`errors` hanya muncul pada validasi 422.

| Status | Arti |
|---|---|
| 200 / 201 | Berhasil / data dibuat |
| 400 | Request tidak valid (ID bukan angka, JSON rusak, field `photo` tidak ada, bukan JPEG menurut MIME, update tanpa perubahan) |
| 404 | Data / endpoint tidak ditemukan |
| 413 | File lebih besar dari `MAX_FILE_SIZE_MB` (default 5 MB) |
| 422 | Validasi gagal (field salah, file kosong/rusak/bukan JPEG asli, dimensi di luar batas) |
| 500 | Kesalahan server (pesan generik, tanpa detail internal) |

## Objek

**Registrant**
```json
{ "id": 1, "full_name": "Budi Santoso", "phone": "081234567890", "created_at": "2026-12-16 08:31:57", "updated_at": "2026-12-16 08:31:57" }
```
**Photo**
```json
{
  "id": 1, "registrant_id": 1,
  "file_name": "photo_1797381117290_da6ecbfc793a8d89.jpg",
  "file_path": "storage/photos/photo_1797381117290_da6ecbfc793a8d89.jpg",
  "photo_url": "http://localhost:3000/storage/photos/photo_1797381117290_da6ecbfc793a8d89.jpg",
  "background_color": "blue", "photo_size": "3x4",
  "width": 300, "height": 400, "file_size": 981,
  "created_at": "2026-12-16 08:31:57", "updated_at": "2026-12-16 08:31:57"
}
```
Flutter cukup memakai `photo_url` untuk menampilkan gambar (`Image.network`).

---

## 1. Health Check
`GET /health` → 200
```json
{ "success": true, "message": "Backend aktif", "data": { "status": "ok", "database": "connected", "timestamp": "2026-12-16T00:31:57.238Z" } }
```
Jika database mati → 500 `Terjadi kesalahan pada server`.

## 2. Registrants

| Method | Path | Keterangan |
|---|---|---|
| POST | `/registrants` | Buat profil (201) |
| GET | `/registrants` | Daftar profil, terbaru dulu (200) |
| GET | `/registrants/:id` | Detail (200 / 404) |
| PUT | `/registrants/:id` | Perbarui (200 / 404 / 422) |
| DELETE | `/registrants/:id` | Hapus profil **beserta semua foto dan file-nya** (200 / 404) |

Body JSON untuk POST dan PUT (PUT mengganti seluruh data, jadi kirim `full_name` selalu):

| Field | Aturan |
|---|---|
| `full_name` | wajib, maks 100 karakter (spasi tepi dipangkas) |
| `phone` | opsional / `null`; 6–20 karakter: angka, boleh diawali `+`, spasi, `-` |

Contoh POST:
```http
POST /api/v1/registrants
Content-Type: application/json

{ "full_name": "Budi Santoso", "phone": "081234567890" }
```
→ 201
```json
{ "success": true, "message": "Registrant berhasil dibuat", "data": { "id": 1, "full_name": "Budi Santoso", "phone": "081234567890", "created_at": "2026-12-16 08:31:57", "updated_at": "2026-12-16 08:31:57" } }
```
Contoh error 422:
```json
{ "success": false, "message": "Validasi gagal", "errors": { "full_name": "Nama lengkap wajib diisi" } }
```
Response DELETE:
```json
{ "success": true, "message": "Registrant dan seluruh fotonya berhasil dihapus", "data": { "deleted_photos": 2 } }
```

## 3. Photos

### POST `/registrants/:id/photos` — upload (201)
`Content-Type: multipart/form-data`

| Field | Wajib | Aturan |
|---|---|---|
| `photo` | ya | File JPG/JPEG; Content-Type part harus `image/jpeg`; isi harus JPEG valid dan dapat didekode; 100–6000 px per sisi; maks 5 MB |
| `background_color` | ya | `red`, `blue`, `white` |
| `photo_size` | ya | `2x3`, `3x4`, `4x6` |
| `width`, `height` | tidak | Bila dikirim harus **sama persis** dengan dimensi asli file (nilai dari `ProcessedPhotoResult.width/height`). Bila tidak dikirim, server memakai dimensi asli. |

Nama file dari klien diabaikan; server membuat nama unik `photo_<timestamp>_<random>.jpg`.

Contoh (curl):
```bash
curl -X POST http://localhost:3000/api/v1/registrants/1/photos \
  -F background_color=blue -F photo_size=3x4 -F width=300 -F height=400 \
  -F "photo=@pas_foto.jpg;type=image/jpeg"
```
→ 201
```json
{ "success": true, "message": "Foto berhasil diunggah", "data": { "id": 1, "registrant_id": 1, "file_name": "photo_1797381117290_da6ecbfc793a8d89.jpg", "file_path": "storage/photos/photo_1797381117290_da6ecbfc793a8d89.jpg", "photo_url": "http://localhost:3000/storage/photos/photo_1797381117290_da6ecbfc793a8d89.jpg", "background_color": "blue", "photo_size": "3x4", "width": 300, "height": 400, "file_size": 981, "created_at": "2026-12-16 08:31:57", "updated_at": "2026-12-16 08:31:57" } }
```
Error: 404 registrant tidak ada · 400 `photo` tidak dikirim / bukan `image/jpeg` · 413 terlalu besar · 422 file kosong/rusak/bukan JPEG asli/dimensi di luar batas/metadata salah, contoh:
```json
{ "success": false, "message": "Validasi gagal", "errors": { "background_color": "background_color harus salah satu dari: red, blue, white" } }
```

### GET `/registrants/:id/photos` — riwayat (200)
`data` berupa array Photo (terbaru dulu), `[]` bila belum ada. 404 bila registrant tidak ada.

### GET `/photos/:id` — detail (200 / 404)

### PUT `/photos/:id` — perbarui foto / metadata (200)
Terima `multipart/form-data` **atau** JSON (JSON hanya untuk metadata). Semua field opsional, tetapi minimal satu harus ada (jika tidak → 400).

| Field | Keterangan |
|---|---|
| `photo` | File JPG baru (aturan sama seperti upload). File lama dihapus setelah update database berhasil; `file_name`, `photo_url`, `width`, `height`, `file_size` ikut diperbarui. |
| `background_color`, `photo_size` | Seperti upload |
| `width`, `height` | Harus cocok dengan file baru (atau file yang tersimpan bila tidak ada file baru) |

Jika file baru tidak valid, data dan file lama tidak berubah.

### DELETE `/photos/:id` (200 / 404)
Menghapus record dan file fisik.
```json
{ "success": true, "message": "Foto berhasil dihapus", "data": null }
```

## 4. Akses File
`GET {BASE_URL}/storage/photos/<file_name>` → `image/jpeg` (di luar prefix `/api/v1`). File yang sudah dihapus mengembalikan 404 JSON.

## 5. Panduan Integrasi Flutter (Dio / http)
- **Upload**: kirim `multipart/form-data` dengan field `photo` (`MultipartFile.fromFile(path, contentType: MediaType('image', 'jpeg'))`) + `background_color` (`result.backgroundColor.code`), `photo_size`, `width`, `height` dari `ProcessedPhotoResult`. Pastikan `Content-Type` part benar-benar `image/jpeg`, bila tidak server menjawab 400.
- Alur: `POST /registrants` → simpan `id` → `POST /registrants/{id}/photos`. Riwayat: `GET /registrants/{id}/photos`.
- Emulator Android tidak bisa memakai `localhost`; gunakan `http://10.0.2.2:3000`. Karena memakai HTTP (bukan HTTPS), Android 9+ memerlukan `android:usesCleartextTraffic="true"` pada `AndroidManifest.xml` untuk pengembangan, dan izin `INTERNET`.
- Set `BASE_URL` backend sama dengan alamat yang diakses Flutter agar `photo_url` dapat dibuka dari perangkat.
