import 'dart:typed_data';

/// Structured output returned by [SelfieSegmentationService].
class SegmentationResult {
  SegmentationResult({
    required this.maskWidth,
    required this.maskHeight,
    required List<double> confidences,
    required this.sourceWidth,
    required this.sourceHeight,
    this.inferenceDurationMs = 0,
    this.usedRawSizeMask = false,
  })  : assert(maskWidth > 0 && maskHeight > 0),
        assert(sourceWidth > 0 && sourceHeight > 0),
        assert(
          confidences.length == maskWidth * maskHeight,
          'confidences length (${confidences.length}) must equal maskWidth * maskHeight (${maskWidth * maskHeight})',
        ),
        confidences = confidences is Float32List
            ? confidences
            : Float32List.fromList(confidences);

  final int maskWidth;
  final int maskHeight;

  /// Foreground probability per pixel in row-major order, clamped in [0.0, 1.0].
  final Float32List confidences;

  final int sourceWidth;
  final int sourceHeight;
  final int inferenceDurationMs;
  final bool usedRawSizeMask;

  bool get matchesSourceDimensions =>
      maskWidth == sourceWidth && maskHeight == sourceHeight;

  double confidenceAt(int x, int y) {
    final cx = x.clamp(0, maskWidth - 1);
    final cy = y.clamp(0, maskHeight - 1);
    return confidences[cy * maskWidth + cx];
  }
}
