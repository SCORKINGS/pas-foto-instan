import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/photo_workflow_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/passport_photo_model.dart';
import '../../widgets/app_card.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/photo_spec_badge.dart';
import '../../widgets/portrait_vector_preview.dart';
import '../../widgets/secondary_button.dart';

/// Screen 4: Dedicated Background Color & Custom Image Picker.
class BackgroundPickerView extends StatefulWidget {
  const BackgroundPickerView({super.key});

  @override
  State<BackgroundPickerView> createState() => _BackgroundPickerViewState();
}

class _BackgroundPickerViewState extends State<BackgroundPickerView> {
  final _controller = Get.find<PhotoWorkflowController>();
  late int _activeTab; // 0 = Solid Colors, 1 = Custom Images

  static const _extendedPalette = <({String name, Color color})>[
    (name: 'Biru Langit', color: Color(0xFF3B82F6)),
    (name: 'Biru Navy', color: Color(0xFF1E3A8A)),
    (name: 'Ungu Studio', color: Color(0xFF6D28D9)),
    (name: 'Lavender', color: Color(0xFFEDE9FE)),
    (name: 'Abu Terang', color: Color(0xFFE2E8F0)),
    (name: 'Abu Slate', color: Color(0xFF475569)),
    (name: 'Maroon', color: Color(0xFF991B1B)),
    (name: 'Mint Lembut', color: Color(0xFFD1FAE5)),
  ];

  @override
  void initState() {
    super.initState();
    _activeTab =
        _controller.backgroundMode.value == PhotoBackgroundMode.customImage
            ? 1
            : 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softBackground,
      appBar: AppBar(
        title: const Text('Pilih Latar Belakang'),
      ),
      body: Obx(() {
        final size = _controller.selectedSize.value;
        final bgMode = _controller.backgroundMode.value;
        final presetBg = _controller.selectedBackground.value;
        final customColor = _controller.customSolidColor.value;
        final customImage = _controller.selectedCustomImage.value;

        return Column(
          children: [
            // Live Portrait Preview Header
            Container(
              width: double.infinity,
              color: AppColors.white,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
              child: Column(
                children: [
                  SizedBox(
                    height: 170,
                    child: PortraitVectorPreview(
                      backgroundColor: presetBg,
                      size: size,
                      backgroundMode: bgMode,
                      customSolidColor: customColor,
                      customBackgroundImage: customImage,
                      portraitPresetIndex:
                          _controller.portraitPresetIndex.value,
                      zoomScale: _controller.zoomScale.value,
                      brightness: _controller.brightness.value,
                      borderRadius: 16,
                    ),
                  ),
                  const SizedBox(height: 12),
                  PhotoSpecBadge(
                    label: 'Aktif: ${_controller.activeBackgroundLabel}',
                    dotColor: bgMode == PhotoBackgroundMode.solidColor
                        ? _controller.effectiveSolidColor
                        : null,
                    icon: bgMode == PhotoBackgroundMode.customImage
                        ? Icons.wallpaper_rounded
                        : null,
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // Mode Tabs: Warna Solid vs Gambar Latar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    _PickerTabButton(
                      label: 'Warna Solid',
                      icon: Icons.circle_outlined,
                      selected: _activeTab == 0,
                      onTap: () => setState(() => _activeTab = 0),
                    ),
                    _PickerTabButton(
                      label: 'Gambar Kustom',
                      icon: Icons.wallpaper_rounded,
                      selected: _activeTab == 1,
                      onTap: () => setState(() => _activeTab = 1),
                    ),
                  ],
                ),
              ),
            ),

            // Picker Body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: _activeTab == 0
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Standar Pas Foto Resmi',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: PhotoBackgroundColor.values.map((bg) {
                              final selected = bgMode ==
                                      PhotoBackgroundMode.solidColor &&
                                  customColor == null &&
                                  presetBg == bg;
                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right: bg == PhotoBackgroundColor.red
                                        ? 0
                                        : 10,
                                  ),
                                  child: AppCard(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                      horizontal: 8,
                                    ),
                                    borderColor: selected
                                        ? AppColors.purple
                                        : AppColors.border,
                                    backgroundColor: selected
                                        ? AppColors.softPurple
                                        : AppColors.white,
                                    onTap: () => _controller
                                        .selectPresetSolidColor(bg),
                                    child: Column(
                                      children: [
                                        Container(
                                          width: 38,
                                          height: 38,
                                          decoration: BoxDecoration(
                                            color: bg.color,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: bg.needsBorder
                                                  ? AppColors.border
                                                  : Colors.transparent,
                                            ),
                                          ),
                                          child: selected
                                              ? Icon(
                                                  Icons.check_rounded,
                                                  size: 20,
                                                  color: bg ==
                                                          PhotoBackgroundColor
                                                              .white
                                                      ? AppColors.purple
                                                      : AppColors.white,
                                                )
                                              : null,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          bg.label,
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                            color: selected
                                                ? AppColors.purple
                                                : AppColors.ink,
                                          ),
                                        ),
                                        Text(
                                          bg.subtitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 10.5,
                                            color: AppColors.slate,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 22),

                          Text(
                            'Palet Warna Kustom',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 10),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _extendedPalette.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 4,
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 10,
                              childAspectRatio: 0.92,
                            ),
                            itemBuilder: (context, index) {
                              final item = _extendedPalette[index];
                              final selected = bgMode ==
                                      PhotoBackgroundMode.solidColor &&
                                  customColor?.toARGB32() ==
                                      item.color.toARGB32();
                              final isLight =
                                  item.color.computeLuminance() > 0.75;

                              return GestureDetector(
                                onTap: () => _controller
                                    .selectCustomSolidColor(item.color),
                                child: Container(
                                  padding: const EdgeInsets.all(8),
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
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 30,
                                        height: 30,
                                        decoration: BoxDecoration(
                                          color: item.color,
                                          shape: BoxShape.circle,
                                          border: isLight
                                              ? Border.all(
                                                  color: AppColors.border,
                                                )
                                              : null,
                                        ),
                                        child: selected
                                            ? Icon(
                                                Icons.check_rounded,
                                                size: 16,
                                                color: isLight
                                                    ? AppColors.purple
                                                    : AppColors.white,
                                              )
                                            : null,
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        item.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.ink,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SecondaryButton(
                            label: 'Unggah Gambar Latar dari Galeri',
                            icon: Icons.add_photo_alternate_outlined,
                            onPressed: () {
                              _controller.selectCustomBackgroundImage(
                                CustomBackgroundImage.customUpload,
                              );
                              Get.snackbar(
                                'Gambar Latar Dipilih',
                                'Latar kustom galeri diterapkan pada pratinjau.',
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: AppColors.ink,
                                colorText: AppColors.white,
                                margin: const EdgeInsets.all(16),
                                borderRadius: 14,
                              );
                            },
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'Backdrop Studio & Kustom',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 10),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: CustomBackgroundImage.values.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 1.05,
                            ),
                            itemBuilder: (context, index) {
                              final template =
                                  CustomBackgroundImage.values[index];
                              final selected = bgMode ==
                                      PhotoBackgroundMode.customImage &&
                                  customImage == template;

                              return GestureDetector(
                                onTap: () => _controller
                                    .selectCustomBackgroundImage(template),
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? AppColors.softPurple
                                        : AppColors.white,
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: selected
                                          ? AppColors.purple
                                          : AppColors.border,
                                      width: selected ? 2 : 1,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              child: CustomPaint(
                                                painter:
                                                    CustomImageBackdropPainter(
                                                  template: template,
                                                ),
                                              ),
                                            ),
                                            if (selected)
                                              Positioned(
                                                top: 6,
                                                right: 6,
                                                child: Container(
                                                  width: 24,
                                                  height: 24,
                                                  decoration:
                                                      const BoxDecoration(
                                                    color: AppColors.purple,
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: const Icon(
                                                    Icons.check_rounded,
                                                    color: AppColors.white,
                                                    size: 15,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        template.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.ink,
                                        ),
                                      ),
                                      Text(
                                        template.subtitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppColors.slate,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
              ),
            ),

            // Bottom Apply CTA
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
                  onPressed: () => Get.back(),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _PickerTabButton extends StatelessWidget {
  const _PickerTabButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            gradient: selected ? AppColors.buttonGradient : null,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? AppColors.white : AppColors.slate,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected ? AppColors.white : AppColors.slate,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
