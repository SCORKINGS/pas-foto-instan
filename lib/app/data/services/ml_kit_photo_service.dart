import '../models/passport_photo_model.dart';

/// Result returned by ML Kit face detection & selfie segmentation pipeline.
class MlKitPhotoAnalysisResult {
  const MlKitPhotoAnalysisResult({
    required this.faceDetected,
    required this.isCentered,
    required this.isLightingAdequate,
    required this.backgroundSegmented,
    required this.confidenceScore,
    this.summaryMessage = '',
  });

  final bool faceDetected;
  final bool isCentered;
  final bool isLightingAdequate;
  final bool backgroundSegmented;
  final double confidenceScore;
  final String summaryMessage;
}

/// Abstract service contract separating UI/Controllers from Google ML Kit.
/// Replace [MockMlKitPhotoService] with actual ML Kit Face Detection &
/// Selfie Segmentation implementation during native integration.
abstract class MlKitPhotoService {
  Future<MlKitPhotoAnalysisResult> analyzeAndSegment({
    required PhotoSourceType sourceType,
    required int portraitPresetIndex,
    String? localImagePath,
  });
}

/// Mock implementation for UI development and prototyping.
class MockMlKitPhotoService implements MlKitPhotoService {
  @override
  Future<MlKitPhotoAnalysisResult> analyzeAndSegment({
    required PhotoSourceType sourceType,
    required int portraitPresetIndex,
    String? localImagePath,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    return const MlKitPhotoAnalysisResult(
      faceDetected: true,
      isCentered: true,
      isLightingAdequate: true,
      backgroundSegmented: true,
      confidenceScore: 0.96,
      summaryMessage: 'Wajah terdeteksi simetris & latar belakang siap diganti.',
    );
  }
}
