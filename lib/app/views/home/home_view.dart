import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/navigation_controller.dart';
import '../../controllers/photo_history_controller.dart';
import '../../controllers/photo_workflow_controller.dart';
import '../../controllers/settings_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../data/models/passport_photo_model.dart';
import '../../widgets/photo_spec_badge.dart';
import '../../widgets/portrait_vector_preview.dart';
import '../../widgets/section_header.dart';

/// Screen 1: Minimal, editorial Home experience for self-service passport photos.
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final photoController = Get.find<PhotoWorkflowController>();
    final historyController = Get.find<PhotoHistoryController>();
    final settingsController = Get.find<SettingsController>();
    final navController = Get.find<NavigationController>();

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Obx(() {
          final recent = historyController.recentPhotos;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Minimal Brand Header
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: AppColors.brandGradient,
                        borderRadius: BorderRadius.circular(13),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.purple.withValues(alpha: 0.22),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.portrait_rounded,
                        color: AppColors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pas Foto Instan',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                              letterSpacing: -0.3,
                            ),
                          ),
                          Text(
                            'Editor Pas Foto Otomatis',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.slate,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: navController.openProfile,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.softPurple,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.lightPurple.withValues(alpha: 0.35),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          settingsController.userInitials,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.purple,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Signature Gradient Hero Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: AppColors.brandGradient,
                    borderRadius: BorderRadius.circular(26),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.purple.withValues(alpha: 0.24),
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        AppColors.white.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.auto_fix_high_rounded,
                                        size: 13,
                                        color: AppColors.white,
                                      ),
                                      SizedBox(width: 5),
                                      Text(
                                        'ML Kit Auto Cutout',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),
                                const Text(
                                  'Buat Pas Foto\nDalam Hitungan Detik',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.white,
                                    height: 1.2,
                                    letterSpacing: -0.4,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Hapus latar otomatis, ganti warna solid atau gambar kustom, lalu simpan 300 DPI.',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color:
                                        AppColors.white.withValues(alpha: 0.88),
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),
                          SizedBox(
                            width: 82,
                            child: Transform.rotate(
                              angle: 0.04,
                              child: const PortraitVectorPreview(
                                backgroundColor: PhotoBackgroundColor.white,
                                size: PassportPhotoSize.size3x4,
                                portraitPresetIndex: 0,
                                borderRadius: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                photoController.startNewSession();
                                Get.toNamed(AppRoutes.captureSource);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.white,
                                foregroundColor: AppColors.purple,
                                elevation: 0,
                                minimumSize: const Size(0, 50),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              icon: const Icon(
                                Icons.add_a_photo_outlined,
                                size: 19,
                              ),
                              label: const Text(
                                'Buat Pas Foto',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14.5,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          InkWell(
                            onTap: () {
                              photoController.startNewSession();
                              Get.toNamed(AppRoutes.photoEditor);
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              height: 50,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              decoration: BoxDecoration(
                                color: AppColors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.white.withValues(alpha: 0.35),
                                ),
                              ),
                              child: const Row(
                                children: [
                                  Icon(
                                    Icons.tune_rounded,
                                    color: AppColors.white,
                                    size: 19,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'Editor',
                                    style: TextStyle(
                                      color: AppColors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // Quick Self-Service Presets
                const SectionHeader(
                  title: 'Template Cepat',
                  subtitle: 'Langsung buka editor dengan ukuran & latar populer',
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 142,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _QuickPresetTile(
                        title: 'Paspor Resmi',
                        subtitle: '4x6 • Putih',
                        size: PassportPhotoSize.size4x6,
                        mode: PhotoBackgroundMode.solidColor,
                        solidColor: PhotoBackgroundColor.white,
                        presetIndex: 0,
                        onTap: () => photoController.startFromQuickPreset(
                          size: PassportPhotoSize.size4x6,
                          mode: PhotoBackgroundMode.solidColor,
                          solidColor: PhotoBackgroundColor.white,
                          presetIndex: 0,
                        ),
                      ),
                      const SizedBox(width: 12),
                      _QuickPresetTile(
                        title: 'CPNS / Ijazah',
                        subtitle: '4x6 • Merah',
                        size: PassportPhotoSize.size4x6,
                        mode: PhotoBackgroundMode.solidColor,
                        solidColor: PhotoBackgroundColor.red,
                        presetIndex: 1,
                        onTap: () => photoController.startFromQuickPreset(
                          size: PassportPhotoSize.size4x6,
                          mode: PhotoBackgroundMode.solidColor,
                          solidColor: PhotoBackgroundColor.red,
                          presetIndex: 1,
                        ),
                      ),
                      const SizedBox(width: 12),
                      _QuickPresetTile(
                        title: 'KTP & SKCK',
                        subtitle: '3x4 • Biru',
                        size: PassportPhotoSize.size3x4,
                        mode: PhotoBackgroundMode.solidColor,
                        solidColor: PhotoBackgroundColor.blue,
                        presetIndex: 3,
                        onTap: () => photoController.startFromQuickPreset(
                          size: PassportPhotoSize.size3x4,
                          mode: PhotoBackgroundMode.solidColor,
                          solidColor: PhotoBackgroundColor.blue,
                          presetIndex: 3,
                        ),
                      ),
                      const SizedBox(width: 12),
                      _QuickPresetTile(
                        title: 'Aurora Studio',
                        subtitle: '4x6 • Gambar',
                        size: PassportPhotoSize.size4x6,
                        mode: PhotoBackgroundMode.customImage,
                        customImage: CustomBackgroundImage.purpleAurora,
                        presetIndex: 2,
                        onTap: () => photoController.startFromQuickPreset(
                          size: PassportPhotoSize.size4x6,
                          mode: PhotoBackgroundMode.customImage,
                          customImage: CustomBackgroundImage.purpleAurora,
                          presetIndex: 2,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // Recent Creations Strip
                SectionHeader(
                  title: 'Kreasi Terbaru',
                  subtitle: 'Ketuk untuk edit ulang atau simpan lembar cetak',
                  actionLabel: 'Riwayat',
                  onActionTap: navController.openHistory,
                ),
                const SizedBox(height: 14),
                if (recent.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: AppColors.softBackground,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Text(
                      'Belum ada foto tersimpan. Mulai ambil selfie atau pilih foto dari galeri untuk melihat hasil editan Anda di sini.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.slate,
                      ),
                    ),
                  )
                else
                  SizedBox(
                    height: 190,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: recent.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final photo = recent[index];
                        return GestureDetector(
                          onTap: () {
                            photoController.loadExistingPhotoForEdit(photo);
                            Get.toNamed(AppRoutes.photoEditor);
                          },
                          child: Container(
                            width: 142,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: AppColors.border),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.ink.withValues(alpha: 0.03),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Center(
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
                                      borderRadius: 12,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                PhotoSpecBadge(
                                  label:
                                      '${photo.size.label} • ${photo.backgroundDisplayLabel}',
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _QuickPresetTile extends StatelessWidget {
  const _QuickPresetTile({
    required this.title,
    required this.subtitle,
    required this.size,
    required this.mode,
    this.solidColor = PhotoBackgroundColor.white,
    this.customImage,
    required this.presetIndex,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final PassportPhotoSize size;
  final PhotoBackgroundMode mode;
  final PhotoBackgroundColor solidColor;
  final CustomBackgroundImage? customImage;
  final int presetIndex;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 132,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.softBackground,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Center(
                child: PortraitVectorPreview(
                  backgroundColor: solidColor,
                  size: size,
                  backgroundMode: mode,
                  customBackgroundImage: customImage,
                  portraitPresetIndex: presetIndex,
                  borderRadius: 10,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.purple,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
