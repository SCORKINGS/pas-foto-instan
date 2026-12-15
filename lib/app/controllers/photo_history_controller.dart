import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../core/constants/app_colors.dart';
import '../data/models/passport_photo_model.dart';
import '../data/repositories/mock_data_repository.dart';
import '../data/services/api_sync_service.dart';

/// Filter chips for the personal Photo History gallery.
enum HistoryFilter {
  all(label: 'Semua'),
  solid(label: 'Warna Solid'),
  customImage(label: 'Gambar Latar'),
  size4x6(label: '4x6'),
  size3x4(label: '3x4'),
  size2x3(label: '2x3');

  const HistoryFilter({required this.label});
  final String label;
}

/// Manages the user's personal saved passport photo history.
class PhotoHistoryController extends GetxController {
  PhotoHistoryController({ApiSyncService? apiSyncService})
      : _apiSyncService = apiSyncService ?? MockApiSyncService();

  final ApiSyncService _apiSyncService;

  final RxList<PassportPhotoModel> photos = <PassportPhotoModel>[].obs;
  final Rx<HistoryFilter> activeFilter = HistoryFilter.all.obs;

  @override
  void onInit() {
    super.onInit();
    photos.assignAll(MockDataRepository.initialPhotoHistory());
  }

  List<PassportPhotoModel> get recentPhotos => photos.take(5).toList();

  List<PassportPhotoModel> get filteredPhotos {
    return photos.where((photo) {
      return switch (activeFilter.value) {
        HistoryFilter.all => true,
        HistoryFilter.solid =>
          photo.backgroundMode == PhotoBackgroundMode.solidColor,
        HistoryFilter.customImage =>
          photo.backgroundMode == PhotoBackgroundMode.customImage,
        HistoryFilter.size4x6 => photo.size == PassportPhotoSize.size4x6,
        HistoryFilter.size3x4 => photo.size == PassportPhotoSize.size3x4,
        HistoryFilter.size2x3 => photo.size == PassportPhotoSize.size2x3,
      };
    }).toList();
  }

  void setFilter(HistoryFilter filter) {
    activeFilter.value = filter;
  }

  Future<void> savePhoto(PassportPhotoModel photo) async {
    final uploaded = await _apiSyncService.uploadPassportPhoto(photo);
    final index = photos.indexWhere((item) => item.id == uploaded.id);
    if (index != -1) {
      photos[index] = uploaded;
      photos.refresh();
    } else {
      photos.insert(0, uploaded);
    }
  }

  void deletePhoto(String photoId) {
    photos.removeWhere((item) => item.id == photoId);
    Get.snackbar(
      'Foto Dihapus',
      'Pas foto telah dihapus dari riwayat Anda.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.ink,
      colorText: AppColors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
    );
  }

  void clearAllHistory() {
    photos.clear();
    Get.snackbar(
      'Riwayat Dibersihkan',
      'Semua foto tersimpan di riwayat telah dihapus.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.ink,
      colorText: AppColors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
    );
  }
}
