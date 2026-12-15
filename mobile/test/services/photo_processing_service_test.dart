import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pas_foto_instan/app/models/background_color_option.dart';
import 'package:pas_foto_instan/app/models/photo_processing_exception.dart';
import 'package:pas_foto_instan/app/models/photo_processing_options.dart';
import 'package:pas_foto_instan/app/models/segmentation_result.dart';
import 'package:pas_foto_instan/app/services/photo_processing_service.dart';
import 'package:pas_foto_instan/app/services/selfie_segmentation_service.dart';

class FakeSelfieSegmentationService implements SelfieSegmentationService {
  FakeSelfieSegmentationService(this.maskBuilder);

  final SegmentationResult Function(int sourceWidth, int sourceHeight)
      maskBuilder;

  bool closed = false;

  @override
  Future<SegmentationResult> segmentImageFile(
    File imageFile, {
    int? sourceWidth,
    int? sourceHeight,
    bool skipOrientationNormalization = false,
  }) async {
    final width = sourceWidth ?? 256;
    final height = sourceHeight ?? 256;
    return maskBuilder(width, height);
  }

  @override
  Future<void> close() async {
    closed = true;
  }
}

Future<File> _createSolidTestImage({
  required Directory dir,
  required String name,
  required int width,
  required int height,
  required int r,
  required int g,
  required int b,
  int? exifOrientation,
}) async {
  final image = img.Image(width: width, height: height, numChannels: 3);
  for (final pixel in image) {
    pixel
      ..r = r
      ..g = g
      ..b = b;
  }
  if (exifOrientation != null) {
    image.exif.imageIfd.orientation = exifOrientation;
  }
  final file = File('${dir.path}${Platform.pathSeparator}$name');
  await file.writeAsBytes(img.encodeJpg(image, quality: 100), flush: true);
  return file;
}

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('pas_foto_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  DefaultPhotoProcessingService buildService(
    SegmentationResult Function(int w, int h) builder,
  ) {
    return DefaultPhotoProcessingService(
      segmentationService: FakeSelfieSegmentationService(builder),
      outputDirectoryResolver: () async => tempDir,
    );
  }

  test(
    '1-2-3. Foreground 1.0 preserves original, background 0.0 uses target, and 0.5 alpha blends',
    () async {
      // Foreground RGB(40, 200, 120) blended against white RGB(255, 255, 255).
      final inputFile = await _createSolidTestImage(
        dir: tempDir,
        name: 'subject.jpg',
        width: 300,
        height: 300,
        r: 40,
        g: 200,
        b: 120,
      );

      final service = buildService((w, h) {
        final mask = Float32List(w * h);
        for (var y = 0; y < h; y++) {
          for (var x = 0; x < w; x++) {
            if (x < 100) {
              mask[y * w + x] = 1.0; // Foreground region
            } else if (x < 200) {
              mask[y * w + x] = 0.5; // Semi-transparent boundary region
            } else {
              mask[y * w + x] = 0.0; // Background region
            }
          }
        }
        return SegmentationResult(
          maskWidth: w,
          maskHeight: h,
          confidences: mask,
          sourceWidth: w,
          sourceHeight: h,
        );
      });

      final result = await service.processPhoto(
        inputFile: inputFile,
        options: PhotoProcessingOptions(
          backgroundColor: BackgroundColorOption.white,
          jpgQuality: 100,
          outputDirectoryPath: tempDir.path,
        ),
      );

      final decoded = img.decodeJpg(result.bytes)!;
      final fgPixel = decoded.getPixel(40, 150);
      final blendPixel = decoded.getPixel(150, 150);
      final bgPixel = decoded.getPixel(260, 150);

      // Foreground (mask 1.0) -> ~ (40, 200, 120)
      expect(fgPixel.r.toInt(), closeTo(40, 8));
      expect(fgPixel.g.toInt(), closeTo(200, 8));
      expect(fgPixel.b.toInt(), closeTo(120, 8));

      // Alpha 0.5 against white (255, 255, 255) -> ~ (148, 228, 188)
      expect(blendPixel.r.toInt(), closeTo(148, 10));
      expect(blendPixel.g.toInt(), closeTo(228, 10));
      expect(blendPixel.b.toInt(), closeTo(188, 10));

      // Background (mask 0.0) -> white (255, 255, 255)
      expect(bgPixel.r.toInt(), closeTo(255, 5));
      expect(bgPixel.g.toInt(), closeTo(255, 5));
      expect(bgPixel.b.toInt(), closeTo(255, 5));
    },
  );

  test('4-5-6. Replaces background with Red, Blue, and White accurately', () async {
    final inputFile = await _createSolidTestImage(
      dir: tempDir,
      name: 'portrait.jpg',
      width: 260,
      height: 320,
      r: 30,
      g: 30,
      b: 30,
    );

    final service = buildService((w, h) {
      final mask = Float32List(w * h);
      for (var y = 0; y < h; y++) {
        for (var x = 0; x < w; x++) {
          mask[y * w + x] = (x >= 80 && x <= 180 && y >= 80) ? 1.0 : 0.0;
        }
      }
      return SegmentationResult(
        maskWidth: w,
        maskHeight: h,
        confidences: mask,
        sourceWidth: w,
        sourceHeight: h,
      );
    });

    for (final bgOption in BackgroundColorOption.values) {
      final result = await service.processPhoto(
        inputFile: inputFile,
        options: PhotoProcessingOptions(
          backgroundColor: bgOption,
          jpgQuality: 98,
          outputDirectoryPath: tempDir.path,
        ),
      );

      expect(result.backgroundColor, bgOption);
      final decoded = img.decodeJpg(result.bytes)!;
      final corner = decoded.getPixel(10, 10);
      final subject = decoded.getPixel(130, 160);

      // Lossy YCbCr JPEG chroma subsampling can shift saturated red/blue slightly.
      expect(corner.r.toInt(), closeTo(bgOption.r, 12));
      expect(corner.g.toInt(), closeTo(bgOption.g, 12));
      expect(corner.b.toInt(), closeTo(bgOption.b, 12));

      expect(subject.r.toInt(), closeTo(30, 10));
      expect(subject.g.toInt(), closeTo(30, 10));
      expect(subject.b.toInt(), closeTo(30, 10));
    }
  });

  test('7. Resamples mask correctly when mask dimensions differ from input image', () async {
    final inputFile = await _createSolidTestImage(
      dir: tempDir,
      name: 'highres.jpg',
      width: 400,
      height: 300,
      r: 20,
      g: 180,
      b: 60,
    );

    // Mask is 40x30 while input image is 400x300 (10x scale difference).
    final service = buildService((w, h) {
      const mw = 40;
      const mh = 30;
      final mask = Float32List(mw * mh);
      for (var y = 0; y < mh; y++) {
        for (var x = 0; x < mw; x++) {
          mask[y * mw + x] = x < 20 ? 1.0 : 0.0;
        }
      }
      return SegmentationResult(
        maskWidth: mw,
        maskHeight: mh,
        confidences: mask,
        sourceWidth: w,
        sourceHeight: h,
        usedRawSizeMask: true,
      );
    });

    final result = await service.processPhoto(
      inputFile: inputFile,
      options: PhotoProcessingOptions(
        backgroundColor: BackgroundColorOption.blue,
        jpgQuality: 96,
        outputDirectoryPath: tempDir.path,
      ),
    );

    expect(result.width, 400);
    expect(result.height, 300);
    expect(result.maskWidth, 40);
    expect(result.maskHeight, 30);

    final decoded = img.decodeJpg(result.bytes)!;
    final leftFg = decoded.getPixel(50, 150);
    final rightBg = decoded.getPixel(350, 150);

    expect(leftFg.g.toInt(), closeTo(180, 10));
    expect(rightBg.b.toInt(), closeTo(BackgroundColorOption.blue.b, 12));
  });

  test('8. Exports valid JPG file with metadata and preserves aspect ratio', () async {
    final inputFile = await _createSolidTestImage(
      dir: tempDir,
      name: 'aspect_3x4.jpg',
      width: 300,
      height: 400,
      r: 100,
      g: 100,
      b: 100,
      exifOrientation: 6, // 90 deg rotation -> baked upright becomes 400x300
    );

    final service = buildService((w, h) {
      return SegmentationResult(
        maskWidth: w,
        maskHeight: h,
        confidences: Float32List(w * h)..fillRange(0, w * h, 1.0),
        sourceWidth: w,
        sourceHeight: h,
      );
    });

    final result = await service.processPhoto(
      inputFile: inputFile,
      options: PhotoProcessingOptions(
        backgroundColor: BackgroundColorOption.red,
        outputDirectoryPath: tempDir.path,
      ),
    );

    expect(await result.outputFile.exists(), isTrue);
    expect(result.format, 'jpg');
    expect(result.fileSizeBytes, result.bytes.length);
    expect(result.bytes.length, greaterThan(2));
    // JPEG magic bytes FF D8
    expect(result.bytes[0], 0xFF);
    expect(result.bytes[1], 0xD8);
    // EXIF orientation 6 baked 300x400 into 400x300
    expect(result.width, 400);
    expect(result.height, 300);

    final metadata = result.toMetadataMap();
    expect(metadata['format'], 'jpg');
    expect(metadata['mimeType'], 'image/jpeg');
    expect(metadata['backgroundColor'], 'red');
    expect(metadata['backgroundHex'], '#DB1514');
    expect(metadata['width'], 400);
    expect(metadata['height'], 300);
  });

  test('9. Throws PhotoProcessingException when input file does not exist', () async {
    final missingFile = File('${tempDir.path}${Platform.pathSeparator}missing.jpg');
    final service = buildService((w, h) => throw UnimplementedError());

    await expectLater(
      () => service.processPhoto(
        inputFile: missingFile,
        options: const PhotoProcessingOptions(),
      ),
      throwsA(
        isA<PhotoProcessingException>().having(
          (e) => e.code,
          'code',
          PhotoProcessingErrorCode.fileNotFound,
        ),
      ),
    );
  });

  test('10. Throws PhotoProcessingException when input image bytes are corrupt', () async {
    final corruptFile = File('${tempDir.path}${Platform.pathSeparator}corrupt.jpg');
    await corruptFile.writeAsBytes([1, 2, 3, 4, 5, 6, 7, 8], flush: true);

    final service = buildService((w, h) => throw UnimplementedError());

    await expectLater(
      () => service.processPhoto(
        inputFile: corruptFile,
        options: const PhotoProcessingOptions(),
      ),
      throwsA(
        isA<PhotoProcessingException>().having(
          (e) => e.code,
          'code',
          PhotoProcessingErrorCode.corruptImage,
        ),
      ),
    );
  });

  test('Low resolution (<256px) is processed with warning instead of hard rejection', () async {
    final smallFile = await _createSolidTestImage(
      dir: tempDir,
      name: 'small.jpg',
      width: 120,
      height: 160,
      r: 180,
      g: 180,
      b: 180,
    );

    final service = buildService((w, h) {
      return SegmentationResult(
        maskWidth: w,
        maskHeight: h,
        confidences: Float32List(w * h)..fillRange(0, w * h, 1.0),
        sourceWidth: w,
        sourceHeight: h,
      );
    });

    final result = await service.processPhoto(
      inputFile: smallFile,
      options: PhotoProcessingOptions(
        backgroundColor: BackgroundColorOption.blue,
        outputDirectoryPath: tempDir.path,
      ),
    );

    expect(result.width, 120);
    expect(result.height, 160);
    expect(result.warnings, isNotEmpty);
  });
}
