import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/photo_workflow_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/passport_photo_model.dart';
import '../../widgets/app_card.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/photo_spec_badge.dart';
import '../../widgets/real_photo_preview.dart';

/// Screen 4: Dedicated Background Color Picker (Merah, Biru, Putih) powered by cached ML Kit mask.
class BackgroundPickerView extends GetView<PhotoWorkflowController> {
  const BackgroundPickerView({super.key});

  @override
  Widget build(BuildContext context) {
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
                      'Standar Warna Latar Pas Foto',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Perubahan warna memanfaatkan mask segmentasi ML Kit yang sudah tersimpan.',
                      style: TextStyle(fontSize: 12.5, color: AppColors.slate),
                    ),
                    const SizedBox(height: 14),
                    ...PhotoBackgroundColor.values.map((bg) {
                      final selected =
                          presetBg == bg && controller.backgroundRemoved.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: AppCard(
                          padding: const EdgeInsets.all(14),
                          borderColor: selected
                              ? AppColors.purple
                              : AppColors.border,
                          backgroundColor: selected
                              ? AppColors.softPurple
                              : AppColors.white,
                          onTap: () => controller.selectPresetSolidColor(bg),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: bg.color,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: bg.needsBorder
                                        ? AppColors.slate
                                        : Colors.transparent,
                                  ),
                                ),
                                child: selected
                                    ? Icon(
                                        Icons.check_rounded,
                                        color: bg == PhotoBackgroundColor.white
                                            ? AppColors.purple
                                            : AppColors.white,
                                      )
                                    : null,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      bg.label,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: selected
                                            ? AppColors.purple
                                            : AppColors.ink,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${bg.subtitle} (${bg.engineOption.hex})',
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
                      );
                    }),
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
