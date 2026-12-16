import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../data/models/passport_photo_model.dart';

/// Displays an actual passport photo from memory bytes, local file, or network URL
/// with accurate aspect ratio and optional alignment guide overlay.
class RealPhotoPreview extends StatelessWidget {
  const RealPhotoPreview({
    super.key,
    required this.size,
    this.localFile,
    this.imageBytes,
    this.networkUrl,
    this.showHeadGuide = false,
    this.isLightBackground = false,
    this.borderRadius = 16,
  });

  final PassportPhotoSize size;
  final File? localFile;
  final Uint8List? imageBytes;
  final String? networkUrl;
  final bool showHeadGuide;
  final bool isLightBackground;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: size.aspectRatio,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.softBackground,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: AppColors.border, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: AppColors.ink.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius - 1),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _buildImageContent(),
              if (showHeadGuide)
                IgnorePointer(
                  child: CustomPaint(
                    painter: _BiometricGuidePainter(
                      isDarkBackground: !isLightBackground,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageContent() {
    if (imageBytes != null && imageBytes!.isNotEmpty) {
      return Image.memory(
        imageBytes!,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => _fallbackPlaceholder(),
      );
    }

    if (localFile != null && localFile!.existsSync()) {
      return Image.file(
        localFile!,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => _fallbackPlaceholder(),
      );
    }

    if (networkUrl != null && networkUrl!.isNotEmpty) {
      return Image.network(
        networkUrl!,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
        errorBuilder: (_, _, _) => _fallbackPlaceholder(),
      );
    }

    return _fallbackPlaceholder();
  }

  Widget _fallbackPlaceholder() {
    return const Center(
      child: Icon(Icons.portrait_outlined, size: 36, color: AppColors.slate),
    );
  }
}

class _BiometricGuidePainter extends CustomPainter {
  _BiometricGuidePainter({required this.isDarkBackground});

  final bool isDarkBackground;

  @override
  void paint(Canvas canvas, Size size) {
    final guideColor = isDarkBackground
        ? Colors.white.withValues(alpha: 0.55)
        : AppColors.purple.withValues(alpha: 0.45);

    final paint = Paint()
      ..color = guideColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final cx = size.width / 2;
    for (double y = size.height * 0.08; y < size.height * 0.92; y += 8) {
      canvas.drawLine(Offset(cx, y), Offset(cx, y + 4), paint);
    }

    final headOval = Rect.fromCenter(
      center: Offset(cx, size.height * 0.38),
      width: size.width * 0.44,
      height: size.height * 0.40,
    );
    canvas.drawOval(headOval, paint);

    final eyeY = size.height * 0.36;
    canvas.drawLine(
      Offset(size.width * 0.14, eyeY),
      Offset(size.width * 0.24, eyeY),
      paint,
    );
    canvas.drawLine(
      Offset(size.width * 0.76, eyeY),
      Offset(size.width * 0.86, eyeY),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _BiometricGuidePainter oldDelegate) {
    return oldDelegate.isDarkBackground != isDarkBackground;
  }
}
