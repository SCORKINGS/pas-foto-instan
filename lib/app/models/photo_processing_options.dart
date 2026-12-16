import 'dart:typed_data';

import 'background_color_option.dart';

/// Configuration options for photo segmentation, sizing, and background replacement.
class PhotoProcessingOptions {
  const PhotoProcessingOptions({
    this.backgroundColor = BackgroundColorOption.red,
    this.backgroundImageBytes,
    this.jpgQuality = 92,
    this.recommendedMinDimension = 256,
    this.maxProcessingDimension = 1280,
    this.applyEdgeSmoothing = true,
    this.removeBackground = true,
    this.targetWidth,
    this.targetHeight,
    this.zoomScale = 1.0,
    this.brightness = 0.0,
    this.outputDirectoryPath,
    this.outputFileNamePrefix = 'pas_foto',
  }) : assert(jpgQuality >= 1 && jpgQuality <= 100),
       assert(recommendedMinDimension >= 1);

  final BackgroundColorOption backgroundColor;
  final Uint8List? backgroundImageBytes;
  final int jpgQuality;

  /// ML Kit recommended minimum width/height; smaller images trigger a warning
  /// instead of hard rejection unless dimensions are invalid (<= 0).
  final int recommendedMinDimension;

  /// Caps the longest edge during pixel processing while preserving aspect ratio.
  final int? maxProcessingDimension;

  /// Enables light 3x3 alpha smoothing on transition edges to reduce aliasing.
  final bool applyEdgeSmoothing;

  /// Whether to replace the background using the ML Kit mask.
  final bool removeBackground;

  /// Optional exact output pixel width (used for 2x3, 3x4, 4x6 pas foto export).
  final int? targetWidth;

  /// Optional exact output pixel height (used for 2x3, 3x4, 4x6 pas foto export).
  final int? targetHeight;

  /// Crop zoom factor applied around upper-center portrait area (>= 1.0 zooms in).
  final double zoomScale;

  /// Foreground brightness offset in [-0.25, 0.25].
  final double brightness;

  /// Optional custom output folder; defaults to app documents directory.
  final String? outputDirectoryPath;

  final String outputFileNamePrefix;

  PhotoProcessingOptions copyWith({
    BackgroundColorOption? backgroundColor,
    Uint8List? backgroundImageBytes,
    int? jpgQuality,
    int? recommendedMinDimension,
    int? maxProcessingDimension,
    bool? applyEdgeSmoothing,
    bool? removeBackground,
    int? targetWidth,
    int? targetHeight,
    double? zoomScale,
    double? brightness,
    String? outputDirectoryPath,
    String? outputFileNamePrefix,
  }) {
    return PhotoProcessingOptions(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      backgroundImageBytes: backgroundImageBytes ?? this.backgroundImageBytes,
      jpgQuality: jpgQuality ?? this.jpgQuality,
      recommendedMinDimension:
          recommendedMinDimension ?? this.recommendedMinDimension,
      maxProcessingDimension:
          maxProcessingDimension ?? this.maxProcessingDimension,
      applyEdgeSmoothing: applyEdgeSmoothing ?? this.applyEdgeSmoothing,
      removeBackground: removeBackground ?? this.removeBackground,
      targetWidth: targetWidth ?? this.targetWidth,
      targetHeight: targetHeight ?? this.targetHeight,
      zoomScale: zoomScale ?? this.zoomScale,
      brightness: brightness ?? this.brightness,
      outputDirectoryPath: outputDirectoryPath ?? this.outputDirectoryPath,
      outputFileNamePrefix: outputFileNamePrefix ?? this.outputFileNamePrefix,
    );
  }
}
