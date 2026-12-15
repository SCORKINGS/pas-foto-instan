import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/photo_processing_controller.dart';
import '../models/background_color_option.dart';
import '../models/processed_photo_result.dart';

/// Developer preview screen for testing ML Kit selfie segmentation and JPG export.
/// Kept isolated from final end-user UI screens.
class PhotoTestView extends GetView<PhotoProcessingController> {
  const PhotoTestView({super.key});

  // Neutral lab palette with cobalt primary accent to keep photo colors accurate.
  static const Color _canvasBg = Color(0xFFF4F6F8);
  static const Color _surfaceBg = Color(0xFFFFFFFF);
  static const Color _borderColor = Color(0xFFD0D7DE);
  static const Color _inkPrimary = Color(0xFF111827);
  static const Color _inkSecondary = Color(0xFF4B5563);
  static const Color _accentBlue = Color(0xFF0B4EA2);
  static const Color _errorBg = Color(0xFFFEF2F2);
  static const Color _errorBorder = Color(0xFFFCA5A5);
  static const Color _errorInk = Color(0xFF991B1B);
  static const Color _warningBg = Color(0xFFFFFBEB);
  static const Color _warningBorder = Color(0xFFFCD34D);
  static const Color _warningInk = Color(0xFF92400E);
  static const Color _successBg = Color(0xFFECFDF5);
  static const Color _successBorder = Color(0xFF6EE7B7);
  static const Color _successInk = Color(0xFF065F46);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _canvasBg,
      appBar: AppBar(
        backgroundColor: _surfaceBg,
        foregroundColor: _inkPrimary,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Pas Foto Instan: Lab Segmentasi',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: _inkPrimary,
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: _borderColor),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 760;
            return SingleChildScrollView(
              padding: EdgeInsets.all(isWide ? 24 : 16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: isWide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 5, child: _buildControlsPanel()),
                            const SizedBox(width: 24),
                            Expanded(flex: 7, child: _buildPreviewPanel()),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildPreviewPanel(),
                            const SizedBox(height: 20),
                            _buildControlsPanel(),
                          ],
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildControlsPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surfaceBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _borderColor),
      ),
      child: Obx(() {
        final busy = controller.isProcessing.value || controller.isSaving.value;
        final hasInput = controller.hasInputImage;
        final hasOutput = controller.hasProcessedResult;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              '1. Sumber Foto',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: _inkPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                OutlinedButton.icon(
                  onPressed: busy ? null : controller.pickFromGallery,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(140, 48),
                    foregroundColor: _inkPrimary,
                    side: const BorderSide(color: _borderColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(Icons.photo_library_outlined, size: 20),
                  label: const Text('Pilih Galeri'),
                ),
                OutlinedButton.icon(
                  onPressed: busy ? null : controller.captureFromCamera,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(140, 48),
                    foregroundColor: _inkPrimary,
                    side: const BorderSide(color: _borderColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(Icons.photo_camera_outlined, size: 20),
                  label: const Text('Ambil Kamera'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              '2. Warna Latar Pas Foto',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: _inkPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: BackgroundColorOption.values
                  .map((option) => _buildColorChoice(option, busy))
                  .toList(),
            ),
            const SizedBox(height: 20),
            const Text(
              '3. Eksekusi & Ekspor',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: _inkPrimary,
              ),
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: (!hasInput || busy) ? null : controller.processPhoto,
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                backgroundColor: _accentBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: controller.isProcessing.value
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.auto_fix_high_outlined, size: 20),
              label: Text(
                controller.isProcessing.value
                    ? 'Memproses Foto...'
                    : 'Proses Foto',
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: (!hasOutput || busy) ? null : controller.saveResultJpg,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                foregroundColor: _inkPrimary,
                side: const BorderSide(color: _borderColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: controller.isSaving.value
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_alt_outlined, size: 20),
              label: Text(
                controller.isSaving.value
                    ? 'Menyimpan JPG...'
                    : 'Simpan Hasil JPG',
              ),
            ),
            _buildFeedbackBanners(),
          ],
        );
      }),
    );
  }

  Widget _buildColorChoice(BackgroundColorOption option, bool disabled) {
    final isSelected = controller.selectedBackground.value == option;
    return Semantics(
      button: true,
      selected: isSelected,
      label: 'Pilih background ${option.label}',
      child: InkWell(
        onTap: disabled ? null : () => controller.selectBackground(option),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 96),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFEFF6FF) : _surfaceBg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? _accentBlue : _borderColor,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: option.color,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFF6B7280)),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                option.label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: _inkPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeedbackBanners() {
    final error = controller.errorMessage.value;
    final status = controller.processingStatus.value;
    final warnings = controller.warnings;
    final savedFile = controller.savedOutputFile.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (controller.isProcessing.value && status.isNotEmpty) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFF93C5FD)),
            ),
            child: Row(
              children: [
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    status,
                    style: const TextStyle(fontSize: 13, color: _inkPrimary),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (error != null) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _errorBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: _errorBorder),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.error_outline, color: _errorInk, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    error,
                    style: const TextStyle(fontSize: 13, color: _errorInk),
                  ),
                ),
                IconButton(
                  onPressed: controller.clearError,
                  tooltip: 'Tutup pesan error',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  icon: const Icon(Icons.close, size: 18, color: _errorInk),
                ),
              ],
            ),
          ),
        ],
        if (warnings.isNotEmpty) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _warningBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: _warningBorder),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: _warningInk,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    warnings.join('\n'),
                    style: const TextStyle(fontSize: 13, color: _warningInk),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (savedFile != null) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _successBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: _successBorder),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  color: _successInk,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'JPG tersimpan di:\n${savedFile.path}',
                    style: const TextStyle(fontSize: 13, color: _successInk),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPreviewPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surfaceBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _borderColor),
      ),
      child: Obx(() {
        final File? inputFile = controller.selectedInputFile.value;
        final ProcessedPhotoResult? result = controller.processedResult.value;

        if (inputFile == null) {
          return const SizedBox(
            height: 280,
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.portrait_outlined,
                      size: 48,
                      color: _inkSecondary,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Belum ada foto yang dipilih.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: _inkPrimary,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Pilih foto dari galeri atau kamera untuk menguji segmentasi ML Kit dan penggantian background.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: _inkSecondary),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final twoColumns = constraints.maxWidth >= 520;
            final originalCard = _buildImageFrame(
              title: 'Foto Asli',
              child: Image.file(
                inputFile,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Center(
                  child: Text(
                    'Preview foto asli tidak dapat dimuat.',
                    style: TextStyle(color: _errorInk),
                  ),
                ),
              ),
            );
            final outputCard = _buildImageFrame(
              title: result == null
                  ? 'Hasil Segmentasi'
                  : 'Hasil (${result.backgroundColor.label})',
              child: result == null
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'Tekan "Proses Foto" untuk melihat hasil segmentasi.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13, color: _inkSecondary),
                        ),
                      ),
                    )
                  : Image.memory(
                      result.bytes,
                      fit: BoxFit.contain,
                      gaplessPlayback: true,
                    ),
            );

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (twoColumns)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: originalCard),
                      const SizedBox(width: 14),
                      Expanded(child: outputCard),
                    ],
                  )
                else ...[
                  originalCard,
                  const SizedBox(height: 14),
                  outputCard,
                ],
                if (result != null) ...[
                  const SizedBox(height: 14),
                  _buildMetadataSummary(result),
                ],
              ],
            );
          },
        );
      }),
    );
  }

  Widget _buildImageFrame({
    required String title,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: _inkPrimary,
          ),
        ),
        const SizedBox(height: 8),
        AspectRatio(
          aspectRatio: 3 / 4,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: _canvasBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: _borderColor),
            ),
            clipBehavior: Clip.antiAlias,
            child: child,
          ),
        ),
      ],
    );
  }

  Widget _buildMetadataSummary(ProcessedPhotoResult result) {
    final sizeKb = (result.fileSizeBytes / 1024).toStringAsFixed(1);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _canvasBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _borderColor),
      ),
      child: Text(
        'Output: ${result.width}x${result.height} px | '
        'Mask: ${result.maskWidth}x${result.maskHeight} px | '
        'Format: ${result.format.toUpperCase()} ($sizeKb KB) | '
        'Background: ${result.backgroundColor.hex} | '
        'Durasi: ${result.processingDurationMs} ms',
        style: const TextStyle(fontSize: 13, color: _inkPrimary),
      ),
    );
  }
}
