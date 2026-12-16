# Database Schema — Pas Foto Instan

Database: **MySQL** (diuji pada MariaDB 10.11, kompatibel MySQL 8). Engine InnoDB, charset `utf8mb4`.
Migrasi: `backend/database/migrations/001_create_tables.sql` (dijalankan dengan `npm run migrate`).

## ERD

```
┌──────────────────────┐ 1          N ┌─────────────────────────────┐
│ registrants          │──────────────│ photos                      │
├──────────────────────┤              ├─────────────────────────────┤
│ id (PK)              │              │ id (PK)                     │
│ full_name  NOT NULL  │              │ registrant_id (FK) NOT NULL │
│ phone      NULL      │              │ file_name   UNIQUE          │
│ created_at           │              │ file_path, photo_url        │
│ updated_at           │              │ background_color, photo_size│
└──────────────────────┘              │ width, height, file_size    │
                                      │ created_at, updated_at      │
                                      └─────────────────────────────┘
```

Satu registrant dapat memiliki banyak foto (one-to-many).

## Tabel `registrants`

| Kolom | Tipe | Constraint | Keterangan |
|---|---|---|---|
| id | INT UNSIGNED | PK, AUTO_INCREMENT | |
| full_name | VARCHAR(100) | NOT NULL | Nama pemilik foto |
| phone | VARCHAR(20) | NULL | Opsional |
| created_at | DATETIME | NOT NULL, default CURRENT_TIMESTAMP | |
| updated_at | DATETIME | NOT NULL, ON UPDATE CURRENT_TIMESTAMP | |

## Tabel `photos`

| Kolom | Tipe | Constraint | Keterangan |
|---|---|---|---|
| id | INT UNSIGNED | PK, AUTO_INCREMENT | |
| registrant_id | INT UNSIGNED | NOT NULL, FK → registrants.id, index | |
| file_name | VARCHAR(255) | NOT NULL, UNIQUE | Nama file unik buatan server |
| file_path | VARCHAR(500) | NOT NULL | Path relatif, mis. `storage/photos/photo_...jpg` |
| photo_url | VARCHAR(500) | NOT NULL | URL lengkap (berdasarkan `BASE_URL`) |
| background_color | VARCHAR(10) | NOT NULL | `red` / `blue` / `white` |
| photo_size | VARCHAR(20) | NOT NULL | `2x3` / `3x4` / `4x6` |
| width | INT UNSIGNED | NOT NULL | Piksel |
| height | INT UNSIGNED | NOT NULL | Piksel |
| file_size | BIGINT UNSIGNED | NOT NULL | Byte |
| created_at / updated_at | DATETIME | NOT NULL | Seperti di atas |

Foreign key: `fk_photos_registrant` — `ON DELETE CASCADE ON UPDATE CASCADE`.
Menghapus registrant otomatis menghapus record fotonya di database; file fisiknya dihapus oleh service backend.

Foto disimpan sebagai **file** di `backend/storage/photos/`, bukan BLOB. Database hanya menyimpan path, URL, dan metadata.

Catatan: nilai `created_at`/`updated_at` berupa string `YYYY-MM-DD HH:MM:SS` pada zona waktu server database.
