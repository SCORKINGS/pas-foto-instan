import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_selfie_segmentation/google_mlkit_selfie_segmentation.dart';
import 'package:path_provider/path_provider.dart';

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
    : _segmenter =
          segmenter ??
          SelfieSegmenter(mode: SegmenterMode.single, enableRawSizeMask: false);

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
        stage: 'init_segmenter',
        message:
            'Layanan segmentasi sudah ditutup dan tidak dapat digunakan lagi.',
      );
    }

    var stage = 'prepare_input';
    PreparedMlKitInput? prepared;
    var inputInfo = 'path=${imageFile.path}';

    try {
      if (skipOrientationNormalization &&
          sourceWidth != null &&
          sourceHeight != null) {
        if (!await imageFile.exists()) {
          throw PhotoProcessingException(
            code: PhotoProcessingErrorCode.fileNotFound,
            stage: stage,
            message: 'File input ML Kit tidak ditemukan: ${imageFile.path}',
          );
        }
        final fileLen = await imageFile.length();
        if (fileLen == 0) {
          throw PhotoProcessingException(
            code: PhotoProcessingErrorCode.emptyFile,
            stage: stage,
            message: 'File input ML Kit kosong (0 byte): ${imageFile.path}',
          );
        }
        prepared = PreparedMlKitInput(
          file: imageFile,
          sourceWidth: sourceWidth,
          sourceHeight: sourceHeight,
          isTemporaryFile: false,
        );
      } else {
        Directory tempDir;
        try {
          tempDir = await getTemporaryDirectory();
        } catch (_) {
          tempDir = Directory.systemTemp;
        }
        prepared = await ImageUtils.prepareFileForMlKit(
          imageFile,
          tempDirectory: tempDir,
        );
      }

      final preparedLen = await prepared.file.length();
      inputInfo =
          'path=${prepared.file.path}, size=${preparedLen}B, '
          'dim=${prepared.sourceWidth}x${prepared.sourceHeight}';
      debugPrint('[MLKit][$stage] $inputInfo');

      stage = 'create_input_image';
      final inputImage = InputImage.fromFilePath(prepared.file.path);

      stage = 'mlkit_process_image';
      final stopwatch = Stopwatch()..start();
      final SegmentationMask? mask = await _segmenter.processImage(inputImage);
      stopwatch.stop();

      stage = 'validate_mask';
      if (mask == null || mask.width <= 0 || mask.height <= 0) {
        debugPrint('[MLKit][$stage] mask null/invalid for $inputInfo');
        throw PhotoProcessingException(
          code: PhotoProcessingErrorCode.segmentationFailed,
          stage: stage,
          message:
              'ML Kit mengembalikan mask kosong atau berdimensi tidak valid.',
          diagnosticDetails: 'stage=$stage | $inputInfo | mask=$mask',
        );
      }

      final expectedLength = mask.width * mask.height;
      if (mask.confidences.length != expectedLength) {
        throw PhotoProcessingException(
          code: PhotoProcessingErrorCode.maskMismatch,
          stage: stage,
          message:
              'Panjang confidence mask (${mask.confidences.length}) tidak sesuai (${mask.width}x${mask.height}).',
          diagnosticDetails: 'stage=$stage | $inputInfo',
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

      debugPrint(
        '[MLKit][$stage] mask=${mask.width}x${mask.height}, '
        'fgPixels=$foregroundPixels/$expectedLength, '
        'duration=${stopwatch.elapsedMilliseconds}ms',
      );

      if (foregroundPixels == 0) {
        throw PhotoProcessingException(
          code: PhotoProcessingErrorCode.noSubjectDetected,
          stage: stage,
          message: 'Subjek manusia tidak terdeteksi pada foto. Gunakan foto wajah atau setengah badan yang jelas.',
          diagnosticDetails:
              'stage=$stage | $inputInfo | mask=${mask.width}x${mask.height}, fgPixels=0',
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
    } on PlatformException catch (e, st) {
      final details =
          'stage=$stage | $inputInfo | type=PlatformException | '
          'code=${e.code} | msg=${e.message} | details=${e.details}\n$st';
      debugPrint('[MLKit][ERROR] $details');
      final nativeReason = (e.message != null && e.message!.trim().isNotEmpty)
          ? e.message!.trim()
          : (e.details?.toString() ?? e.code);
      throw PhotoProcessingException(
        code: PhotoProcessingErrorCode.segmentationFailed,
        stage: stage,
        message:
            'Gagal menjalankan ML Kit Selfie Segmentation [$stage] (${e.code}): $nativeReason',
        diagnosticDetails: details,
        cause: e,
      );
    } catch (e, st) {
      final details =
          'stage=$stage | $inputInfo | type=${e.runtimeType} | error=$e\n$st';
      debugPrint('[MLKit][ERROR] $details');
      throw PhotoProcessingException(
        code: PhotoProcessingErrorCode.unexpected,
        stage: stage,
        message: 'Terjadi kesalahan saat segmentasi [$stage]: $e',
        diagnosticDetails: details,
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
