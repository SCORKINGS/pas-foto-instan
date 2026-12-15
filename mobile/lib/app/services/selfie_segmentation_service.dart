import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:google_mlkit_selfie_segmentation/google_mlkit_selfie_segmentation.dart';

import '../models/photo_processing_exception.dart';
import '../models/segmentation_result.dart';
import '../utils/image_utils.dart';

/// Contract for extracting a foreground human segmentation mask from a photo file.
abstract class SelfieSegmentationService {
  Future<SegmentationResult> segmentImageFile(
    File imageFile, {
    int? sourceWidth,
    int? sourceHeight,
    bool skipOrientationNormalization = false,
  });

  Future<void> close();
}

/// Google ML Kit implementation configured in SINGLE_IMAGE_MODE for static photos.
class MlKitSelfieSegmentationService implements SelfieSegmentationService {
  MlKitSelfieSegmentationService({SelfieSegmenter? segmenter})
      : _segmenter = segmenter ??
            SelfieSegmenter(
              mode: SegmenterMode.single,
              enableRawSizeMask: false,
            );

  final SelfieSegmenter _segmenter;
  bool _isClosed = false;

  @override
  Future<SegmentationResult> segmentImageFile(
    File imageFile, {
    int? sourceWidth,
    int? sourceHeight,
    bool skipOrientationNormalization = false,
  }) async {
    if (_isClosed) {
      throw const PhotoProcessingException(
        code: PhotoProcessingErrorCode.segmentationFailed,
        message: 'Layanan segmentasi sudah ditutup dan tidak dapat digunakan lagi.',
      );
    }

    PreparedMlKitInput? prepared;
    try {
      if (skipOrientationNormalization &&
          sourceWidth != null &&
          sourceHeight != null) {
        prepared = PreparedMlKitInput(
          file: imageFile,
          sourceWidth: sourceWidth,
          sourceHeight: sourceHeight,
          isTemporaryFile: false,
        );
      } else {
        prepared = await ImageUtils.prepareFileForMlKit(imageFile);
      }

      final stopwatch = Stopwatch()..start();
      final inputImage = InputImage.fromFilePath(prepared.file.path);
      final SegmentationMask? mask = await _segmenter.processImage(inputImage);
      stopwatch.stop();

      if (mask == null || mask.width <= 0 || mask.height <= 0) {
        throw const PhotoProcessingException(
          code: PhotoProcessingErrorCode.segmentationFailed,
          message: 'ML Kit gagal menghasilkan mask segmentasi untuk foto ini.',
        );
      }

      final expectedLength = mask.width * mask.height;
      if (mask.confidences.length != expectedLength) {
        throw const PhotoProcessingException(
          code: PhotoProcessingErrorCode.maskMismatch,
          message: 'Data confidence mask dari ML Kit tidak lengkap.',
        );
      }

      final normalizedConfidences = Float32List(expectedLength);
      var foregroundPixels = 0;
      for (var i = 0; i < expectedLength; i++) {
        final value = mask.confidences[i].clamp(0.0, 1.0);
        normalizedConfidences[i] = value;
        if (value >= 0.25) {
          foregroundPixels++;
        }
      }

      if (foregroundPixels == 0) {
        throw const PhotoProcessingException(
          code: PhotoProcessingErrorCode.noSubjectDetected,
          message:
              'Subjek manusia tidak terdeteksi pada foto. Gunakan foto wajah/setengah badan yang jelas.',
        );
      }

      return SegmentationResult(
        maskWidth: mask.width,
        maskHeight: mask.height,
        confidences: normalizedConfidences,
        sourceWidth: prepared.sourceWidth,
        sourceHeight: prepared.sourceHeight,
        inferenceDurationMs: stopwatch.elapsedMilliseconds,
        usedRawSizeMask: _segmenter.enableRawSizeMask,
      );
    } on PhotoProcessingException {
      rethrow;
    } on PlatformException catch (e) {
      throw PhotoProcessingException(
        code: PhotoProcessingErrorCode.segmentationFailed,
        message: 'Gagal menjalankan ML Kit Selfie Segmentation di perangkat.',
        cause: e,
      );
    } catch (e) {
      throw PhotoProcessingException(
        code: PhotoProcessingErrorCode.unexpected,
        message: 'Terjadi kesalahan saat memproses segmentasi foto.',
        cause: e,
      );
    } finally {
      if (prepared != null && prepared.isTemporaryFile) {
        try {
          if (await prepared.file.exists()) {
            await prepared.file.delete();
          }
        } catch (_) {}
      }
    }
  }

  @override
  Future<void> close() async {
    if (_isClosed) {
      return;
    }
    _isClosed = true;
    await _segmenter.close();
  }
}
