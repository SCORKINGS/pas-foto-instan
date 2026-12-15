enum PhotoProcessingErrorCode {
  fileNotFound,
  emptyFile,
  unsupportedFormat,
  corruptImage,
  invalidDimensions,
  segmentationFailed,
  noSubjectDetected,
  maskMismatch,
  exportFailed,
  unexpected,
}

/// Typed exception with user-facing Indonesian error messages.
class PhotoProcessingException implements Exception {
  const PhotoProcessingException({
    required this.code,
    required this.message,
    this.cause,
  });

  final PhotoProcessingErrorCode code;
  final String message;
  final Object? cause;

  @override
  String toString() => 'PhotoProcessingException($code): $message';
}
