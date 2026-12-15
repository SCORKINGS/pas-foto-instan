import 'passport_photo_model.dart';

/// Purpose category for passport photo generation.
enum ApplicantPurpose {
  paspor(label: 'Paspor & Imigrasi'),
  cpns(label: 'CPNS / ASN'),
  akademik(label: 'Ijazah & Akademik'),
  lamaran(label: 'Lamaran Kerja'),
  administrasi(label: 'KTP / SKCK / KUA');

  const ApplicantPurpose({required this.label});
  final String label;
}

/// Model representing an applicant who needs passport photos.
class ApplicantModel {
  const ApplicantModel({
    required this.id,
    required this.fullName,
    required this.nik,
    required this.phone,
    required this.email,
    required this.purpose,
    required this.gender,
    required this.createdAt,
    this.notes = '',
    this.photos = const [],
  });

  final String id;
  final String fullName;
  final String nik;
  final String phone;
  final String email;
  final ApplicantPurpose purpose;
  final String gender;
  final DateTime createdAt;
  final String notes;
  final List<PassportPhotoModel> photos;

  int get photoCount => photos.length;

  PassportPhotoModel? get latestPhoto => photos.isNotEmpty ? photos.first : null;

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'PF';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  ApplicantModel copyWith({
    String? id,
    String? fullName,
    String? nik,
    String? phone,
    String? email,
    ApplicantPurpose? purpose,
    String? gender,
    DateTime? createdAt,
    String? notes,
    List<PassportPhotoModel>? photos,
  }) {
    return ApplicantModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      nik: nik ?? this.nik,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      purpose: purpose ?? this.purpose,
      gender: gender ?? this.gender,
      createdAt: createdAt ?? this.createdAt,
      notes: notes ?? this.notes,
      photos: photos ?? this.photos,
    );
  }
}
