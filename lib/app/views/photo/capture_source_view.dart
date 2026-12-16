import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/photo_workflow_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/passport_photo_model.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/photo_spec_badge.dart';
import '../../widgets/real_photo_preview.dart';
import '../../widgets/secondary_button.dart';

/// Screen 2: Camera & Gallery self-service capture/selection screen.
class CaptureSourceView extends GetView<PhotoWorkflowController> {
  const CaptureSourceView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(title: const Text('Ambil atau Pilih Foto')),
      body: Obx(() {
        final isProcessing = controller.isProcessingMlKit.value;
        final selectedFile = controller.selectedInputFile.value;
        final error = controller.errorMessage.value;
        final diagnostic = controller.errorDiagnosticDetails.value;
        final statusText = controller.processingStatus.value;

        return Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  PhotoSpecBadge(
                    label:
                        'Google ML Kit Selfie Segmentation (${controller.selectedSize.value.label} • ${controller.selectedBackground.value.label})',
                    icon: Icons.auto_fix_high_rounded,
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 22,
                      horizontal: 20,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.softBackground,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        SizedBox(
                          height: 240,
                          child: selectedFile != null
                              ? RealPhotoPreview(
                                  size: controller.selectedSize.value,
                                  localFile: selectedFile,
                                  showHeadGuide: true,
                                  borderRadius: 16,
                                )
                              : AspectRatio(
                                  aspectRatio:
                                      controller.selectedSize.value.aspectRatio,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: AppColors.border,
                                      ),
                                    ),
                                    padding: const EdgeInsets.all(12),
                                    child: const Center(
                                      child: SingleChildScrollView(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.person_outline_rounded,
                                              size: 38,
                                              color: AppColors.purple,
                                            ),
                                            SizedBox(height: 8),
                                            Text(
                                              'Siap Memproses Foto',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.ink,
                                              ),
                                            ),
                                            SizedBox(height: 4),
                                            Text(
                                              'Pilih kamera atau galeri.',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                color: AppColors.slate,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                        ),
                        const SizedBox(height: 14),
                        const Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            _PoseTipChip(
                              icon: Icons.wb_sunny_outlined,
                              label: 'Cahaya Cukup',
                            ),
                            _PoseTipChip(
                              icon: Icons.face_outlined,
                              label: 'Hadap Lurus',
                            ),
                            _PoseTipChip(
                              icon: Icons.checkroom_outlined,
                              label: 'Posisi Tegak',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (error != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.softDanger,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.danger.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            color: AppColors.danger,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  error,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.ink,
                                  ),
                                ),
                                if (diagnostic != null &&
                                    diagnostic.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Container(
                                    width: double.infinity,
                                    constraints: const BoxConstraints(
                                      maxHeight: 110,
                                    ),
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: AppColors.border,
                                      ),
                                    ),
                                    child: SingleChildScrollView(
                                      child: SelectableText(
                                        diagnostic,
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          fontFamily: 'monospace',
                                          color: AppColors.slate,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  GradientButton(
                    label: 'Ambil Foto dengan Kamera',
                    icon: Icons.camera_alt_outlined,
                    isLoading: isProcessing,
                    onPressed: () => controller.pickAndSegmentFromSource(
                      PhotoSourceType.camera,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SecondaryButton(
                    label: 'Pilih Foto dari Galeri',
                    icon: Icons.photo_library_outlined,
                    onPressed: isProcessing
                        ? null
                        : () => controller.pickAndSegmentFromSource(
                            PhotoSourceType.gallery,
                          ),
                  ),
                ],
              ),
            ),
            if (isProcessing)
              Container(
                color: AppColors.ink.withValues(alpha: 0.35),
                alignment: Alignment.center,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 32),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 22,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.purple.withValues(alpha: 0.16),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(color: AppColors.purple),
                      const SizedBox(height: 16),
                      const Text(
                        'Memproses Segmentasi...',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        statusText.isNotEmpty
                            ? statusText
                            : 'Menjalankan Google ML Kit Selfie Segmentation',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.slate,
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

class _PoseTipChip extends StatelessWidget {
  const _PoseTipChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.purple),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
