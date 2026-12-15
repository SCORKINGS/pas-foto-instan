import '../models/applicant_model.dart';
import '../models/passport_photo_model.dart';

/// Abstract service contract separating UI/Controllers from REST API calls.
/// Implement this with Dio/http client when connecting to the backend server.
abstract class ApiSyncService {
  Future<List<ApplicantModel>> fetchApplicants();
  Future<ApplicantModel> upsertApplicant(ApplicantModel applicant);
  Future<void> deleteApplicant(String applicantId);
  Future<PassportPhotoModel> uploadPassportPhoto(PassportPhotoModel photo);
}

/// Mock REST API service used for standalone UI verification.
class MockApiSyncService implements ApiSyncService {
  MockApiSyncService({this.baseUrl = 'https://api.pasfotoinstan.local/v1'});

  String baseUrl;

  @override
  Future<List<ApplicantModel>> fetchApplicants() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return const [];
  }

  @override
  Future<ApplicantModel> upsertApplicant(ApplicantModel applicant) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return applicant;
  }

  @override
  Future<void> deleteApplicant(String applicantId) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }

  @override
  Future<PassportPhotoModel> uploadPassportPhoto(
    PassportPhotoModel photo,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return photo;
  }
}
