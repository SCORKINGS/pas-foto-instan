import 'background_color_option.dart';

/// Configuration options for photo segmentation and background replacement.
class PhotoProcessingOptions {
  const PhotoProcessingOptions({
    this.backgroundColor = BackgroundColorOption.red,
    this.jpgQuality = 92,
    this.recommendedMinDimension = 256,
    this.maxProcessingDimension = 2048,
    this.applyEdgeSmoothing = true,
    this.outputDirectoryPath,
    this.outputFileNamePrefix = 'pas_foto',
  })  : assert(jpgQuality >= 1 && jpgQuality <= 100),
        assert(recommendedMinDimension >= 1);

  final BackgroundColorOption backgroundColor;
  final int jpgQuality;

  /// ML Kit recommended minimum width/height; smaller images trigger a warning
  /// instead of hard rejection unless dimensions are invalid (<= 0).
  final int recommendedMinDimension;

  /// Caps the longest edge during pixel processing while preserving aspect ratio.
  final int? maxProcessingDimension;

  /// Enables light 3x3 alpha smoothing on transition edges to reduce aliasing.
  final bool applyEdgeSmoothing;

  /// Optional custom output folder; defaults to app documents directory.
  final String? outputDirectoryPath;

  final String outputFileNamePrefix;

  PhotoProcessingOptions copyWith({
    BackgroundColorOption? backgroundColor,
    int? jpgQuality,
    int? recommendedMinDimension,
    int? maxProcessingDimension,
    bool? applyEdgeSmoothing,
    String? outputDirectoryPath,
    String? outputFileNamePrefix,
  }) {
    return PhotoProcessingOptions(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      jpgQuality: jpgQuality ?? this.jpgQuality,
      recommendedMinDimension:
          recommendedMinDimension ?? this.recommendedMinDimension,
      maxProcessingDimension:
          maxProcessingDimension ?? this.maxProcessingDimension,
      applyEdgeSmoothing: applyEdgeSmoothing ?? this.applyEdgeSmoothing,
      outputDirectoryPath: outputDirectoryPath ?? this.outputDirectoryPath,
      outputFileNamePrefix: outputFileNamePrefix ?? this.outputFileNamePrefix,
    );
  }
}
