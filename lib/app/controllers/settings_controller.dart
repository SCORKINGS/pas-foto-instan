import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/constants/app_colors.dart';
import '../data/models/passport_photo_model.dart';
import '../data/services/api_sync_service.dart';

/// Manages personal preferences, default pas foto sizes/colors, ML Kit toggles,
/// and configurable REST API BASE_URL.
class SettingsController extends GetxController {
  SettingsController({this._apiSyncService});

  final ApiSyncService? _apiSyncService;

  final RxString userName = 'Pengguna Pas Foto'.obs;
  final RxString userEmail = 'studio@pasfoto.local'.obs;

  final Rx<PassportPhotoSize> defaultPhotoSize = PassportPhotoSize.size3x4.obs;
  final Rx<PhotoBackgroundColor> defaultBgColor = PhotoBackgroundColor.red.obs;
  final RxInt jpgQuality = 92.obs;

  final RxBool mlKitAutoSegment = true.obs;
  final RxBool mlKitFaceGuide = true.obs;
  final RxBool autoCloudSync = true.obs;

  final RxString apiBaseUrl = HttpApiSyncService.defaultEmulatorBaseUrl.obs;
  final RxBool isCheckingApi = false.obs;
  final RxnBool apiConnected = RxnBool();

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
  }

  void setJpgQuality(int quality) {
    jpgQuality.value = quality.clamp(70, 100);
  }

  void updateApiBaseUrl(String newUrl) {
    final normalized = newUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (normalized.isEmpty) return;
    final withScheme =
        normalized.startsWith('http://') || normalized.startsWith('https://')
        ? normalized
        : 'http://$normalized';
    apiBaseUrl.value = withScheme;
    _apiSyncService?.updateBaseUrl(withScheme);
    apiConnected.value = null;
  }

  Future<void> testApiConnection() async {
    final service = _apiSyncService;
    if (service == null) return;
    isCheckingApi.value = true;
    try {
      service.updateBaseUrl(apiBaseUrl.value);
      final ok = await service.checkHealth();
      apiConnected.value = ok;
      Get.snackbar(
        ok ? 'Server Terhubung' : 'Server Tidak Terjangkau',
        ok
            ? 'Backend REST API aktif di ${service.baseUrl}'
            : 'Gagal menghubungi ${service.baseUrl}. Periksa server & jaringan.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: ok ? AppColors.ink : AppColors.danger,
        colorText: AppColors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 14,
      );
    } finally {
      isCheckingApi.value = false;
    }
  }

  void updateUserProfile({required String newName, required String newEmail}) {
    if (newName.trim().isNotEmpty) {
      userName.value = newName.trim();
    }
    if (newEmail.trim().isNotEmpty) {
      userEmail.value = newEmail.trim();
    }
    Get.snackbar(
      'Profil Diperbarui',
      'Informasi profil lokal berhasil disimpan.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.ink,
      colorText: AppColors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
    );
  }

  void resetDefaults() {
    defaultPhotoSize.value = PassportPhotoSize.size3x4;
    defaultBgColor.value = PhotoBackgroundColor.red;
    jpgQuality.value = 92;
    mlKitAutoSegment.value = true;
    mlKitFaceGuide.value = true;
    autoCloudSync.value = true;
    updateApiBaseUrl(HttpApiSyncService.defaultEmulatorBaseUrl);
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
