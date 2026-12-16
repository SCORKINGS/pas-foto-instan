import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/photo_workflow_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/passport_photo_model.dart';
import '../../widgets/app_card.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/photo_spec_badge.dart';
import '../../widgets/real_photo_preview.dart';

/// Screen 4: Background Picker with 8 solid studio colors and scenic vacation backdrops.
class BackgroundPickerView extends GetView<PhotoWorkflowController> {
  const BackgroundPickerView({super.key});

  @override
  Widget build(BuildContext context) {
    final solidOptions = PhotoBackgroundColor.solidOptions;
    final scenicOptions = PhotoBackgroundColor.scenicOptions;

    return Scaffold(
      backgroundColor: AppColors.softBackground,
      appBar: AppBar(title: const Text('Pilih Latar Belakang')),
      body: Obx(() {
        final size = controller.selectedSize.value;
        final presetBg = controller.selectedBackground.value;
        final processed = controller.processedResult.value;
        final originalFile = controller.selectedInputFile.value;

        return Column(
          children: [
            Container(
              width: double.infinity,
              color: AppColors.white,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
              child: Column(
                children: [
                  SizedBox(
                    height: 190,
                    child: RealPhotoPreview(
                      size: size,
                      localFile: processed?.outputFile ?? originalFile,
                      imageBytes: processed?.bytes,
                      isLightBackground: presetBg == PhotoBackgroundColor.white,
                      borderRadius: 16,
                    ),
                  ),
                  const SizedBox(height: 12),
                  PhotoSpecBadge(
                    label: 'Aktif: ${controller.activeBackgroundLabel}',
                    dotColor: presetBg.color,
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pemandangan & Tempat Liburan',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Ganti latar dengan pantai, lautan, pegunungan, atau senja memakai mask ML Kit.',
                      style: TextStyle(fontSize: 12.5, color: AppColors.slate),
                    ),
                    const SizedBox(height: 12),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: scenicOptions.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.92,
                          ),
                      itemBuilder: (context, index) {
                        final bg = scenicOptions[index];
                        final selected =
                            presetBg == bg &&
                            controller.backgroundRemoved.value;
                        return _ScenicBackdropCard(
                          background: bg,
                          selected: selected,
                          onTap: () => controller.selectPresetSolidColor(bg),
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Warna Studio Solid',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Pilihan warna standar resmi maupun variasi warna studio lainnya.',
                      style: TextStyle(fontSize: 12.5, color: AppColors.slate),
                    ),
                    const SizedBox(height: 12),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: solidOptions.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            childAspectRatio: 2.35,
                          ),
                      itemBuilder: (context, index) {
                        final bg = solidOptions[index];
                        final selected =
                            presetBg == bg &&
                            controller.backgroundRemoved.value;
                        return _SolidColorCard(
                          background: bg,
                          selected: selected,
                          onTap: () => controller.selectPresetSolidColor(bg),
                        );
                      },
                    ),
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
                child: GradientButton(
                  label: 'Terapkan Latar Belakang',
                  icon: Icons.check_rounded,
                  onPressed: Get.back,
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _ScenicBackdropCard extends StatelessWidget {
  const _ScenicBackdropCard({
    required this.background,
    required this.selected,
    required this.onTap,
  });

  final PhotoBackgroundColor background;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(8),
      borderColor: selected ? AppColors.purple : AppColors.border,
      backgroundColor: selected ? AppColors.softPurple : AppColors.white,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (background.assetPath != null)
                    Image.asset(background.assetPath!, fit: BoxFit.cover)
                  else
                    Container(color: background.color),
                  if (selected)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: const BoxDecoration(
                          color: AppColors.purple,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            background.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: selected ? AppColors.purple : AppColors.ink,
            ),
          ),
          Text(
            background.subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11.5, color: AppColors.slate),
          ),
        ],
      ),
    );
  }
}

class _SolidColorCard extends StatelessWidget {
  const _SolidColorCard({
    required this.background,
    required this.selected,
    required this.onTap,
  });

  final PhotoBackgroundColor background;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isLight = background.color.computeLuminance() > 0.85;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      borderColor: selected ? AppColors.purple : AppColors.border,
      backgroundColor: selected ? AppColors.softPurple : AppColors.white,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: background.color,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: background.needsBorder || isLight
                    ? AppColors.slate
                    : Colors.transparent,
              ),
            ),
            child: selected
                ? Icon(
                    Icons.check_rounded,
                    size: 18,
                    color: isLight ? AppColors.purple : AppColors.white,
                  )
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  background.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: selected ? AppColors.purple : AppColors.ink,
                  ),
                ),
                Text(
                  background.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: AppColors.slate),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
