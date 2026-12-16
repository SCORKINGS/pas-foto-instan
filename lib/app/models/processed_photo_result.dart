import 'dart:io';
import 'dart:typed_data';

import 'background_color_option.dart';

/// Final processed photo output and metadata prepared for UI preview and API upload.
class ProcessedPhotoResult {
  const ProcessedPhotoResult({
    required this.outputFile,
    required this.bytes,
    required this.width,
    required this.height,
    required this.format,
    required this.fileSizeBytes,
    required this.backgroundColor,
    required this.maskWidth,
    required this.maskHeight,
    required this.processingDurationMs,
    this.warnings = const [],
  });

  final File outputFile;
  final Uint8List bytes;
  final int width;
  final int height;
  final String format;
  final int fileSizeBytes;
  final BackgroundColorOption backgroundColor;
  final int maskWidth;
  final int maskHeight;
  final int processingDurationMs;
  final List<String> warnings;

  String get fileName => outputFile.uri.pathSegments.isNotEmpty
      ? outputFile.uri.pathSegments.last
      : 'pas_foto.jpg';

  /// Metadata payload ready to attach alongside multipart image upload.
  Map<String, dynamic> toMetadataMap() {
    return <String, dynamic>{
      'filePath': outputFile.path,
      'fileName': fileName,
      'mimeType': 'image/jpeg',
      'format': format,
      'width': width,
      'height': height,
      'fileSizeBytes': fileSizeBytes,
      'backgroundColor': backgroundColor.code,
      'backgroundHex': backgroundColor.hex,
      'maskWidth': maskWidth,
      'maskHeight': maskHeight,
      'processingDurationMs': processingDurationMs,
      'warnings': warnings,
    };
  }
}
