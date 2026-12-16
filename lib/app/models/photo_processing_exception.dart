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

/// Typed exception carrying user-facing message and native diagnostic context.
class PhotoProcessingException implements Exception {
  const PhotoProcessingException({
    required this.code,
    required this.message,
    this.stage,
    this.diagnosticDetails,
    this.cause,
  });

  final PhotoProcessingErrorCode code;
  final String message;
  final String? stage;
  final String? diagnosticDetails;
  final Object? cause;

  @override
  String toString() =>
      'PhotoProcessingException($code${stage != null ? ', stage=$stage' : ''}): $message';
}
