# Database Schema — Pas Foto Instan

Database: **MySQL** (kompatibel MariaDB 10.11 / MySQL 8), engine InnoDB, charset `utf8mb4`.
Migrasi: `backend/database/migrations/001_create_tables.sql` (`npm run migrate`).

## Tabel `photos`

Aplikasi berfokus pada pengguna individu yang membuat pas foto diri sendiri, sehingga tabel `photos` berdiri mandiri tanpa tabel pendaftar/registrants.

| Kolom | Tipe | Constraint | Keterangan |
|---|---|---|---|
| `id` | INT UNSIGNED | PK, AUTO_INCREMENT | ID unik foto |
| `file_name` | VARCHAR(255) | NOT NULL, UNIQUE | Nama file unik buatan server |
| `file_path` | VARCHAR(500) | NOT NULL | Path relatif (`storage/photos/photo_...jpg`) |
| `photo_url` | VARCHAR(500) | NOT NULL | URL lengkap untuk `Image.network` |
| `background_color` | VARCHAR(10) | NOT NULL | `red` / `blue` / `white` |
| `photo_size` | VARCHAR(20) | NOT NULL | `2x3` / `3x4` / `4x6` |
| `width` | INT UNSIGNED | NOT NULL | Lebar gambar dalam piksel |
| `height` | INT UNSIGNED | NOT NULL | Tinggi gambar dalam piksel |
| `file_size` | BIGINT UNSIGNED | NOT NULL | Ukuran file dalam byte |
| `created_at` | DATETIME | NOT NULL, DEFAULT CURRENT_TIMESTAMP | Waktu dibuat |
| `updated_at` | DATETIME | NOT NULL, ON UPDATE CURRENT_TIMESTAMP | Waktu diperbarui |

File fisik JPG disimpan di `backend/storage/photos/` (diabaikan oleh Git).
