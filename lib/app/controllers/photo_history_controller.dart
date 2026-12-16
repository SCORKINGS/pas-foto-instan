import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';

import '../core/constants/app_colors.dart';
import '../data/models/passport_photo_model.dart';
import '../data/services/api_sync_service.dart';

/// Filter chips for the personal Photo History gallery.
enum HistoryFilter {
  all(label: 'Semua'),
  red(label: 'Merah'),
  blue(label: 'Biru'),
  white(label: 'Putih'),
  otherColors(label: 'Warna Lain'),
  scenic(label: 'Liburan'),
  size4x6(label: '4x6'),
  size3x4(label: '3x4'),
  size2x3(label: '2x3');

  const HistoryFilter({required this.label});
  final String label;
}

/// Manages real saved (local-persisted) and REST API synced passport photos.
class PhotoHistoryController extends GetxController {
  PhotoHistoryController({
    required this._apiSyncService,
    this._autoLoadOnInit = true,
    this._waitForSettingsReady,
  });

  final ApiSyncService _apiSyncService;
  final bool _autoLoadOnInit;
  final Future<void> Function()? _waitForSettingsReady;

  final RxList<PassportPhotoModel> photos = <PassportPhotoModel>[].obs;
  final Rx<HistoryFilter> activeFilter = HistoryFilter.all.obs;
  final RxBool isLoading = false.obs;
  final RxnString syncErrorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    if (_autoLoadOnInit) {
      _initHistory();
    }
  }

  Future<void> _initHistory() async {
    await _loadLocalHistory();
    await _waitForSettingsReady?.call();
    await refreshFromServer(silent: true);
  }

  List<PassportPhotoModel> get recentPhotos => photos.take(5).toList();

  List<PassportPhotoModel> get filteredPhotos {
    return photos.where((photo) {
      return switch (activeFilter.value) {
        HistoryFilter.all => true,
        HistoryFilter.red => photo.backgroundColor == PhotoBackgroundColor.red,
        HistoryFilter.blue =>
          photo.backgroundColor == PhotoBackgroundColor.blue,
        HistoryFilter.white =>
          photo.backgroundColor == PhotoBackgroundColor.white,
        HistoryFilter.otherColors =>
          !photo.backgroundColor.isScenic &&
              photo.backgroundColor != PhotoBackgroundColor.red &&
              photo.backgroundColor != PhotoBackgroundColor.blue &&
              photo.backgroundColor != PhotoBackgroundColor.white,
        HistoryFilter.scenic => photo.backgroundColor.isScenic,
        HistoryFilter.size4x6 => photo.size == PassportPhotoSize.size4x6,
        HistoryFilter.size3x4 => photo.size == PassportPhotoSize.size3x4,
        HistoryFilter.size2x3 => photo.size == PassportPhotoSize.size2x3,
      };
    }).toList();
  }

  void setFilter(HistoryFilter filter) {
    activeFilter.value = filter;
  }

  Future<File?> _historyFile() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      return File('${dir.path}${Platform.pathSeparator}pas_foto_history.json');
    } catch (_) {
      return null;
    }
  }

  Future<void> _loadLocalHistory() async {
    try {
      final file = await _historyFile();
      if (file == null || !await file.exists()) return;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! List) return;
      final loaded = decoded
          .whereType<Map<String, dynamic>>()
          .map(PassportPhotoModel.fromLocalJson)
          .where(
            (p) =>
                (p.imagePath != null && File(p.imagePath!).existsSync()) ||
                p.serverId != null,
          )
          .toList();
      if (loaded.isNotEmpty) {
        photos.assignAll(loaded);
      }
    } catch (_) {}
  }

  Future<void> _persistLocalHistory() async {
    try {
      final file = await _historyFile();
      if (file == null) return;
      await file.writeAsString(
        jsonEncode(photos.map((p) => p.toLocalJson()).toList()),
        flush: true,
      );
    } catch (_) {}
  }

  Future<void> refreshFromServer({bool silent = false}) async {
    isLoading.value = true;
    syncErrorMessage.value = null;

    try {
      final serverPhotos = await _apiSyncService.fetchPhotos();
      final localOnly = photos.where((p) => p.serverId == null).toList();
      final localPathsByServerId = <int, String>{
        for (final p in photos)
          if (p.serverId != null && p.imagePath != null)
            p.serverId!: p.imagePath!,
      };

      final mergedServer = serverPhotos
          .map(
            (s) =>
                s.serverId != null &&
                    localPathsByServerId.containsKey(s.serverId)
                ? s.copyWith(imagePath: localPathsByServerId[s.serverId])
                : s,
          )
          .toList();

      photos.assignAll([...localOnly, ...mergedServer]);
      await _persistLocalHistory();
    } on ApiException catch (e) {
      // Preserve existing local/cached history when backend is unreachable.
      syncErrorMessage.value = e.message;
      if (!silent) {
        Get.snackbar(
          'Riwayat Offline',
          e.message,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.ink,
          colorText: AppColors.white,
          margin: const EdgeInsets.all(16),
          borderRadius: 14,
        );
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<PassportPhotoModel?> fetchDetail(PassportPhotoModel photo) async {
    if (photo.serverId == null) return photo;
    try {
      final detail = await _apiSyncService.getPhotoDetail(photo.serverId!);
      final merged = detail.copyWith(imagePath: photo.imagePath);
      final idx = photos.indexWhere((p) => p.serverId == photo.serverId);
      if (idx != -1) {
        photos[idx] = merged;
        photos.refresh();
        await _persistLocalHistory();
      }
      return merged;
    } on ApiException catch (e) {
      syncErrorMessage.value = e.message;
      return photo;
    }
  }

  /// Saves locally and uploads or updates via REST API when [uploadToServer] is true.
  Future<({PassportPhotoModel saved, bool syncedToServer, String? syncWarning})>
  savePhoto(
    PassportPhotoModel photo, {
    File? jpgFile,
    bool uploadToServer = true,
  }) async {
    PassportPhotoModel effectivePhoto = photo;
    bool synced = false;
    String? warning;

    if (uploadToServer && jpgFile != null) {
      try {
        if (photo.serverId != null) {
          effectivePhoto = await _apiSyncService.updatePassportPhoto(
            id: photo.serverId!,
            photo: photo,
            jpgFile: jpgFile,
          );
        } else {
          effectivePhoto = await _apiSyncService.uploadPassportPhoto(
            photo: photo,
            jpgFile: jpgFile,
          );
        }
        synced = true;
        syncErrorMessage.value = null;
      } on ApiException catch (e) {
        warning = e.message;
        syncErrorMessage.value = e.message;
      }
    }

    final index = photos.indexWhere(
      (item) =>
          item.id == effectivePhoto.id ||
          (effectivePhoto.serverId != null &&
              item.serverId == effectivePhoto.serverId),
    );
    if (index != -1) {
      photos[index] = effectivePhoto;
      photos.refresh();
    } else {
      photos.insert(0, effectivePhoto);
    }

    await _persistLocalHistory();

    return (
      saved: effectivePhoto,
      syncedToServer: synced,
      syncWarning: warning,
    );
  }

  Future<void> deletePhoto(PassportPhotoModel photo) async {
    String? serverError;
    if (photo.serverId != null) {
      try {
        await _apiSyncService.deletePhoto(photo.serverId!);
      } on ApiException catch (e) {
        serverError = e.message;
      }
    }

    if (serverError != null) {
      Get.snackbar(
        'Gagal Menghapus dari Server',
        serverError,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.danger,
        colorText: AppColors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 14,
      );
      return;
    }

    photos.removeWhere((item) => item.id == photo.id);
    await _persistLocalHistory();

    if (photo.imagePath != null) {
      try {
        final localFile = File(photo.imagePath!);
        if (await localFile.exists()) {
          await localFile.delete();
        }
      } catch (_) {}
    }

    Get.snackbar(
      'Foto Dihapus',
      photo.isSynced
          ? 'Pas foto dihapus dari perangkat dan server.'
          : 'Pas foto dihapus dari riwayat lokal.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.ink,
      colorText: AppColors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
    );
  }
}
