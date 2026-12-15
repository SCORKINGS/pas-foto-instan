# Dokumentasi Integrasi ML Kit & Photo Processing Engine

Dokumen ini menjadi kontrak teknis untuk modul **Selfie Segmentation** dan **Photo Processing Engine** pada proyek **Pas Foto Instan** (Kelompok 6).

---

## 1. Arsitektur Singkat

Modul berada di `mobile/lib/app/`:
- `models/`: `BackgroundColorOption`, `PhotoProcessingOptions`, `SegmentationResult`, `ProcessedPhotoResult`, `PhotoProcessingException`.
- `services/`:
  - `SelfieSegmentationService` (`MlKitSelfieSegmentationService`): wrapper Google ML Kit (`SegmenterMode.single`, `enableRawSizeMask: false`).
  - `PhotoProcessingService` (`DefaultPhotoProcessingService`): orkestrasi validasi input, normalisasi orientasi EXIF, segmentasi, alpha blending di background isolate, dan ekspor JPG.
- `controllers/`: `PhotoProcessingController` (GetX state management).
- `bindings/`: `PhotoProcessingBinding` (GetX dependency injection).
- `views/`: `PhotoTestView` (Developer Preview terpisah dari UI final).
- `utils/`: `ImageUtils` (decode, bake EXIF orientation, bilinear mask resampling, alpha blending, JPG encoding).

---

## 2. Cara Kerja Selfie Segmentation & Compositing

1. **Validasi & Normalisasi Input**: file foto diperiksa keberadaannya, ukuran non-zero, ekstensi yang didukung (`.jpg`, `.jpeg`, `.png`, `.webp`, `.bmp`), lalu didekode via `package:image`. Jika metadata EXIF memiliki rotasi (`orientation != 1`), orientasi di-bake ke piksel tegak terlebih dahulu sebelum masuk ke `InputImage.fromFilePath(...)` agar koordinat gambar dan mask selalu sejajar.
2. **Inferensi ML Kit**: `SelfieSegmenter` berjalan pada `SegmenterMode.single` (`SINGLE_IMAGE_MODE`) dan menghasilkan `SegmentationMask` berisi `width`, `height`, dan daftar nilai confidence foreground `confidences` (`0.0..1.0`).
3. **Verifikasi & Resampling Mask**: jika ukuran mask berbeda dari dimensi gambar, dilakukan *bilinear resampling* (`ImageUtils.resampleMaskBilinear`). Bila sama, mask dipakai langsung tanpa resampling.
4. **Alpha Blending di Isolate**: pemrosesan piksel dijalankan di `Isolate.run` menggunakan formula:
   `Output = Mask * Foreground + (1 - Mask) * Background`
   dengan *3x3 edge smoothing* ringan pada piksel transisi tepi rambut/tubuh.
5. **Ekspor JPG**: hasil dikodekan ke JPG (`encodeJpg`) dengan kualitas sesuai opsi dan disimpan ke direktori dokumen aplikasi (`pas_foto_instan/`).

---

## 3. Kontrak Pemanggilan untuk UI (Shofa)

Gunakan GetX binding (`PhotoProcessingBinding`) atau inject `PhotoProcessingService`:

```dart
final photoService = Get.find<PhotoProcessingService>();

final ProcessedPhotoResult result = await photoService.processPhoto(
  inputFile: selectedImageFile,
  options: const PhotoProcessingOptions(
    backgroundColor: BackgroundColorOption.blue,
  ),
);
```

Kontrak fungsi utama:

```dart
Future<ProcessedPhotoResult> processPhoto({
  required File inputFile,
  required PhotoProcessingOptions options,
});
```

Untuk mengganti warna latar (`red`, `blue`, `white`) tanpa menjalankan ulang inferensi ML Kit pada foto yang sama:
1. Panggil `processPhotoWithMask(...)` sekali untuk mendapatkan `PhotoProcessingBundle` (`result` + `segmentation`).
2. Panggil `reprocessWithMask(inputFile: ..., segmentation: bundle.segmentation, options: ...)` saat pengguna mengganti warna latar.

Untuk menyimpan salinan final JPG secara eksplisit:

```dart
final File savedFile = await photoService.exportJpg(result: result);
```

Jangan lupa memanggil `photoService.dispose()` (sudah otomatis dilakukan di `PhotoProcessingController.onClose()`) agar resource native `SelfieSegmenter.close()` dilepas.

---

## 4. Parameter (`PhotoProcessingOptions`)

| Parameter | Tipe | Default | Keterangan |
| :--- | :--- | :--- | :--- |
| `backgroundColor` | `BackgroundColorOption` | `BackgroundColorOption.red` | Pilihan: `red` (`#DB1514`), `blue` (`#0B4EA2`), `white` (`#FFFFFF`). |
| `jpgQuality` | `int` | `92` | Kualitas kompresi JPG (`1..100`). |
| `recommendedMinDimension` | `int` | `256` | Batas rekomendasi minimum ML Kit. Foto di bawah nilai ini tetap diproses dengan peringatan di `result.warnings`. |
| `maxProcessingDimension` | `int?` | `2048` | Batas sisi terpanjang saat pemrosesan (rasio aspek tetap dijaga) untuk mencegah kehabisan memori di perangkat. |
| `applyEdgeSmoothing` | `bool` | `true` | Mengaktifkan perataan tepi mask `3x3` pada area transisi. |
| `outputDirectoryPath` | `String?` | `null` | Opsional; jika `null`, menggunakan direktori aplikasi via `path_provider`. |
| `outputFileNamePrefix` | `String` | `'pas_foto'` | Awalan nama file JPG output. |

---

## 5. Output & Metadata untuk Multipart Upload (Hanif)

`ProcessedPhotoResult` menyediakan:
- `outputFile` (`File`): file `.jpg` hasil akhir yang siap dikirim via multipart upload.
- `bytes` (`Uint8List`): byte array JPG (berguna untuk `Image.memory` maupun upload dari memori).
- `width` (`int`), `height` (`int`): dimensi output aktual (rasio aspek terjaga).
- `format` (`String`): `'jpg'`.
- `fileSizeBytes` (`int`): ukuran file dalam byte.
- `backgroundColor` (`BackgroundColorOption`): warna background terpilih (`code`, `label`, `hex`).
- `warnings` (`List<String>`): peringatan non-fatal (misalnya resolusi < 256px atau foto terlalu gelap).

Untuk menyertakan metadata bersama request multipart API (ketika kontrak endpoint backend sudah disepakati), panggil `result.toMetadataMap()`:

```dart
final Map<String, dynamic> metadata = result.toMetadataMap();
// Berisi: filePath, fileName, mimeType ('image/jpeg'), format ('jpg'),
// width, height, fileSizeBytes, backgroundColor ('red'|'blue'|'white'),
// backgroundHex ('#DB1514'|'#0B4EA2'|'#FFFFFF'), maskWidth, maskHeight,
// processingDurationMs, warnings.
```

---

## 6. Error Handling

Seluruh kegagalan validasi, dekode, segmentasi, atau penyimpanan melempar `PhotoProcessingException` dengan `code` (`PhotoProcessingErrorCode`) dan `message` berbahasa Indonesia yang aman ditampilkan langsung ke pengguna:

- `fileNotFound`: file foto tidak ditemukan.
- `emptyFile`: file berukuran 0 byte.
- `unsupportedFormat`: ekstensi file bukan JPG/PNG/WebP/BMP.
- `corruptImage`: file rusak atau gagal didekode.
- `invalidDimensions`: dimensi gambar tidak valid (`<= 0`).
- `segmentationFailed`: ML Kit gagal memproses atau service sudah ditutup.
- `noSubjectDetected`: tidak ada subjek manusia terdeteksi pada mask.
- `maskMismatch`: ukuran buffer mask tidak sesuai `maskWidth * maskHeight`.
- `exportFailed`: gagal menulis file JPG ke penyimpanan.

---

## 7. Pengujian Service

### Unit Test (Tanpa Perangkat Android)
Unit test memakai `FakeSelfieSegmentationService` dan mask sintetis di `mobile/test/services/photo_processing_service_test.dart`:

```powershell
cd mobile
flutter test
```

### Pengujian End-to-End ML Kit Native (Memerlukan Perangkat Android Fisik)
Model native `google_mlkit_selfie_segmentation` berjalan di perangkat Android fisik:
1. Hubungkan HP Android (USB Debugging aktif) lalu cek dengan `flutter devices`.
2. Jalankan `flutter run` di folder `mobile/`.
3. Uji melalui Developer Preview (`PhotoTestView`) untuk foto galeri/kamera (latar polos, latar kompleks, rambut panjang, pencahayaan rendah, dan foto resolusi kecil).
