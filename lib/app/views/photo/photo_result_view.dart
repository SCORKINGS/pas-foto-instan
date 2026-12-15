import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/navigation_controller.dart';
import '../../controllers/photo_workflow_controller.dart';
import '../../controllers/settings_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../data/models/passport_photo_model.dart';
import '../../widgets/app_card.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/photo_spec_badge.dart';
import '../../widgets/portrait_vector_preview.dart';
import '../../widgets/secondary_button.dart';

/// Screen 5: Result & Save screen with single-photo / 4R print sheet toggle.
class PhotoResultView extends StatefulWidget {
  const PhotoResultView({super.key});

  @override
  State<PhotoResultView> createState() => _PhotoResultViewState();
}

class _PhotoResultViewState extends State<PhotoResultView> {
  final _photoController = Get.find<PhotoWorkflowController>();
  final _settingsController = Get.find<SettingsController>();
  final _navController = Get.find<NavigationController>();

  bool _showPrintSheet = false;
  bool _hasSaved = false;

  Future<void> _handleSave() async {
    await _photoController.saveResultToHistory();
    if (mounted) {
      setState(() => _hasSaved = true);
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
                            color: AppColors.softSuccess,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.success.withValues(alpha: 0.25),
                            ),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.success,
                                size: 20,
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Pas foto berhasil disimpan ke perangkat dan Riwayat Foto Anda.',
                                  style: TextStyle(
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

                    // Main Result Showcase Card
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
                                  ? _PrintSheetPreview(photo: photo)
                                  : SizedBox(
                                      height: 250,
                                      child: PortraitVectorPreview(
                                        backgroundColor: photo.backgroundColor,
                                        size: photo.size,
                                        backgroundMode: photo.backgroundMode,
                                        customSolidColor:
                                            photo.customColorHex != null
                                                ? Color(photo.customColorHex!)
                                                : null,
                                        customBackgroundImage:
                                            photo.customBackgroundImage,
                                        portraitPresetIndex:
                                            photo.portraitPresetIndex,
                                        zoomScale: photo.zoomScale,
                                        brightness: photo.brightness,
                                        backgroundRemoved:
                                            photo.backgroundRemoved,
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
                                dotColor: photo.backgroundMode ==
                                            PhotoBackgroundMode.solidColor &&
                                        photo.backgroundRemoved
                                    ? photo.effectiveSolidColor
                                    : null,
                              ),
                              PhotoSpecBadge(
                                label: _settingsController.exportQuality.value,
                                backgroundColor: AppColors.softBackground,
                                textColor: AppColors.slate,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Minimal Export Info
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
                                  'Siap Cetak ${photo.size.pixelResolution}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.ink,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${_settingsController.outputFormat.value} • ${photo.sourceType.label}',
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

            // Bottom Save & Edit Dock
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
                        label: _hasSaved ? 'Simpan Ulang' : 'Simpan Foto',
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
  const _PrintSheetPreview({required this.photo});

  final PassportPhotoModel photo;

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
              child: PortraitVectorPreview(
                backgroundColor: photo.backgroundColor,
                size: photo.size,
                backgroundMode: photo.backgroundMode,
                customSolidColor: photo.customColorHex != null
                    ? Color(photo.customColorHex!)
                    : null,
                customBackgroundImage: photo.customBackgroundImage,
                portraitPresetIndex: photo.portraitPresetIndex,
                zoomScale: photo.zoomScale,
                brightness: photo.brightness,
                backgroundRemoved: photo.backgroundRemoved,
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
