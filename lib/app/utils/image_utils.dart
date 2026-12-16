import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../models/background_color_option.dart';
import '../models/photo_processing_exception.dart';

class NormalizedImageData {
  const NormalizedImageData({
    required this.width,
    required this.height,
    required this.rgbBytes,
    required this.wasOrientationBaked,
    required this.wasResized,
    this.tempJpegBytes,
    this.warnings = const [],
  });

  final int width;
  final int height;
  final Uint8List rgbBytes;
  final bool wasOrientationBaked;
  final bool wasResized;
  final Uint8List? tempJpegBytes;
  final List<String> warnings;

  bool get needsTempFileForMlKit => wasOrientationBaked || wasResized;
}

class PreparedMlKitInput {
  const PreparedMlKitInput({
    required this.file,
    required this.sourceWidth,
    required this.sourceHeight,
    required this.isTemporaryFile,
  });

  final File file;
  final int sourceWidth;
  final int sourceHeight;
  final bool isTemporaryFile;
}

class CompositedJpgOutput {
  const CompositedJpgOutput({
    required this.jpgBytes,
    required this.width,
    required this.height,
  });

  final Uint8List jpgBytes;
  final int width;
  final int height;
}

/// Pure-Dart image validation, EXIF normalization, mask resampling, and blending.
class ImageUtils {
  ImageUtils._();

  static const Set<String> supportedExtensions = {
    '.jpg',
    '.jpeg',
    '.png',
    '.webp',
    '.bmp',
  };

  /// Validates that [file] exists, is non-empty, and can be read as bytes.
  static Future<Uint8List> readValidatedFileBytes(File file) async {
    if (!await file.exists()) {
      throw const PhotoProcessingException(
        code: PhotoProcessingErrorCode.fileNotFound,
        message:
            'File foto tidak ditemukan. Pilih kembali foto dari perangkat.',
      );
    }

    final length = await file.length();
    if (length == 0) {
      throw const PhotoProcessingException(
        code: PhotoProcessingErrorCode.emptyFile,
        message: 'File foto kosong atau belum tersimpan dengan benar.',
      );
    }

    try {
      return await file.readAsBytes();
    } on FileSystemException catch (e) {
      throw PhotoProcessingException(
        code: PhotoProcessingErrorCode.corruptImage,
        message: 'File foto tidak dapat dibaca.',
        cause: e,
      );
    }
  }

  /// Checks if [filePath] has a supported image extension (if one is present).
  static void validateExtensionIfPresent(String filePath) {
    final lower = filePath.toLowerCase();
    final dotIndex = lower.lastIndexOf('.');
    if (dotIndex == -1) {
      return;
    }
    final ext = lower.substring(dotIndex);
    if (!supportedExtensions.contains(ext)) {
      throw PhotoProcessingException(
        code: PhotoProcessingErrorCode.unsupportedFormat,
        message:
            'Format gambar "$ext" tidak didukung. Gunakan file JPG, PNG, atau WebP.',
      );
    }
  }

  /// Decodes [rawBytes], bakes EXIF orientation if needed, enforces max dimension,
  /// and extracts contiguous RGB bytes ready for isolate compositing.
  static NormalizedImageData decodeAndNormalizeBytes({
    required Uint8List rawBytes,
    required int recommendedMinDimension,
    int? maxProcessingDimension,
  }) {
    final img.Image? decoded;
    try {
      decoded = img.decodeImage(rawBytes);
    } catch (e) {
      throw PhotoProcessingException(
        code: PhotoProcessingErrorCode.corruptImage,
        message: 'File gambar rusak atau gagal didekode.',
        cause: e,
      );
    }

    if (decoded == null) {
      throw const PhotoProcessingException(
        code: PhotoProcessingErrorCode.corruptImage,
        message: 'File bukan gambar yang valid atau datanya rusak.',
      );
    }

    if (decoded.width <= 0 || decoded.height <= 0) {
      throw const PhotoProcessingException(
        code: PhotoProcessingErrorCode.invalidDimensions,
        message: 'Dimensi gambar tidak valid.',
      );
    }

    final hasNonDefaultOrientation =
        decoded.exif.imageIfd.hasOrientation &&
        decoded.exif.imageIfd.orientation != null &&
        decoded.exif.imageIfd.orientation != 1;

    img.Image working = hasNonDefaultOrientation
        ? img.bakeOrientation(decoded)
        : decoded;

    bool wasResized = false;
    if (maxProcessingDimension != null &&
        (working.width > maxProcessingDimension ||
            working.height > maxProcessingDimension)) {
      final scale =
          maxProcessingDimension /
          math.max(working.width, working.height).toDouble();
      final targetWidth = math.max(1, (working.width * scale).round());
      final targetHeight = math.max(1, (working.height * scale).round());
      working = img.copyResize(
        working,
        width: targetWidth,
        height: targetHeight,
        interpolation: img.Interpolation.linear,
      );
      wasResized = true;
    }

    final warnings = <String>[];
    if (working.width < recommendedMinDimension ||
        working.height < recommendedMinDimension) {
      warnings.add(
        'Resolusi foto (${working.width}x${working.height}) lebih kecil dari '
        'rekomendasi minimum ML Kit (${recommendedMinDimension}x$recommendedMinDimension). '
        'Hasil segmentasi mungkin kurang tajam.',
      );
    }

    final rgbImage =
        (working.numChannels == 3 && working.format == img.Format.uint8)
        ? working
        : working.convert(numChannels: 3, format: img.Format.uint8);

    final rgbBytes = rgbImage.getBytes(order: img.ChannelOrder.rgb);

    // Always provide a clean upright baseline JPEG when EXIF rotated or resized,
    // or when source bytes are non-JPEG/unrecognized by native InputImage.
    final isJpegHeader =
        rawBytes.length >= 2 && rawBytes[0] == 0xFF && rawBytes[1] == 0xD8;
    Uint8List? tempJpegBytes;
    if (hasNonDefaultOrientation || wasResized || !isJpegHeader) {
      tempJpegBytes = Uint8List.fromList(img.encodeJpg(rgbImage, quality: 95));
    }

    return NormalizedImageData(
      width: rgbImage.width,
      height: rgbImage.height,
      rgbBytes: rgbBytes,
      wasOrientationBaked: hasNonDefaultOrientation || !isJpegHeader,
      wasResized: wasResized,
      tempJpegBytes: tempJpegBytes,
      warnings: warnings,
    );
  }

  /// Ensures ML Kit receives an upright image file matching decoded coordinates.
  static Future<PreparedMlKitInput> prepareFileForMlKit(
    File inputFile, {
    Directory? tempDirectory,
  }) async {
    validateExtensionIfPresent(inputFile.path);
    final rawBytes = await readValidatedFileBytes(inputFile);
    final normalized = decodeAndNormalizeBytes(
      rawBytes: rawBytes,
      recommendedMinDimension: 256,
      maxProcessingDimension: null,
    );

    if (!normalized.wasOrientationBaked || normalized.tempJpegBytes == null) {
      return PreparedMlKitInput(
        file: inputFile,
        sourceWidth: normalized.width,
        sourceHeight: normalized.height,
        isTemporaryFile: false,
      );
    }

    final targetTempDir = tempDirectory ?? Directory.systemTemp;
    final tempPath =
        '${targetTempDir.path}${Platform.pathSeparator}'
        'mlkit_norm_${DateTime.now().microsecondsSinceEpoch}.jpg';
    final tempFile = await File(tempPath)
        .writeAsBytes(normalized.tempJpegBytes!, flush: true);

    return PreparedMlKitInput(
      file: tempFile,
      sourceWidth: normalized.width,
      sourceHeight: normalized.height,
      isTemporaryFile: true,
    );
  }

  /// Composites [rgbBytes] with [maskConfidences] onto [backgroundColor],
  /// applies optional size crop/resize and brightness, and encodes JPG.
  /// Intended to run inside `Isolate.run`.
  static CompositedJpgOutput compositeAndEncodeJpg({
    required Uint8List rgbBytes,
    required int imageWidth,
    required int imageHeight,
    required Float32List maskConfidences,
    required int maskWidth,
    required int maskHeight,
    required BackgroundColorOption backgroundColor,
    Uint8List? backgroundImageBytes,
    required int jpgQuality,
    required bool applyEdgeSmoothing,
    bool removeBackground = true,
    int? targetWidth,
    int? targetHeight,
    double zoomScale = 1.0,
    double brightness = 0.0,
  }) {
    final expectedRgbLength = imageWidth * imageHeight * 3;
    if (rgbBytes.length != expectedRgbLength) {
      throw const PhotoProcessingException(
        code: PhotoProcessingErrorCode.corruptImage,
        message: 'Buffer piksel gambar tidak sesuai dengan dimensi.',
      );
    }

    final expectedMaskLength = maskWidth * maskHeight;
    if (maskConfidences.length != expectedMaskLength) {
      throw const PhotoProcessingException(
        code: PhotoProcessingErrorCode.maskMismatch,
        message: 'Ukuran confidence mask tidak valid.',
      );
    }

    final brightnessOffset = (brightness.clamp(-0.25, 0.25) * 255).round();
    final pixelCount = imageWidth * imageHeight;
    final outBytes = Uint8List(expectedRgbLength);

    if (!removeBackground) {
      for (var i = 0; i < expectedRgbLength; i++) {
        outBytes[i] = brightnessOffset == 0
            ? rgbBytes[i]
            : (rgbBytes[i] + brightnessOffset).clamp(0, 255);
      }
    } else {
      Float32List alignedAlpha =
          (maskWidth == imageWidth && maskHeight == imageHeight)
          ? maskConfidences
          : resampleMaskBilinear(
              mask: maskConfidences,
              maskWidth: maskWidth,
              maskHeight: maskHeight,
              targetWidth: imageWidth,
              targetHeight: imageHeight,
            );

      if (applyEdgeSmoothing) {
        alignedAlpha = smoothTransitionAlpha(
          alpha: alignedAlpha,
          width: imageWidth,
          height: imageHeight,
        );
      }

      final Uint8List? bgImageRgbBytes = _prepareBackgroundRgbBytes(
        backgroundImageBytes: backgroundImageBytes,
        targetWidth: imageWidth,
        targetHeight: imageHeight,
      );
      final bgR = backgroundColor.r.toDouble();
      final bgG = backgroundColor.g.toDouble();
      final bgB = backgroundColor.b.toDouble();

      for (var i = 0; i < pixelCount; i++) {
        final rawAlpha = alignedAlpha[i];
        final double alpha;
        if (rawAlpha <= 0.015) {
          alpha = 0.0;
        } else if (rawAlpha >= 0.985) {
          alpha = 1.0;
        } else {
          alpha = rawAlpha;
        }

        final offset = i * 3;
        final fgR = brightnessOffset == 0
            ? rgbBytes[offset]
            : (rgbBytes[offset] + brightnessOffset).clamp(0, 255);
        final fgG = brightnessOffset == 0
            ? rgbBytes[offset + 1]
            : (rgbBytes[offset + 1] + brightnessOffset).clamp(0, 255);
        final fgB = brightnessOffset == 0
            ? rgbBytes[offset + 2]
            : (rgbBytes[offset + 2] + brightnessOffset).clamp(0, 255);

        final int targetBgR = bgImageRgbBytes != null
            ? bgImageRgbBytes[offset]
            : backgroundColor.r;
        final int targetBgG = bgImageRgbBytes != null
            ? bgImageRgbBytes[offset + 1]
            : backgroundColor.g;
        final int targetBgB = bgImageRgbBytes != null
            ? bgImageRgbBytes[offset + 2]
            : backgroundColor.b;

        if (alpha == 1.0) {
          outBytes[offset] = fgR;
          outBytes[offset + 1] = fgG;
          outBytes[offset + 2] = fgB;
        } else if (alpha == 0.0) {
          outBytes[offset] = targetBgR;
          outBytes[offset + 1] = targetBgG;
          outBytes[offset + 2] = targetBgB;
        } else {
          final invAlpha = 1.0 - alpha;
          final effectiveBgR = bgImageRgbBytes != null
              ? targetBgR.toDouble()
              : bgR;
          final effectiveBgG = bgImageRgbBytes != null
              ? targetBgG.toDouble()
              : bgG;
          final effectiveBgB = bgImageRgbBytes != null
              ? targetBgB.toDouble()
              : bgB;
          outBytes[offset] = (alpha * fgR + invAlpha * effectiveBgR)
              .round()
              .clamp(0, 255);
          outBytes[offset + 1] = (alpha * fgG + invAlpha * effectiveBgG)
              .round()
              .clamp(0, 255);
          outBytes[offset + 2] = (alpha * fgB + invAlpha * effectiveBgB)
              .round()
              .clamp(0, 255);
        }
      }
    }

    img.Image outputImage = img.Image.fromBytes(
      width: imageWidth,
      height: imageHeight,
      bytes: outBytes.buffer,
      numChannels: 3,
      order: img.ChannelOrder.rgb,
    );

    if (targetWidth != null &&
        targetHeight != null &&
        targetWidth > 0 &&
        targetHeight > 0) {
      outputImage = _cropAndResizeToPasFoto(
        source: outputImage,
        targetWidth: targetWidth,
        targetHeight: targetHeight,
        zoomScale: zoomScale,
      );
    }

    final encoded = img.encodeJpg(outputImage, quality: jpgQuality);
    return CompositedJpgOutput(
      jpgBytes: Uint8List.fromList(encoded),
      width: outputImage.width,
      height: outputImage.height,
    );
  }

  static Uint8List? _prepareBackgroundRgbBytes({
    required Uint8List? backgroundImageBytes,
    required int targetWidth,
    required int targetHeight,
  }) {
    if (backgroundImageBytes == null || backgroundImageBytes.isEmpty) {
      return null;
    }
    final decoded = img.decodeImage(backgroundImageBytes);
    if (decoded == null) {
      throw const PhotoProcessingException(
        code: PhotoProcessingErrorCode.corruptImage,
        message: 'Gambar latar belakang tidak dapat dibaca.',
      );
    }
    final oriented = img.bakeOrientation(decoded);
    final fitted = _cropAndResizeToPasFoto(
      source: oriented,
      targetWidth: targetWidth,
      targetHeight: targetHeight,
      zoomScale: 1.0,
    );
    final rgbBg = (fitted.numChannels == 3 && fitted.format == img.Format.uint8)
        ? fitted
        : fitted.convert(numChannels: 3, format: img.Format.uint8);
    return rgbBg.getBytes(order: img.ChannelOrder.rgb);
  }

  static img.Image _cropAndResizeToPasFoto({
    required img.Image source,
    required int targetWidth,
    required int targetHeight,
    required double zoomScale,
  }) {
    final srcW = source.width;
    final srcH = source.height;
    final targetRatio = targetWidth / targetHeight;
    final srcRatio = srcW / srcH;

    int baseCropW;
    int baseCropH;
    if (srcRatio > targetRatio) {
      baseCropH = srcH;
      baseCropW = math.max(1, (srcH * targetRatio).round());
    } else {
      baseCropW = srcW;
      baseCropH = math.max(1, (srcW / targetRatio).round());
    }

    // Clamp zoom >= 1.0 so pas foto framing never pads artificial borders.
    final effectiveZoom = zoomScale.clamp(1.0, 1.35);
    final cropW = math.max(1, (baseCropW / effectiveZoom).round());
    final cropH = math.max(1, (baseCropH / effectiveZoom).round());
    final cropX = ((srcW - cropW) / 2).round().clamp(0, srcW - cropW);
    final cropY = ((srcH - cropH) * 0.35).round().clamp(0, srcH - cropH);

    final cropped = (cropW == srcW && cropH == srcH)
        ? source
        : img.copyCrop(source, x: cropX, y: cropY, width: cropW, height: cropH);

    if (cropped.width == targetWidth && cropped.height == targetHeight) {
      return cropped;
    }

    return img.copyResize(
      cropped,
      width: targetWidth,
      height: targetHeight,
      interpolation: img.Interpolation.linear,
    );
  }

  /// Bilinearly resamples [mask] when its dimensions differ from target image size.
  static Float32List resampleMaskBilinear({
    required Float32List mask,
    required int maskWidth,
    required int maskHeight,
    required int targetWidth,
    required int targetHeight,
  }) {
    if (maskWidth == targetWidth && maskHeight == targetHeight) {
      return mask;
    }

    final result = Float32List(targetWidth * targetHeight);
    final scaleX = maskWidth / targetWidth;
    final scaleY = maskHeight / targetHeight;

    for (var y = 0; y < targetHeight; y++) {
      final sy = ((y + 0.5) * scaleY - 0.5).clamp(0.0, maskHeight - 1.0);
      final y0 = sy.floor();
      final y1 = math.min(y0 + 1, maskHeight - 1);
      final fy = sy - y0;
      final row0 = y0 * maskWidth;
      final row1 = y1 * maskWidth;
      final targetRow = y * targetWidth;

      for (var x = 0; x < targetWidth; x++) {
        final sx = ((x + 0.5) * scaleX - 0.5).clamp(0.0, maskWidth - 1.0);
        final x0 = sx.floor();
        final x1 = math.min(x0 + 1, maskWidth - 1);
        final fx = sx - x0;

        final c00 = mask[row0 + x0];
        final c10 = mask[row0 + x1];
        final c01 = mask[row1 + x0];
        final c11 = mask[row1 + x1];

        final top = c00 + (c10 - c00) * fx;
        final bottom = c01 + (c11 - c01) * fx;
        result[targetRow + x] = (top + (bottom - top) * fy).clamp(0.0, 1.0);
      }
    }

    return result;
  }

  /// Applies a 3x3 weighted filter only on boundary pixels to soften jagged edges
  /// while keeping uniform foreground (1.0), background (0.0), or midtones intact.
  static Float32List smoothTransitionAlpha({
    required Float32List alpha,
    required int width,
    required int height,
  }) {
    if (width < 3 || height < 3) {
      return alpha;
    }

    final smoothed = Float32List.fromList(alpha);
    for (var y = 1; y < height - 1; y++) {
      final row = y * width;
      final prevRow = (y - 1) * width;
      final nextRow = (y + 1) * width;

      for (var x = 1; x < width - 1; x++) {
        final idx = row + x;
        final center = alpha[idx];
        final hasMixedNeighbor =
            (alpha[idx - 1] - center).abs() > 0.05 ||
            (alpha[idx + 1] - center).abs() > 0.05 ||
            (alpha[prevRow + x] - center).abs() > 0.05 ||
            (alpha[nextRow + x] - center).abs() > 0.05;
        if (!hasMixedNeighbor) {
          continue;
        }

        final weighted =
            (alpha[prevRow + x - 1] +
                alpha[prevRow + x] * 2.0 +
                alpha[prevRow + x + 1] +
                alpha[row + x - 1] * 2.0 +
                center * 4.0 +
                alpha[row + x + 1] * 2.0 +
                alpha[nextRow + x - 1] +
                alpha[nextRow + x] * 2.0 +
                alpha[nextRow + x + 1]) /
            16.0;
        smoothed[idx] = weighted.clamp(0.0, 1.0);
      }
    }

    return smoothed;
  }
}
