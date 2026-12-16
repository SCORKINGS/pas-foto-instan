# Pas Foto Instan (Kelompok 6)

Aplikasi Android untuk membuat pas foto otomatis (pengguna individu) berbasis **Flutter (GetX MVC)**, **Google ML Kit Selfie Segmentation**, dan **REST API Node.js + Express + MySQL**.

## Anggota Kelompok 6
- **M. Najwan Fahraya Ramdhiya** — Google ML Kit Selfie Segmentation & Photo Processing Engine
- **Nurus Shofa** — Flutter UI & User Experience
- **Muhammad Hanif** — Backend REST API & MySQL

## Struktur Proyek

```text
pas-foto-instan/
├── android/          # Konfigurasi Android (com.kelompok6.pasfoto, compileSdk 36)
├── backend/          # REST API Node.js + Express + MySQL (CRUD foto)
├── docs/             # Dokumentasi API, database, backend setup, dan ML service
├── lib/app/          # Aplikasi Flutter (bindings, controllers, core, data, models, services, utils, views, widgets)
└── test/             # Unit test ML compositing, HTTP API client, dan widget test
```

## Menjalankan Aplikasi Flutter

```powershell
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

Untuk menjalankan di perangkat Android fisik / emulator:
```powershell
flutter devices
flutter run
```

## Menjalankan Backend REST API

Lihat panduan lengkap di [docs/BACKEND-SETUP.md](docs/BACKEND-SETUP.md), [docs/API-DOCUMENTATION.md](docs/API-DOCUMENTATION.md), dan [docs/DATABASE-SCHEMA.md](docs/DATABASE-SCHEMA.md).

```powershell
cd backend
npm ci
copy .env.example .env   # isi kredensial MySQL lokal
npm run migrate
npm start
```

Di aplikasi Flutter (tab **Profil & Preferensi** -> **Koneksi Backend REST API**):
- Android Emulator: `http://10.0.2.2:3000`
- Perangkat fisik (LAN yang sama): `http://<IP-LAN-komputer>:3000`
