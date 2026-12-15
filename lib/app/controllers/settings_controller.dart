import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../core/constants/app_colors.dart';
import '../data/models/passport_photo_model.dart';

/// Manages personal profile details, default photo export preferences,
/// and ML Kit / cloud sync switches.
class SettingsController extends GetxController {
  final RxString userName = 'Alya Putri'.obs;
  final RxString userEmail = 'alya.putri@email.id'.obs;
  final RxString planLabel = 'Personal Studio'.obs;

  final Rx<PassportPhotoSize> defaultPhotoSize = PassportPhotoSize.size3x4.obs;
  final Rx<PhotoBackgroundColor> defaultBgColor =
      PhotoBackgroundColor.white.obs;
  final Rx<PhotoBackgroundMode> defaultBgMode =
      PhotoBackgroundMode.solidColor.obs;
  final Rx<CustomBackgroundImage> defaultCustomImage =
      CustomBackgroundImage.studioLight.obs;

  final RxString exportQuality = '300 DPI Ultra (Cetak)'.obs;
  final RxString outputFormat = 'JPEG Kualitas Tinggi'.obs;

  // Preserved integration toggles (ML Kit & REST API)
  final RxBool mlKitAutoSegment = true.obs;
  final RxBool mlKitFaceGuide = true.obs;
  final RxBool autoCloudSync = false.obs;

  final List<String> qualityOptions = const [
    '300 DPI Ultra (Cetak)',
    'HD Digital (150 DPI)',
    'Ringkas (Upload Web)',
  ];

  final List<String> formatOptions = const [
    'JPEG Kualitas Tinggi',
    'PNG Lossless',
  ];

  String get userInitials {
    final parts = userName.value.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'PF';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  void setDefaultSize(PassportPhotoSize size) {
    defaultPhotoSize.value = size;
  }

  void setDefaultBackground(PhotoBackgroundColor color) {
    defaultBgColor.value = color;
    defaultBgMode.value = PhotoBackgroundMode.solidColor;
  }

  void setExportQuality(String quality) {
    exportQuality.value = quality;
  }

  void setOutputFormat(String format) {
    outputFormat.value = format;
  }

  void updateUserProfile({
    required String newName,
    required String newEmail,
  }) {
    if (newName.trim().isNotEmpty) {
      userName.value = newName.trim();
    }
    if (newEmail.trim().isNotEmpty) {
      userEmail.value = newEmail.trim();
    }
    Get.snackbar(
      'Profil Diperbarui',
      'Informasi akun berhasil disimpan.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.ink,
      colorText: AppColors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
    );
  }

  void resetDefaults() {
    defaultPhotoSize.value = PassportPhotoSize.size3x4;
    defaultBgColor.value = PhotoBackgroundColor.white;
    defaultBgMode.value = PhotoBackgroundMode.solidColor;
    defaultCustomImage.value = CustomBackgroundImage.studioLight;
    exportQuality.value = '300 DPI Ultra (Cetak)';
    outputFormat.value = 'JPEG Kualitas Tinggi';
    mlKitAutoSegment.value = true;
    mlKitFaceGuide.value = true;
    autoCloudSync.value = false;
    Get.snackbar(
      'Setelan Direset',
      'Preferensi editor dikembalikan ke pengaturan awal.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.ink,
      colorText: AppColors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
    );
  }
}
