import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/photo_workflow_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/passport_photo_model.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/photo_spec_badge.dart';
import '../../widgets/portrait_vector_preview.dart';
import '../../widgets/secondary_button.dart';

/// Screen 2: Camera & Gallery self-service capture/selection screen.
class CaptureSourceView extends StatefulWidget {
  const CaptureSourceView({super.key});

  @override
  State<CaptureSourceView> createState() => _CaptureSourceViewState();
}

class _CaptureSourceViewState extends State<CaptureSourceView> {
  final _photoController = Get.find<PhotoWorkflowController>();
  int _selectedPreset = 0;

  static const _presetNames = <String>[
    'Potret 1',
    'Potret 2',
    'Hijab',
    'Jas Formal',
  ];

  @override
  void initState() {
    super.initState();
    _selectedPreset = _photoController.portraitPresetIndex.value;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text('Ambil atau Pilih Foto'),
      ),
      body: Obx(() {
        final isProcessing = _photoController.isProcessingMlKit.value;

        return Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Minimal ML Kit Auto-Cutout Pill
                  const PhotoSpecBadge(
                    label: 'Hapus Latar Otomatis Siap (Google ML Kit)',
                    icon: Icons.auto_awesome_rounded,
                  ),
                  const SizedBox(height: 16),

                  // Large Viewfinder / Portrait Preview Stage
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
                          height: 230,
                          child: PortraitVectorPreview(
                            backgroundColor: PhotoBackgroundColor.white,
                            size: PassportPhotoSize.size3x4,
                            portraitPresetIndex: _selectedPreset,
                            backgroundRemoved: false,
                            showHeadGuide: true,
                            borderRadius: 16,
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
                              label: 'Cahaya Terang',
                            ),
                            _PoseTipChip(
                              icon: Icons.face_retouching_natural_outlined,
                              label: 'Hadap Lurus',
                            ),
                            _PoseTipChip(
                              icon: Icons.checkroom_outlined,
                              label: 'Busana Rapi',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Sample Selfie / Gallery Strip
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Pilih Sampel Potret',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 104,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _presetNames.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final selected = _selectedPreset == index;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedPreset = index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 82,
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.softPurple
                                  : AppColors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: selected
                                    ? AppColors.purple
                                    : AppColors.border,
                                width: selected ? 1.8 : 1,
                              ),
                            ),
                            child: Column(
                              children: [
                                Expanded(
                                  child: PortraitVectorPreview(
                                    backgroundColor: PhotoBackgroundColor.white,
                                    size: PassportPhotoSize.size3x4,
                                    portraitPresetIndex: index,
                                    backgroundRemoved: false,
                                    borderRadius: 8,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  _presetNames[index],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: selected
                                        ? AppColors.purple
                                        : AppColors.slate,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 26),

                  // Prominent Capture & Gallery Actions
                  GradientButton(
                    label: 'Ambil Selfie dengan Kamera',
                    icon: Icons.camera_alt_outlined,
                    isLoading: isProcessing,
                    onPressed: () => _photoController.proceedToEditor(
                      source: PhotoSourceType.camera,
                      presetIndex: _selectedPreset,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SecondaryButton(
                    label: 'Pilih Foto dari Galeri',
                    icon: Icons.photo_library_outlined,
                    onPressed: isProcessing
                        ? null
                        : () => _photoController.proceedToEditor(
                              source: PhotoSourceType.gallery,
                              presetIndex: _selectedPreset,
                            ),
                  ),
                ],
              ),
            ),

            if (isProcessing)
              Container(
                color: AppColors.ink.withValues(alpha: 0.3),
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
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: AppColors.purple),
                      SizedBox(height: 16),
                      Text(
                        'Menghapus Latar Belakang...',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Mendeteksi wajah & segmentasi subjek',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12.5, color: AppColors.slate),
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
