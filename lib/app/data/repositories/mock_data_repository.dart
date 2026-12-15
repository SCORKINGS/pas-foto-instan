import '../models/applicant_model.dart';
import '../models/passport_photo_model.dart';

/// Mock repository providing initial sample passport photo creations.
/// Kept separate from ML Kit & REST API services.
class MockDataRepository {
  MockDataRepository._();

  /// Initial self-service photo history for the personal user gallery.
  static List<PassportPhotoModel> initialPhotoHistory() {
    final now = DateTime.now();

    return [
      PassportPhotoModel(
        id: 'pho-101',
        applicantId: 'self-user',
        backgroundColor: PhotoBackgroundColor.white,
        size: PassportPhotoSize.size4x6,
        sourceType: PhotoSourceType.camera,
        portraitPresetIndex: 0,
        createdAt: now.subtract(const Duration(hours: 2)),
        backgroundMode: PhotoBackgroundMode.solidColor,
        notes: 'Paspor Elektronik • Latar Putih',
      ),
      PassportPhotoModel(
        id: 'pho-102',
        applicantId: 'self-user',
        backgroundColor: PhotoBackgroundColor.blue,
        size: PassportPhotoSize.size3x4,
        sourceType: PhotoSourceType.gallery,
        portraitPresetIndex: 1,
        createdAt: now.subtract(const Duration(days: 1)),
        backgroundMode: PhotoBackgroundMode.solidColor,
        notes: 'Lamaran Kerja • Latar Biru',
      ),
      PassportPhotoModel(
        id: 'pho-103',
        applicantId: 'self-user',
        backgroundColor: PhotoBackgroundColor.blue,
        size: PassportPhotoSize.size4x6,
        sourceType: PhotoSourceType.camera,
        portraitPresetIndex: 2,
        createdAt: now.subtract(const Duration(days: 2, hours: 4)),
        backgroundMode: PhotoBackgroundMode.customImage,
        customBackgroundImage: CustomBackgroundImage.purpleAurora,
        notes: 'Profil Profesional • Aurora Ungu',
      ),
      PassportPhotoModel(
        id: 'pho-104',
        applicantId: 'self-user',
        backgroundColor: PhotoBackgroundColor.red,
        size: PassportPhotoSize.size3x4,
        sourceType: PhotoSourceType.gallery,
        portraitPresetIndex: 3,
        createdAt: now.subtract(const Duration(days: 4)),
        backgroundMode: PhotoBackgroundMode.solidColor,
        notes: 'Ijazah & CPNS • Latar Merah',
      ),
      PassportPhotoModel(
        id: 'pho-105',
        applicantId: 'self-user',
        backgroundColor: PhotoBackgroundColor.white,
        size: PassportPhotoSize.size2x3,
        sourceType: PhotoSourceType.camera,
        portraitPresetIndex: 0,
        createdAt: now.subtract(const Duration(days: 6)),
        backgroundMode: PhotoBackgroundMode.customImage,
        customBackgroundImage: CustomBackgroundImage.studioLight,
        notes: 'Kartu Identitas • Studio Terang',
      ),
    ];
  }

  /// Preserved sample data for compatibility with existing team/backend models.
  static List<ApplicantModel> initialApplicants() {
    return const [];
  }
}
