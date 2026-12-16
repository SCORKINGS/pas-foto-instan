import 'dart:io';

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
import '../../widgets/real_photo_preview.dart';
import '../../widgets/secondary_button.dart';

/// Screen 6: Personal Photo History gallery synced with REST API & local exports.
class PhotoHistoryView extends GetView<PhotoHistoryController> {
  const PhotoHistoryView({super.key});

  String _formatTimestamp(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$day/$month/${dt.year} • $hour:$minute';
  }

  Future<void> _openPhotoActionsSheet(
    BuildContext context,
    PassportPhotoModel photo,
    PhotoWorkflowController workflowController,
  ) async {
    final detailed = await controller.fetchDetail(photo) ?? photo;
    if (!context.mounted) return;

    await Get.bottomSheet(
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
                'Pas Foto ${detailed.size.label}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                '${detailed.backgroundDisplayLabel} • ${_formatTimestamp(detailed.createdAt)}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 220,
                child: RealPhotoPreview(
                  size: detailed.size,
                  localFile: detailed.imagePath != null
                      ? File(detailed.imagePath!)
                      : null,
                  networkUrl: detailed.photoUrl,
                  isLightBackground:
                      detailed.backgroundColor == PhotoBackgroundColor.white,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  PhotoSpecBadge(label: detailed.dimensionLabel),
                  PhotoSpecBadge(
                    label: detailed.backgroundDisplayLabel,
                    backgroundColor: AppColors.softBlue,
                    textColor: AppColors.blue,
                  ),
                  PhotoSpecBadge(
                    label: detailed.isSynced ? 'Server API' : 'Lokal',
                    backgroundColor: detailed.isSynced
                        ? AppColors.softSuccess
                        : AppColors.softBackground,
                    textColor: detailed.isSynced
                        ? AppColors.success
                        : AppColors.slate,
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
                        controller.deletePhoto(detailed);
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
                        workflowController.loadExistingPhotoForEdit(detailed);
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
          IconButton(
            onPressed: () => controller.refreshFromServer(),
            tooltip: 'Muat ulang dari server',
            icon: const Icon(Icons.refresh_rounded),
          ),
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
        final loading = controller.isLoading.value;
        final syncError = controller.syncErrorMessage.value;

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
                            gradient: selected
                                ? AppColors.buttonGradient
                                : null,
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
                              color: selected
                                  ? AppColors.white
                                  : AppColors.slate,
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
            if (syncError != null)
              Container(
                width: double.infinity,
                color: AppColors.softWarning,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      size: 18,
                      color: AppColors.warning,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        syncError,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => controller.refreshFromServer(),
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: loading && items.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : items.isEmpty
                  ? RefreshIndicator(
                      onRefresh: () => controller.refreshFromServer(),
                      child: ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          EmptyStateWidget(
                            icon: Icons.photo_library_outlined,
                            title: 'Belum Ada Foto di Riwayat',
                            subtitle: 'Foto pas foto yang Anda proses dan simpan akan tampil di sini.',
                            actionLabel: 'Buat Pas Foto',
                            onAction: () {
                              workflowController.startNewSession();
                              Get.toNamed(AppRoutes.captureSource);
                            },
                          ),
                        ],
                      ),
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = constraints.maxWidth > 620 ? 3 : 2;
                        return RefreshIndicator(
                          onRefresh: () => controller.refreshFromServer(),
                          child: GridView.builder(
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
                          ),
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
