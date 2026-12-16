import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/navigation_controller.dart';
import '../../controllers/photo_workflow_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../data/models/passport_photo_model.dart';
import '../../widgets/app_card.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/photo_spec_badge.dart';
import '../../widgets/real_photo_preview.dart';
import '../../widgets/secondary_button.dart';

/// Screen 5: Result & Save screen rendering the real segmented JPG output.
class PhotoResultView extends StatefulWidget {
  const PhotoResultView({super.key});

  @override
  State<PhotoResultView> createState() => _PhotoResultViewState();
}

class _PhotoResultViewState extends State<PhotoResultView> {
  final _photoController = Get.find<PhotoWorkflowController>();
  final _navController = Get.find<NavigationController>();

  bool _showPrintSheet = false;
  bool _hasSaved = false;
  bool _savedToGallery = false;
  String? _galleryPath;
  bool _syncedToServer = false;

  Future<void> _handleSave() async {
    final outcome = await _photoController.saveResultToHistory();
    if (mounted && outcome.savedLocally) {
      setState(() {
        _hasSaved = true;
        _savedToGallery = outcome.savedToGallery;
        _galleryPath = outcome.galleryPath;
        _syncedToServer = outcome.syncedToServer;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softBackground,
      appBar: AppBar(
        title: const Text('Hasil & Simpan'),
        actions: [
          TextButton(
            onPressed: () {
              _navController.openHome();
              Get.offAllNamed(AppRoutes.mainShell);
            },
            child: const Text('Beranda'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Obx(() {
        final photo = _photoController.generatedResult.value;
        final processed = _photoController.processedResult.value;

        if (photo == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.image_not_supported_outlined,
                    size: 48,
                    color: AppColors.slate,
                  ),
                  const SizedBox(height: 12),
                  const Text('Belum ada foto hasil editan.'),
                  const SizedBox(height: 16),
                  GradientButton(
                    label: 'Kembali ke Editor',
                    expand: false,
                    onPressed: Get.back,
                  ),
                ],
              ),
            ),
          );
        }

        final localFile = photo.imagePath != null
            ? File(photo.imagePath!)
            : processed?.outputFile;
        final sizeKb =
            ((photo.fileSizeBytes ?? processed?.fileSizeBytes ?? 0) / 1024)
                .toStringAsFixed(1);

        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  children: [
                    if (_hasSaved)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: _syncedToServer
                                ? AppColors.softSuccess
                                : AppColors.softWarning,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color:
                                  (_syncedToServer
                                          ? AppColors.success
                                          : AppColors.warning)
                                      .withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _syncedToServer
                                    ? Icons.cloud_done_rounded
                                    : Icons.save_rounded,
                                color: _syncedToServer
                                    ? AppColors.success
                                    : AppColors.warning,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _syncedToServer
                                      ? (_savedToGallery
                                            ? 'JPG masuk Galeri (${_galleryPath ?? 'Pictures/Pas Foto'}) dan terunggah ke server REST API.'
                                            : 'JPG tersimpan di perangkat dan berhasil diunggah ke server REST API.')
                                      : (_savedToGallery
                                            ? 'JPG masuk Galeri (${_galleryPath ?? 'Pictures/Pas Foto'}). Server API offline / belum terhubung.'
                                            : 'JPG tersimpan lokal di perangkat. Sinkronisasi server tidak aktif atau offline.'),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    AppCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppColors.softBackground,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                _PreviewModeTab(
                                  label: 'Foto Tunggal',
                                  selected: !_showPrintSheet,
                                  onTap: () =>
                                      setState(() => _showPrintSheet = false),
                                ),
                                _PreviewModeTab(
                                  label: 'Lembar Cetak 4R',
                                  selected: _showPrintSheet,
                                  onTap: () =>
                                      setState(() => _showPrintSheet = true),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: AppColors.softBackground,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Center(
                              child: _showPrintSheet
                                  ? _PrintSheetPreview(
                                      photo: photo,
                                      localFile: localFile,
                                    )
                                  : SizedBox(
                                      height: 250,
                                      child: RealPhotoPreview(
                                        size: photo.size,
                                        localFile: localFile,
                                        imageBytes: processed?.bytes,
                                        isLightBackground:
                                            photo.backgroundColor ==
                                            PhotoBackgroundColor.white,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: [
                              PhotoSpecBadge(
                                label:
                                    '${photo.size.label} (${photo.size.dimensionCm})',
                              ),
                              PhotoSpecBadge(
                                label: photo.backgroundDisplayLabel,
                                backgroundColor: AppColors.softBlue,
                                textColor: AppColors.blue,
                                dotColor: photo.backgroundRemoved
                                    ? photo.backgroundColor.color
                                    : null,
                              ),
                              PhotoSpecBadge(
                                label: '${photo.dimensionLabel} • $sizeKb KB',
                                backgroundColor: AppColors.softBackground,
                                textColor: AppColors.slate,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    AppCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: AppColors.softPurple,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.high_quality_outlined,
                              color: AppColors.purple,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Output JPG ${photo.dimensionLabel}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.ink,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Format JPG • Sumber ${photo.sourceType.label}',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.slate,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_hasSaved) ...[
                      const SizedBox(height: 14),
                      SecondaryButton(
                        label: 'Lihat Semua di Riwayat Foto',
                        icon: Icons.photo_library_outlined,
                        onPressed: () {
                          _navController.openHistory();
                          Get.offAllNamed(AppRoutes.mainShell);
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: const BoxDecoration(
                color: AppColors.white,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: SecondaryButton(
                        label: 'Edit',
                        icon: Icons.tune_rounded,
                        onPressed: Get.back,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: GradientButton(
                        label: _hasSaved
                            ? 'Simpan & Upload Ulang'
                            : 'Simpan Foto',
                        icon: Icons.download_rounded,
                        isLoading: _photoController.isSaving.value,
                        onPressed: _handleSave,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _PreviewModeTab extends StatelessWidget {
  const _PreviewModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            gradient: selected ? AppColors.buttonGradient : null,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.white : AppColors.slate,
            ),
          ),
        ),
      ),
    );
  }
}

class _PrintSheetPreview extends StatelessWidget {
  const _PrintSheetPreview({required this.photo, required this.localFile});

  final PassportPhotoModel photo;
  final File? localFile;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 4,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 0.72,
            ),
            itemBuilder: (_, _) => Center(
              child: RealPhotoPreview(
                size: photo.size,
                localFile: localFile,
                borderRadius: 6,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Lembar Cetak 4R • 4x ${photo.size.label}',
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.slate,
            ),
          ),
        ],
      ),
    );
  }
}
