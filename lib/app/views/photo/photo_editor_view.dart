import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/photo_workflow_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../data/models/passport_photo_model.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/photo_spec_badge.dart';
import '../../widgets/real_photo_preview.dart';

/// Screen 3: Flagship Photo Editor displaying real ML Kit segmented output,
/// size cropping (2x3, 3x4, 4x6), background colors (Red, Blue, White), and zoom/brightness.
class PhotoEditorView extends StatefulWidget {
  const PhotoEditorView({super.key});

  @override
  State<PhotoEditorView> createState() => _PhotoEditorViewState();
}

class _PhotoEditorViewState extends State<PhotoEditorView> {
  final _controller = Get.find<PhotoWorkflowController>();
  int _toolTabIndex = 0; // 0 = Latar & Ukuran, 1 = Penyesuaian

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softBackground,
      appBar: AppBar(
        title: const Text('Editor Pas Foto'),
        actions: [
          Obx(
            () => IconButton(
              onPressed: () => _controller.compareOriginal.toggle(),
              tooltip: 'Bandingkan foto asli',
              icon: Icon(
                Icons.compare_rounded,
                color: _controller.compareOriginal.value
                    ? AppColors.purple
                    : AppColors.slate,
              ),
            ),
          ),
          Obx(
            () => IconButton(
              onPressed: () => _controller.showHeadGuide.toggle(),
              tooltip: 'Garis bantu posisi',
              icon: Icon(
                _controller.showHeadGuide.value
                    ? Icons.grid_on_rounded
                    : Icons.grid_off_rounded,
                color: _controller.showHeadGuide.value
                    ? AppColors.purple
                    : AppColors.slate,
              ),
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Obx(() {
        final size = _controller.selectedSize.value;
        final presetBg = _controller.selectedBackground.value;
        final isCutoutActive =
            _controller.backgroundRemoved.value &&
            !_controller.compareOriginal.value;
        final processed = _controller.processedResult.value;
        final originalFile = _controller.selectedInputFile.value;
        final reapplying = _controller.isReapplyingEdit.value;
        final warnings = _controller.warnings;

        return Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        PhotoSpecBadge(
                          label: '${size.label} • ${size.pixelResolution}',
                        ),
                        const SizedBox(width: 8),
                        PhotoSpecBadge(
                          label: _controller.activeBackgroundLabel,
                          backgroundColor: AppColors.softBlue,
                          textColor: AppColors.blue,
                          dotColor: isCutoutActive ? presetBg.color : null,
                        ),
                      ],
                    ),
                    if (warnings.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.softWarning,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.warning.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Text(
                          warnings.first,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Expanded(
                      child: Center(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            RealPhotoPreview(
                              size: size,
                              localFile: _controller.compareOriginal.value
                                  ? originalFile
                                  : processed?.outputFile,
                              imageBytes: _controller.compareOriginal.value
                                  ? null
                                  : processed?.bytes,
                              showHeadGuide: _controller.showHeadGuide.value,
                              isLightBackground:
                                  !isCutoutActive ||
                                  presetBg == PhotoBackgroundColor.white,
                              borderRadius: 18,
                            ),
                            if (reapplying)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.ink.withValues(alpha: 0.75),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.white,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Memperbarui foto...',
                                      style: TextStyle(
                                        color: AppColors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
                border: const Border(top: BorderSide(color: AppColors.border)),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.ink.withValues(alpha: 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, -6),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.softBackground,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            _DockTab(
                              label: 'Latar & Ukuran',
                              icon: Icons.palette_outlined,
                              selected: _toolTabIndex == 0,
                              onTap: () => setState(() => _toolTabIndex = 0),
                            ),
                            _DockTab(
                              label: 'Penyesuaian',
                              icon: Icons.tune_rounded,
                              selected: _toolTabIndex == 1,
                              onTap: () => setState(() => _toolTabIndex = 1),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (_toolTabIndex == 0) ...[
                        Row(
                          children: PassportPhotoSize.values.map((item) {
                            final selected = size == item;
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: item == PassportPhotoSize.size4x6
                                      ? 0
                                      : 8,
                                ),
                                child: GestureDetector(
                                  onTap: () => _controller.setPhotoSize(item),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 160),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 9,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: selected
                                          ? AppColors.buttonGradient
                                          : null,
                                      color: selected
                                          ? null
                                          : AppColors.softBackground,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: selected
                                            ? Colors.transparent
                                            : AppColors.border,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      '${item.label} (${item.dimensionCm})',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: selected
                                            ? AppColors.white
                                            : AppColors.ink,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            const Text(
                              'Latar:',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: PhotoBackgroundColor.values.map((
                                    bg,
                                  ) {
                                    final active =
                                        presetBg == bg &&
                                        _controller.backgroundRemoved.value;
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 12),
                                      child: _ColorDotSwatch(
                                        color: bg.color,
                                        assetPath: bg.assetPath,
                                        label: bg.label,
                                        selected: active,
                                        onTap: () => _controller
                                            .selectPresetSolidColor(bg),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () =>
                                  Get.toNamed(AppRoutes.backgroundPicker),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                backgroundColor: AppColors.softPurple,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: const Icon(
                                Icons.palette_outlined,
                                size: 16,
                              ),
                              label: const Text(
                                'Detail',
                                style: TextStyle(fontSize: 12.5),
                              ),
                            ),
                          ],
                        ),
                      ] else ...[
                        _MiniSlider(
                          icon: Icons.zoom_in_rounded,
                          label: 'Crop Zoom',
                          valueText:
                              '${(_controller.zoomScale.value * 100).round()}%',
                          value: _controller.zoomScale.value,
                          min: 1.0,
                          max: 1.35,
                          onChanged: _controller.setZoomScale,
                        ),
                        _MiniSlider(
                          icon: Icons.brightness_6_outlined,
                          label: 'Cahaya',
                          valueText:
                              '${(_controller.brightness.value * 100).round()}%',
                          value: _controller.brightness.value,
                          min: -0.25,
                          max: 0.25,
                          onChanged: _controller.setBrightness,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: FilterChip(
                                label: const Text('Hapus Latar ML Kit'),
                                selected: _controller.backgroundRemoved.value,
                                selectedColor: AppColors.softPurple,
                                checkmarkColor: AppColors.purple,
                                onSelected: _controller.setBackgroundRemoved,
                              ),
                            ),
                            const SizedBox(width: 8),
                            TextButton.icon(
                              onPressed: _controller.resetEditorAdjustments,
                              icon: const Icon(Icons.refresh_rounded, size: 17),
                              label: const Text('Reset'),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 16),
                      GradientButton(
                        label: 'Lanjut ke Hasil & Simpan',
                        icon: Icons.check_circle_outline_rounded,
                        isLoading: reapplying,
                        onPressed: _controller.generatePreviewResult,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _DockTab extends StatelessWidget {
  const _DockTab({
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
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.ink.withValues(alpha: 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? AppColors.purple : AppColors.slate,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? AppColors.purple : AppColors.slate,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ColorDotSwatch extends StatelessWidget {
  const _ColorDotSwatch({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
    this.assetPath,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? assetPath;

  @override
  Widget build(BuildContext context) {
    final isLight = assetPath == null && color.computeLuminance() > 0.85;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 38,
            height: 38,
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? AppColors.purple : AppColors.border,
                width: selected ? 2 : 1,
              ),
            ),
            child: ClipOval(
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: isLight ? Border.all(color: AppColors.slate) : null,
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (assetPath != null)
                      Image.asset(assetPath!, fit: BoxFit.cover),
                    if (selected)
                      Container(
                        color: assetPath != null
                            ? AppColors.ink.withValues(alpha: 0.32)
                            : Colors.transparent,
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: isLight ? AppColors.purple : AppColors.white,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? AppColors.purple : AppColors.slate,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniSlider extends StatelessWidget {
  const _MiniSlider({
    required this.icon,
    required this.label,
    required this.valueText,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final String valueText;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: AppColors.purple),
        const SizedBox(width: 6),
        SizedBox(
          width: 66,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
        ),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.purple,
              inactiveTrackColor: AppColors.softPurple,
              thumbColor: AppColors.purple,
              trackHeight: 3.5,
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              onChanged: onChanged,
            ),
          ),
        ),
        SizedBox(
          width: 42,
          child: Text(
            valueText,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.purple,
            ),
          ),
        ),
      ],
    );
  }
}
