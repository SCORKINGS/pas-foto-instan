import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/photo_history_controller.dart';
import '../../controllers/settings_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/passport_photo_model.dart';
import '../../widgets/app_card.dart';
import '../../widgets/section_header.dart';

/// Screen 7: Personal Profile & Editor Preferences.
class ProfileView extends GetView<SettingsController> {
  const ProfileView({super.key});

  Future<void> _showEditProfileDialog() async {
    final nameCtrl = TextEditingController(text: controller.userName.value);
    final emailCtrl = TextEditingController(text: controller.userEmail.value);

    await Get.dialog<void>(
      AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text(
          'Edit Profil',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Nama Lengkap'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: const Size(0, 42)),
            onPressed: () {
              controller.updateUserProfile(
                newName: nameCtrl.text,
                newEmail: emailCtrl.text,
              );
              Get.back();
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final historyController = Get.find<PhotoHistoryController>();

    return Scaffold(
      backgroundColor: AppColors.softBackground,
      appBar: AppBar(
        titleSpacing: 20,
        title: const Text('Profil & Preferensi'),
      ),
      body: Obx(() {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Signature Gradient Profile Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.brandGradient,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.purple.withValues(alpha: 0.22),
                      blurRadius: 22,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.white.withValues(alpha: 0.5),
                          width: 1.5,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        controller.userInitials,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            controller.userName.value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            controller.userEmail.value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.white.withValues(alpha: 0.88),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${historyController.photos.length} Foto Tersimpan',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _showEditProfileDialog,
                      tooltip: 'Edit profil',
                      icon: const Icon(
                        Icons.edit_outlined,
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Default Editor Preferences
              const SectionHeader(
                title: 'Preferensi Editor',
                subtitle: 'Setelan bawaan saat mulai mengedit pas foto',
              ),
              const SizedBox(height: 12),
              AppCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ukuran Default',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: PassportPhotoSize.values.map((size) {
                        final selected =
                            controller.defaultPhotoSize.value == size;
                        return ChoiceChip(
                          label: Text('${size.label} (${size.dimensionCm})'),
                          selected: selected,
                          showCheckmark: false,
                          selectedColor: AppColors.softPurple,
                          side: BorderSide(
                            color: selected ? AppColors.purple : AppColors.border,
                          ),
                          labelStyle: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: selected ? AppColors.purple : AppColors.ink,
                          ),
                          onSelected: (_) => controller.setDefaultSize(size),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Warna Latar Default',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: PhotoBackgroundColor.values.map((bg) {
                        final selected = controller.defaultBgColor.value == bg;
                        return ChoiceChip(
                          avatar: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: bg.color,
                              shape: BoxShape.circle,
                              border: bg.needsBorder
                                  ? Border.all(color: AppColors.border)
                                  : null,
                            ),
                          ),
                          label: Text(bg.label),
                          selected: selected,
                          showCheckmark: false,
                          selectedColor: AppColors.softPurple,
                          side: BorderSide(
                            color: selected ? AppColors.purple : AppColors.border,
                          ),
                          labelStyle: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: selected ? AppColors.purple : AppColors.ink,
                          ),
                          onSelected: (_) =>
                              controller.setDefaultBackground(bg),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    DropdownButtonFormField<String>(
                      initialValue: controller.exportQuality.value,
                      decoration: const InputDecoration(
                        labelText: 'Resolusi Simpan',
                        prefixIcon: Icon(Icons.high_quality_outlined),
                      ),
                      items: controller.qualityOptions
                          .map(
                            (q) => DropdownMenuItem(value: q, child: Text(q)),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) controller.setExportQuality(val);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // AI Cutout & Sync Toggles
              const SectionHeader(
                title: 'Pemrosesan Otomatis',
              ),
              const SizedBox(height: 12),
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Column(
                  children: [
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      activeTrackColor: AppColors.purple,
                      secondary: const Icon(
                        Icons.auto_fix_high_outlined,
                        color: AppColors.purple,
                      ),
                      title: const Text(
                        'Hapus Latar Otomatis (ML Kit)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                      subtitle: const Text(
                        'Pisahkan subjek selfie secara otomatis',
                        style: TextStyle(fontSize: 12, color: AppColors.slate),
                      ),
                      value: controller.mlKitAutoSegment.value,
                      onChanged: (val) =>
                          controller.mlKitAutoSegment.value = val,
                    ),
                    const Divider(),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      activeTrackColor: AppColors.purple,
                      secondary: const Icon(
                        Icons.face_outlined,
                        color: AppColors.purple,
                      ),
                      title: const Text(
                        'Panduan Bingkai Wajah',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                      subtitle: const Text(
                        'Bantu posisi kepala & bahu tetap simetris',
                        style: TextStyle(fontSize: 12, color: AppColors.slate),
                      ),
                      value: controller.mlKitFaceGuide.value,
                      onChanged: (val) =>
                          controller.mlKitFaceGuide.value = val,
                    ),
                    const Divider(),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      activeTrackColor: AppColors.purple,
                      secondary: const Icon(
                        Icons.cloud_done_outlined,
                        color: AppColors.blue,
                      ),
                      title: const Text(
                        'Cadangkan ke Cloud',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                      subtitle: const Text(
                        'Sinkronkan riwayat foto ke server pribadi',
                        style: TextStyle(fontSize: 12, color: AppColors.slate),
                      ),
                      value: controller.autoCloudSync.value,
                      onChanged: (val) =>
                          controller.autoCloudSync.value = val,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.restore_rounded,
                        color: AppColors.purple,
                      ),
                      title: const Text(
                        'Reset Preferensi Editor',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                      onTap: controller.resetDefaults,
                    ),
                    const Divider(),
                    const ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.info_outline_rounded,
                        color: AppColors.slate,
                      ),
                      title: Text(
                        'Pas Foto Instan v2.0',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                      subtitle: Text(
                        'Self-Service Passport Photo Editor',
                        style: TextStyle(fontSize: 12, color: AppColors.slate),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
