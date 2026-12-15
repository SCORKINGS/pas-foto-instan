# pas-foto-instan

Project UAS Pemrograman Mobile Kelompok 6 — Aplikasi Pas Foto Instan berbasis Flutter, Google ML Kit Selfie Segmentation, dan REST API.

## Struktur Modul Mobile

Proyek Flutter berada di folder `mobile/` dengan arsitektur MVC + GetX:

- `mobile/lib/app/models/`: model opsi warna (`red`, `blue`, `white`), hasil segmentasi, hasil pemrosesan JPG, dan exception.
- `mobile/lib/app/services/`: `SelfieSegmentationService` (ML Kit `SegmenterMode.single`) dan `PhotoProcessingService` (alpha blending di isolate & ekspor JPG).
- `mobile/lib/app/controllers/`: `PhotoProcessingController` (GetX).
- `mobile/lib/app/bindings/`: `PhotoProcessingBinding`.
- `mobile/lib/app/views/`: `PhotoTestView` (Developer Preview).
- `mobile/lib/app/utils/`: `ImageUtils`.
- `docs/ML-PHOTO-SERVICE.md`: dokumentasi teknis dan kontrak integrasi UI / REST API.

## Cara Menjalankan

Pastikan Flutter SDK, Android SDK (`compileSdk 36`, `minSdk 23`), dan Java 17/21 (Android Studio JBR) tersedia.

```powershell
cd mobile
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

Untuk menguji segmentasi Google ML Kit secara langsung, hubungkan perangkat Android fisik (USB Debugging aktif) dan jalankan:

```powershell
cd mobile
flutter devices
flutter run
```
