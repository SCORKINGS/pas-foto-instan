import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../models/photo_processing_exception.dart';
import '../models/photo_processing_options.dart';
import '../models/processed_photo_result.dart';
import '../models/segmentation_result.dart';
import '../utils/image_utils.dart';
import 'selfie_segmentation_service.dart';

typedef OutputDirectoryResolver = Future<Directory> Function();

/// Combined output carrying the segmentation mask for instant background switches.
class PhotoProcessingBundle {
  const PhotoProcessingBundle({
    required this.result,
    required this.segmentation,
  });

  final ProcessedPhotoResult result;
  final SegmentationResult segmentation;
}

/// Reusable engine for human segmentation, background replacement, and JPG export.
abstract class PhotoProcessingService {
  Future<ProcessedPhotoResult> processPhoto({
    required File inputFile,
    required PhotoProcessingOptions options,
  });

  Future<PhotoProcessingBundle> processPhotoWithMask({
    required File inputFile,
    required PhotoProcessingOptions options,
  });

  Future<ProcessedPhotoResult> reprocessWithMask({
    required File inputFile,
    required SegmentationResult segmentation,
    required PhotoProcessingOptions options,
  });

  Future<File> exportJpg({
    required ProcessedPhotoResult result,
    String? customDirectoryPath,
  });

  Future<void> dispose();
}

class DefaultPhotoProcessingService implements PhotoProcessingService {
  DefaultPhotoProcessingService({
    required this._segmentationService,
    OutputDirectoryResolver? outputDirectoryResolver,
    OutputDirectoryResolver? tempDirectoryResolver,
  }) : _outputDirectoryResolver =
           outputDirectoryResolver ?? _defaultOutputDirectory,
       _tempDirectoryResolver = tempDirectoryResolver ?? _defaultTempDirectory;

  final SelfieSegmentationService _segmentationService;
  final OutputDirectoryResolver _outputDirectoryResolver;
  final OutputDirectoryResolver _tempDirectoryResolver;

  static Future<Directory> _defaultTempDirectory() async {
    try {
      return await getTemporaryDirectory();
    } catch (_) {
      return Directory.systemTemp;
    }
  }

  static Future<Directory> _defaultOutputDirectory() async {
    final appDocDir = await getApplicationDocumentsDirectory();
    final targetDir = Directory(
      '${appDocDir.path}${Platform.pathSeparator}pas_foto_instan',
    );
    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }
    return targetDir;
  }

  @override
  Future<ProcessedPhotoResult> processPhoto({
    required File inputFile,
    required PhotoProcessingOptions options,
  }) async {
    final bundle = await processPhotoWithMask(
      inputFile: inputFile,
      options: options,
    );
    return bundle.result;
  }

  @override
  Future<PhotoProcessingBundle> processPhotoWithMask({
    required File inputFile,
    required PhotoProcessingOptions options,
  }) async {
    final totalWatch = Stopwatch()..start();
    final normalized = await _loadAndNormalize(inputFile, options);

    File? tempMlKitFile;
    try {
      final File fileForMlKit;
      if (normalized.needsTempFileForMlKit &&
          normalized.tempJpegBytes != null) {
        final tempDir = await _tempDirectoryResolver();
        final tempPath =
            '${tempDir.path}${Platform.pathSeparator}'
            'mlkit_input_${DateTime.now().microsecondsSinceEpoch}.jpg';
        tempMlKitFile = await File(tempPath)
            .writeAsBytes(normalized.tempJpegBytes!, flush: true);
        fileForMlKit = tempMlKitFile;
        debugPrint(
          '[PhotoProcessing] Normalized temp JPG for ML Kit: '
          '$tempPath (${normalized.width}x${normalized.height})',
        );
      } else {
        fileForMlKit = inputFile;
        debugPrint(
          '[PhotoProcessing] Direct input for ML Kit: '
          '${inputFile.path} (${normalized.width}x${normalized.height})',
        );
      }

      final segmentation = await _segmentationService.segmentImageFile(
        fileForMlKit,
        sourceWidth: normalized.width,
        sourceHeight: normalized.height,
        skipOrientationNormalization: true,
      );

      final result = await _compositeAndWriteJpg(
        normalized: normalized,
        segmentation: segmentation,
        options: options,
        elapsedWatch: totalWatch,
      );

      return PhotoProcessingBundle(result: result, segmentation: segmentation);
    } finally {
      if (tempMlKitFile != null) {
        try {
          if (await tempMlKitFile.exists()) {
            await tempMlKitFile.delete();
          }
        } catch (_) {}
      }
    }
  }

  @override
  Future<ProcessedPhotoResult> reprocessWithMask({
    required File inputFile,
    required SegmentationResult segmentation,
    required PhotoProcessingOptions options,
  }) async {
    final totalWatch = Stopwatch()..start();
    final normalized = await _loadAndNormalize(inputFile, options);

    return _compositeAndWriteJpg(
      normalized: normalized,
      segmentation: segmentation,
      options: options,
      elapsedWatch: totalWatch,
    );
  }

  @override
  Future<File> exportJpg({
    required ProcessedPhotoResult result,
    String? customDirectoryPath,
  }) async {
    try {
      final Directory dir;
      if (customDirectoryPath != null && customDirectoryPath.isNotEmpty) {
        dir = Directory(customDirectoryPath);
        if (!await dir.exists()) {
          await dir.create(recursive: true);
        }
      } else {
        dir = await _outputDirectoryResolver();
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'pas_foto_${result.backgroundColor.code}_$timestamp.jpg';
      final file = File('${dir.path}${Platform.pathSeparator}$fileName');
      return await file.writeAsBytes(result.bytes, flush: true);
    } on FileSystemException catch (e) {
      throw PhotoProcessingException(
        code: PhotoProcessingErrorCode.exportFailed,
        message: 'Gagal menyimpan file JPG hasil pas foto.',
        cause: e,
      );
    }
  }

  final Map<String, Uint8List> _assetBackgroundCache = <String, Uint8List>{};

  Future<Uint8List?> _resolveBackgroundImageBytes(
    PhotoProcessingOptions options,
  ) async {
    if (!options.removeBackground) return null;
    if (options.backgroundImageBytes != null &&
        options.backgroundImageBytes!.isNotEmpty) {
      return options.backgroundImageBytes;
    }
    final assetPath = options.backgroundColor.assetPath;
    if (assetPath == null || assetPath.isEmpty) {
      return null;
    }
    final cached = _assetBackgroundCache[assetPath];
    if (cached != null) return cached;

    try {
      final data = await rootBundle.load(assetPath);
      final bytes = data.buffer.asUint8List();
      _assetBackgroundCache[assetPath] = bytes;
      return bytes;
    } catch (e) {
      final diskAsset = File(assetPath);
      if (await diskAsset.exists()) {
        final bytes = await diskAsset.readAsBytes();
        _assetBackgroundCache[assetPath] = bytes;
        return bytes;
      }
      throw PhotoProcessingException(
        code: PhotoProcessingErrorCode.exportFailed,
        message:
            'Gagal memuat gambar latar belakang (${options.backgroundColor.label}).',
        cause: e,
      );
    }
  }

  @override
  Future<void> dispose() => _segmentationService.close();

  Future<NormalizedImageData> _loadAndNormalize(
    File inputFile,
    PhotoProcessingOptions options,
  ) async {
    ImageUtils.validateExtensionIfPresent(inputFile.path);
    final rawBytes = await ImageUtils.readValidatedFileBytes(inputFile);
    final recommendedMin = options.recommendedMinDimension;
    final maxDim = options.maxProcessingDimension;

    return Isolate.run(
      () => ImageUtils.decodeAndNormalizeBytes(
        rawBytes: rawBytes,
        recommendedMinDimension: recommendedMin,
        maxProcessingDimension: maxDim,
      ),
    );
  }

  Future<ProcessedPhotoResult> _compositeAndWriteJpg({
    required NormalizedImageData normalized,
    required SegmentationResult segmentation,
    required PhotoProcessingOptions options,
    required Stopwatch elapsedWatch,
  }) async {
    final rgbBytes = normalized.rgbBytes;
    final imageWidth = normalized.width;
    final imageHeight = normalized.height;
    final maskConfidences = segmentation.confidences;
    final maskWidth = segmentation.maskWidth;
    final maskHeight = segmentation.maskHeight;
    final backgroundColor = options.backgroundColor;
    final backgroundImageBytes = await _resolveBackgroundImageBytes(options);
    final jpgQuality = options.jpgQuality;
    final applyEdgeSmoothing = options.applyEdgeSmoothing;
    final removeBackground = options.removeBackground;
    final targetWidth = options.targetWidth;
    final targetHeight = options.targetHeight;
    final zoomScale = options.zoomScale;
    final brightness = options.brightness;

    final composited = await Isolate.run(
      () => ImageUtils.compositeAndEncodeJpg(
        rgbBytes: rgbBytes,
        imageWidth: imageWidth,
        imageHeight: imageHeight,
        maskConfidences: maskConfidences,
        maskWidth: maskWidth,
        maskHeight: maskHeight,
        backgroundColor: backgroundColor,
        backgroundImageBytes: backgroundImageBytes,
        jpgQuality: jpgQuality,
        applyEdgeSmoothing: applyEdgeSmoothing,
        removeBackground: removeBackground,
        targetWidth: targetWidth,
        targetHeight: targetHeight,
        zoomScale: zoomScale,
        brightness: brightness,
      ),
    );

    final outputFile = await _writeOutputFile(
      bytes: composited.jpgBytes,
      options: options,
    );

    elapsedWatch.stop();

    return ProcessedPhotoResult(
      outputFile: outputFile,
      bytes: composited.jpgBytes,
      width: composited.width,
      height: composited.height,
      format: 'jpg',
      fileSizeBytes: composited.jpgBytes.lengthInBytes,
      backgroundColor: options.backgroundColor,
      maskWidth: segmentation.maskWidth,
      maskHeight: segmentation.maskHeight,
      processingDurationMs: elapsedWatch.elapsedMilliseconds,
      warnings: normalized.warnings,
    );
  }

  Future<File> _writeOutputFile({
    required Uint8List bytes,
    required PhotoProcessingOptions options,
  }) async {
    try {
      final Directory dir;
      if (options.outputDirectoryPath != null &&
          options.outputDirectoryPath!.isNotEmpty) {
        dir = Directory(options.outputDirectoryPath!);
        if (!await dir.exists()) {
          await dir.create(recursive: true);
        }
      } else {
        dir = await _outputDirectoryResolver();
      }

      final fileName =
          '${options.outputFileNamePrefix}_${options.backgroundColor.code}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final file = File('${dir.path}${Platform.pathSeparator}$fileName');
      return await file.writeAsBytes(bytes, flush: true);
    } on FileSystemException catch (e) {
      throw PhotoProcessingException(
        code: PhotoProcessingErrorCode.exportFailed,
        message: 'Gagal menulis hasil pas foto ke penyimpanan.',
        cause: e,
      );
    }
  }
}
