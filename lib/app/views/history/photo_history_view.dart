import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/photo_history_controller.dart';
import '../../controllers/photo_workflow_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../data/models/passport_photo_model.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/photo_spec_badge.dart';
import '../../widgets/portrait_vector_preview.dart';
import '../../widgets/secondary_button.dart';

/// Screen 6: Personal Photo History gallery with filters, preview modal,
/// edit-again, and delete actions.
class PhotoHistoryView extends GetView<PhotoHistoryController> {
  const PhotoHistoryView({super.key});

  String _formatTimestamp(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$day/$month/${dt.year} • $hour:$minute';
  }

  void _openPhotoActionsSheet(
    BuildContext context,
    PassportPhotoModel photo,
    PhotoWorkflowController workflowController,
  ) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 26),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Pas Foto ${photo.size.label}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                '${photo.backgroundDisplayLabel} • ${_formatTimestamp(photo.createdAt)}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 220,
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
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  PhotoSpecBadge(label: photo.size.dimensionCm),
                  PhotoSpecBadge(
                    label: photo.backgroundDisplayLabel,
                    backgroundColor: AppColors.softBlue,
                    textColor: AppColors.blue,
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      label: 'Hapus',
                      icon: Icons.delete_outline_rounded,
                      foregroundColor: AppColors.danger,
                      borderColor: AppColors.danger.withValues(alpha: 0.3),
                      onPressed: () {
                        Get.back();
                        controller.deletePhoto(photo.id);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: GradientButton(
                      label: 'Edit Ulang',
                      icon: Icons.tune_rounded,
                      onPressed: () {
                        Get.back();
                        workflowController.loadExistingPhotoForEdit(photo);
                        Get.toNamed(AppRoutes.photoEditor);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final workflowController = Get.find<PhotoWorkflowController>();

    return Scaffold(
      backgroundColor: AppColors.softBackground,
      appBar: AppBar(
        titleSpacing: 20,
        title: const Text('Riwayat Foto'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: () {
                workflowController.startNewSession();
                Get.toNamed(AppRoutes.captureSource);
              },
              icon: const Icon(Icons.add_a_photo_outlined, size: 18),
              label: const Text('Buat Baru'),
            ),
          ),
        ],
      ),
      body: Obx(() {
        final items = controller.filteredPhotos;
        final currentFilter = controller.activeFilter.value;

        return Column(
          children: [
            Container(
              width: double.infinity,
              color: AppColors.white,
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: HistoryFilter.values.map((filter) {
                    final selected = currentFilter == filter;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => controller.setFilter(filter),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            gradient: selected ? AppColors.buttonGradient : null,
                            color: selected ? null : AppColors.softBackground,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: selected
                                  ? Colors.transparent
                                  : AppColors.border,
                            ),
                          ),
                          child: Text(
                            filter.label,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: selected ? AppColors.white : AppColors.slate,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: items.isEmpty
                  ? SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: EmptyStateWidget(
                        icon: Icons.photo_library_outlined,
                        title: 'Belum Ada Foto di Riwayat',
                        subtitle:
                            'Foto yang Anda edit dan simpan akan tampil rapi di sini.',
                        actionLabel: 'Buat Pas Foto',
                        onAction: () {
                          workflowController.startNewSession();
                          Get.toNamed(AppRoutes.captureSource);
                        },
                      ),
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = constraints.maxWidth > 620 ? 3 : 2;
                        return GridView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                          itemCount: items.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: columns,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                            childAspectRatio: 0.67,
                          ),
                          itemBuilder: (context, index) {
                            final photo = items[index];
                            return AppCard(
                              padding: const EdgeInsets.all(10),
                              onTap: () => _openPhotoActionsSheet(
                                context,
                                photo,
                                workflowController,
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
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      PhotoSpecBadge(label: photo.size.label),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          photo.backgroundDisplayLabel,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.ink,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _formatTimestamp(photo.createdAt),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.slate,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        );
      }),
    );
  }
}
