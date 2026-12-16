# API Documentation — Pas Foto Instan

Base URL: `{BASE_URL}/api/v1` (contoh lokal: `http://localhost:3000/api/v1`; emulator Android: `http://10.0.2.2:3000/api/v1`).

> **Prototype akademik.** Belum ada autentikasi; jangan dipublikasikan tanpa pengamanan tambahan.

## Format Response

Sukses:
```json
{ "success": true, "message": "...", "data": { } }
```
Error:
```json
{ "success": false, "message": "...", "errors": { "field": "pesan" } }
```

| Status | Arti |
|---|---|
| 200 / 201 | Berhasil / data dibuat |
| 400 | Request tidak valid (ID bukan angka, JSON rusak, field `photo` tidak ada, bukan JPEG menurut MIME, update tanpa perubahan) |
| 404 | Data / endpoint tidak ditemukan |
| 413 | File lebih besar dari `MAX_FILE_SIZE_MB` (default 5 MB) |
| 422 | Validasi gagal (field salah, file kosong/rusak/bukan JPEG asli, dimensi di luar batas) |
| 500 | Kesalahan server |

## Objek Photo

```json
{
  "id": 1,
  "file_name": "photo_1797381117290_da6ecbfc793a8d89.jpg",
  "file_path": "storage/photos/photo_1797381117290_da6ecbfc793a8d89.jpg",
  "photo_url": "http://localhost:3000/storage/photos/photo_1797381117290_da6ecbfc793a8d89.jpg",
  "background_color": "blue",
  "photo_size": "3x4",
  "width": 354,
  "height": 472,
  "file_size": 14820,
  "created_at": "2026-12-16 08:31:57",
  "updated_at": "2026-12-16 08:31:57"
}
```

---

## Endpoints

### 1. `GET /api/v1/health`
Memeriksa konektivitas backend dan MySQL.

### 2. `POST /api/v1/photos` — Upload Pas Foto (201)
`Content-Type: multipart/form-data`

| Field | Wajib | Aturan |
|---|---|---|
| `photo` | ya | File JPG/JPEG; MIME `image/jpeg`; isi JPEG valid; 100-6000 px per sisi; maks 5 MB |
| `background_color` | ya | `red`, `blue`, `white` |
| `photo_size` | ya | `2x3`, `3x4`, `4x6` |
| `width`, `height` | tidak | Bila dikirim harus sama persis dengan dimensi asli file |

### 3. `GET /api/v1/photos` — Daftar Riwayat Foto (200)
Mengembalikan array objek `Photo` terbaru terlebih dahulu.

### 4. `GET /api/v1/photos/:id` — Detail Foto (200 / 404)
Mengembalikan satu objek `Photo`.

### 5. `PUT /api/v1/photos/:id` — Perbarui Foto / Metadata (200)
Menerima `multipart/form-data` (untuk ganti file dan/atau metadata) atau JSON (untuk metadata `background_color`, `photo_size`). File lama dihapus setelah update database berhasil.

### 6. `DELETE /api/v1/photos/:id` — Hapus Foto (200 / 404)
Menghapus record di MySQL dan file fisik di `backend/storage/photos/`.

### 7. Akses Static File
`GET {BASE_URL}/storage/photos/<file_name>` -> `image/jpeg`.
