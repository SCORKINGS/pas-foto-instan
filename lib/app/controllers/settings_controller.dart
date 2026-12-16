import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';

import '../core/constants/app_colors.dart';
import '../data/models/passport_photo_model.dart';
import '../data/services/api_sync_service.dart';

/// Manages personal preferences, default pas foto sizes/colors, ML Kit toggles,
/// and persisted REST API BASE_URL.
class SettingsController extends GetxController {
  SettingsController({this._apiSyncService, this._enablePersistence = true});

  final ApiSyncService? _apiSyncService;
  final bool _enablePersistence;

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
  final RxnString lastApiCheckMessage = RxnString();

  final Completer<void> _settingsLoadedCompleter = Completer<void>();

  /// Completes once initial persisted settings (including BASE_URL) finish loading.
  Future<void> get settingsLoaded => _settingsLoadedCompleter.future;

  bool get isEmulatorDefaultUrl => apiBaseUrl.value.contains('10.0.2.2');

  @override
  void onInit() {
    super.onInit();
    if (_enablePersistence) {
      _loadPersistedSettings();
    } else if (!_settingsLoadedCompleter.isCompleted) {
      _settingsLoadedCompleter.complete();
    }
  }

  String get userInitials {
    final parts = userName.value.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'PF';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  Future<File?> _settingsFile() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      return File('${dir.path}${Platform.pathSeparator}pas_foto_settings.json');
    } catch (_) {
      return null;
    }
  }

  Future<void> _loadPersistedSettings() async {
    try {
      final file = await _settingsFile();
      if (file == null || !await file.exists()) return;
      final data =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      final savedUrl = (data['apiBaseUrl'] as String?)?.trim();
      if (savedUrl != null && savedUrl.isNotEmpty) {
        apiBaseUrl.value = savedUrl;
        _apiSyncService?.updateBaseUrl(savedUrl);
      }
      if (data['autoCloudSync'] is bool) {
        autoCloudSync.value = data['autoCloudSync'] as bool;
      }
      if (data['jpgQuality'] is int) {
        jpgQuality.value = (data['jpgQuality'] as int).clamp(70, 100);
      }
      if (data['defaultPhotoSize'] is String) {
        defaultPhotoSize.value = PassportPhotoSize.fromCode(
          data['defaultPhotoSize'] as String,
        );
      }
      if (data['defaultBgColor'] is String) {
        defaultBgColor.value = PhotoBackgroundColor.fromCode(
          data['defaultBgColor'] as String,
        );
      }
      if (data['mlKitAutoSegment'] is bool) {
        mlKitAutoSegment.value = data['mlKitAutoSegment'] as bool;
      }
      if (data['mlKitFaceGuide'] is bool) {
        mlKitFaceGuide.value = data['mlKitFaceGuide'] as bool;
      }
      if (data['userName'] is String &&
          (data['userName'] as String).trim().isNotEmpty) {
        userName.value = (data['userName'] as String).trim();
      }
      if (data['userEmail'] is String &&
          (data['userEmail'] as String).trim().isNotEmpty) {
        userEmail.value = (data['userEmail'] as String).trim();
      }
    } catch (_) {
    } finally {
      if (!_settingsLoadedCompleter.isCompleted) {
        _settingsLoadedCompleter.complete();
      }
    }
  }

  Future<void> _savePersistedSettings() async {
    if (!_enablePersistence) return;
    try {
      final file = await _settingsFile();
      if (file == null) return;
      await file.writeAsString(
        jsonEncode({
          'apiBaseUrl': apiBaseUrl.value,
          'autoCloudSync': autoCloudSync.value,
          'jpgQuality': jpgQuality.value,
          'defaultPhotoSize': defaultPhotoSize.value.code,
          'defaultBgColor': defaultBgColor.value.code,
          'mlKitAutoSegment': mlKitAutoSegment.value,
          'mlKitFaceGuide': mlKitFaceGuide.value,
          'userName': userName.value,
          'userEmail': userEmail.value,
        }),
        flush: true,
      );
    } catch (_) {}
  }

  void setDefaultSize(PassportPhotoSize size) {
    defaultPhotoSize.value = size;
    _savePersistedSettings();
  }

  void setDefaultBackground(PhotoBackgroundColor color) {
    defaultBgColor.value = color;
    _savePersistedSettings();
  }

  void setMlKitAutoSegment(bool value) {
    mlKitAutoSegment.value = value;
    _savePersistedSettings();
  }

  void setMlKitFaceGuide(bool value) {
    mlKitFaceGuide.value = value;
    _savePersistedSettings();
  }

  void setJpgQuality(int quality) {
    jpgQuality.value = quality.clamp(70, 100);
    _savePersistedSettings();
  }

  void setAutoCloudSync(bool value) {
    autoCloudSync.value = value;
    _savePersistedSettings();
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
    lastApiCheckMessage.value = null;
    _savePersistedSettings();
  }

  Future<void> testApiConnection() async {
    final service = _apiSyncService;
    if (service == null) return;
    isCheckingApi.value = true;
    try {
      service.updateBaseUrl(apiBaseUrl.value);
      final ok = await service.checkHealth();
      apiConnected.value = ok;
      lastApiCheckMessage.value = ok
          ? 'Terhubung ke ${service.baseUrl}/api/v1/health'
          : 'Timeout/gagal ke ${service.baseUrl}. Untuk HP fisik gunakan IP LAN laptop.';
      Get.snackbar(
        ok ? 'Server Terhubung' : 'Server Tidak Terjangkau',
        lastApiCheckMessage.value!,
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
    _savePersistedSettings();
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
