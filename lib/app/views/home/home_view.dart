import 'dart:io';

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
import '../../widgets/real_photo_preview.dart';
import '../../widgets/section_header.dart';

/// Screen 1: Home dashboard for self-service passport photo creation.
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
                            color: AppColors.lightPurple.withValues(
                              alpha: 0.35,
                            ),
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
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.18),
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
                              'Google ML Kit Selfie Segmentation',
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
                        'Buat Pas Foto\nDari Kamera atau Galeri',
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
                        'Pisahkan latar otomatis, pilih warna merah, biru, atau putih, lalu ekspor JPG ukuran 2x3, 3x4, atau 4x6.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.white.withValues(alpha: 0.9),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: () {
                          photoController.startNewSession();
                          Get.toNamed(AppRoutes.captureSource);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.white,
                          foregroundColor: AppColors.purple,
                          elevation: 0,
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: const Icon(Icons.add_a_photo_outlined, size: 19),
                        label: const Text(
                          'Buat Pas Foto',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                const SectionHeader(
                  title: 'Template Cepat',
                  subtitle:
                      'Pilih ukuran & latar standar sebelum mengambil foto',
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 134,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _QuickPresetTile(
                        title: 'Paspor Resmi',
                        subtitle: '4x6 • Putih',
                        size: PassportPhotoSize.size4x6,
                        background: PhotoBackgroundColor.white,
                        onTap: () => photoController.startFromQuickPreset(
                          size: PassportPhotoSize.size4x6,
                          background: PhotoBackgroundColor.white,
                        ),
                      ),
                      const SizedBox(width: 12),
                      _QuickPresetTile(
                        title: 'CPNS / Ijazah',
                        subtitle: '4x6 • Merah',
                        size: PassportPhotoSize.size4x6,
                        background: PhotoBackgroundColor.red,
                        onTap: () => photoController.startFromQuickPreset(
                          size: PassportPhotoSize.size4x6,
                          background: PhotoBackgroundColor.red,
                        ),
                      ),
                      const SizedBox(width: 12),
                      _QuickPresetTile(
                        title: 'KTP & SKCK',
                        subtitle: '3x4 • Biru',
                        size: PassportPhotoSize.size3x4,
                        background: PhotoBackgroundColor.blue,
                        onTap: () => photoController.startFromQuickPreset(
                          size: PassportPhotoSize.size3x4,
                          background: PhotoBackgroundColor.blue,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                SectionHeader(
                  title: 'Kreasi Terbaru',
                  subtitle: 'Ketuk untuk edit ulang atau melihat detail',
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
                      'Belum ada foto tersimpan. Mulai ambil foto dari kamera atau pilih foto dari galeri.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: AppColors.slate),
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
                          onTap: () =>
                              photoController.loadExistingPhotoForEdit(photo),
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
                                    child: RealPhotoPreview(
                                      size: photo.size,
                                      localFile: photo.imagePath != null
                                          ? File(photo.imagePath!)
                                          : null,
                                      networkUrl: photo.photoUrl,
                                      isLightBackground:
                                          photo.backgroundColor ==
                                          PhotoBackgroundColor.white,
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
    required this.background,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final PassportPhotoSize size;
  final PhotoBackgroundColor background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isLight = background == PhotoBackgroundColor.white;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 136,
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
                child: AspectRatio(
                  aspectRatio: size.aspectRatio,
                  child: Container(
                    decoration: BoxDecoration(
                      color: background.color,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isLight ? AppColors.border : Colors.transparent,
                      ),
                    ),
                    child: Icon(
                      Icons.person_rounded,
                      size: 28,
                      color: isLight
                          ? AppColors.slate.withValues(alpha: 0.65)
                          : AppColors.white.withValues(alpha: 0.85),
                    ),
                  ),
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
