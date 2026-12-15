import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../data/models/passport_photo_model.dart';

/// Renders a crisp studio-grade portrait preview with live background replacement:
/// either solid color (preset or custom hex), custom background image template,
/// or original unsegmented photo backdrop for before/after comparison.
class PortraitVectorPreview extends StatelessWidget {
  const PortraitVectorPreview({
    super.key,
    required this.backgroundColor,
    required this.size,
    this.backgroundMode = PhotoBackgroundMode.solidColor,
    this.customSolidColor,
    this.customBackgroundImage,
    this.portraitPresetIndex = 0,
    this.zoomScale = 1.0,
    this.brightness = 0.0,
    this.showHeadGuide = false,
    this.backgroundRemoved = true,
    this.borderRadius = 16,
  });

  final PhotoBackgroundColor backgroundColor;
  final PassportPhotoSize size;
  final PhotoBackgroundMode backgroundMode;
  final Color? customSolidColor;
  final CustomBackgroundImage? customBackgroundImage;
  final int portraitPresetIndex;
  final double zoomScale;
  final double brightness;
  final bool showHeadGuide;
  final bool backgroundRemoved;
  final double borderRadius;

  Color get _effectiveSolid => customSolidColor ?? backgroundColor.color;

  bool get _isLightBackground {
    if (!backgroundRemoved) return true;
    if (backgroundMode == PhotoBackgroundMode.customImage) {
      final template =
          customBackgroundImage ?? CustomBackgroundImage.studioLight;
      return template == CustomBackgroundImage.studioLight ||
          template == CustomBackgroundImage.minimalOffice ||
          template == CustomBackgroundImage.warmIvory;
    }
    return _effectiveSolid.computeLuminance() > 0.65;
  }

  @override
  Widget build(BuildContext context) {
    final isSolidWhite = backgroundRemoved &&
        backgroundMode == PhotoBackgroundMode.solidColor &&
        _effectiveSolid.computeLuminance() > 0.92;

    return AspectRatio(
      aspectRatio: size.aspectRatio,
      child: Container(
        decoration: BoxDecoration(
          color: backgroundRemoved &&
                  backgroundMode == PhotoBackgroundMode.solidColor
              ? _effectiveSolid
              : AppColors.white,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(
            color: isSolidWhite || !backgroundRemoved
                ? AppColors.border
                : Colors.transparent,
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.ink.withValues(alpha: 0.08),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius - 1),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (!backgroundRemoved)
                CustomPaint(
                  painter: _OriginalSelfieBackdropPainter(),
                )
              else if (backgroundMode == PhotoBackgroundMode.customImage)
                CustomPaint(
                  painter: CustomImageBackdropPainter(
                    template: customBackgroundImage ??
                        CustomBackgroundImage.studioLight,
                  ),
                ),
              Transform.scale(
                scale: zoomScale,
                alignment: Alignment.bottomCenter,
                child: CustomPaint(
                  painter: _PortraitIllustrationPainter(
                    presetIndex: portraitPresetIndex,
                    brightness: brightness,
                  ),
                ),
              ),
              if (showHeadGuide)
                IgnorePointer(
                  child: CustomPaint(
                    painter: _BiometricGuidePainter(
                      isDarkBackground: !_isLightBackground,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Renders realistic studio & scene custom background image previews.
class CustomImageBackdropPainter extends CustomPainter {
  CustomImageBackdropPainter({required this.template});

  final CustomBackgroundImage template;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    switch (template) {
      case CustomBackgroundImage.studioLight:
        final gradient = RadialGradient(
          center: const Alignment(0, -0.2),
          radius: 1.0,
          colors: [template.primaryColor, template.secondaryColor],
        );
        canvas.drawRect(rect, Paint()..shader = gradient.createShader(rect));
      case CustomBackgroundImage.royalBlueBackdrop:
      case CustomBackgroundImage.purpleAurora:
        final gradient = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [template.primaryColor, template.secondaryColor],
        );
        canvas.drawRect(rect, Paint()..shader = gradient.createShader(rect));
        canvas.drawCircle(
          Offset(size.width * 0.82, size.height * 0.18),
          size.width * 0.42,
          Paint()..color = Colors.white.withValues(alpha: 0.14),
        );
        canvas.drawCircle(
          Offset(size.width * 0.15, size.height * 0.78),
          size.width * 0.36,
          Paint()..color = Colors.white.withValues(alpha: 0.08),
        );
      case CustomBackgroundImage.minimalOffice:
        final gradient = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [template.primaryColor, template.secondaryColor],
        );
        canvas.drawRect(rect, Paint()..shader = gradient.createShader(rect));
        final panelPaint = Paint()..color = Colors.white.withValues(alpha: 0.35);
        canvas.drawRect(
          Rect.fromLTWH(size.width * 0.1, 0, size.width * 0.25, size.height),
          panelPaint,
        );
        canvas.drawRect(
          Rect.fromLTWH(size.width * 0.65, 0, size.width * 0.22, size.height),
          panelPaint,
        );
      case CustomBackgroundImage.warmIvory:
        final gradient = RadialGradient(
          center: const Alignment(0, -0.15),
          radius: 1.1,
          colors: [template.primaryColor, template.secondaryColor],
        );
        canvas.drawRect(rect, Paint()..shader = gradient.createShader(rect));
      case CustomBackgroundImage.customUpload:
        final gradient = LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            AppColors.gradientStart,
            AppColors.gradientMiddle,
            template.secondaryColor,
          ],
        );
        canvas.drawRect(rect, Paint()..shader = gradient.createShader(rect));
        canvas.drawCircle(
          Offset(size.width * 0.25, size.height * 0.25),
          size.width * 0.28,
          Paint()..color = AppColors.blue.withValues(alpha: 0.25),
        );
    }
  }

  @override
  bool shouldRepaint(covariant CustomImageBackdropPainter oldDelegate) {
    return oldDelegate.template != template;
  }
}

class _OriginalSelfieBackdropPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final wallPaint = Paint()..color = const Color(0xFFE2E8F0);
    canvas.drawRect(rect, wallPaint);

    // Subtle simulated indoor window & furniture blur
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.08, size.height * 0.08, size.width * 0.24,
          size.height * 0.45),
      Paint()..color = const Color(0xFFF8FAFC).withValues(alpha: 0.7),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.74, size.width, size.height * 0.26),
      Paint()..color = const Color(0xFFCBD5E1),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BiometricGuidePainter extends CustomPainter {
  _BiometricGuidePainter({required this.isDarkBackground});

  final bool isDarkBackground;

  @override
  void paint(Canvas canvas, Size size) {
    final guideColor = isDarkBackground
        ? Colors.white.withValues(alpha: 0.55)
        : AppColors.purple.withValues(alpha: 0.42);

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

class _PortraitIllustrationPainter extends CustomPainter {
  _PortraitIllustrationPainter({
    required this.presetIndex,
    required this.brightness,
  });

  final int presetIndex;
  final double brightness;

  Color _adjustBrightness(Color base) {
    if (brightness == 0) return base;
    final hsl = HSLColor.fromColor(base);
    final adjusted = (hsl.lightness + brightness * 0.35).clamp(0.08, 0.94);
    return hsl.withLightness(adjusted).toColor();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    final preset = presetIndex % 4;
    final isFemale = preset == 0 || preset == 2;
    final wearsHijab = preset == 2;

    final skinColor = _adjustBrightness(switch (preset) {
      0 => const Color(0xFFF3C6A5),
      1 => const Color(0xFFE7B692),
      2 => const Color(0xFFF0C29E),
      _ => const Color(0xFFDDA882),
    });

    final skinShadow = _adjustBrightness(const Color(0xFFD19A74));
    final hairColor = _adjustBrightness(switch (preset) {
      0 => const Color(0xFF1E293B),
      1 => const Color(0xFF0F172A),
      2 => const Color(0xFF1E293B),
      _ => const Color(0xFF27272A),
    });

    final jacketColor = _adjustBrightness(switch (preset) {
      0 => const Color(0xFF0F172A),
      1 => const Color(0xFF1E293B),
      2 => const Color(0xFF312E81),
      _ => const Color(0xFF1E293B),
    });

    final shirtColor = _adjustBrightness(const Color(0xFFF8FAFC));

    if (wearsHijab) {
      final hijabPaint =
          Paint()..color = _adjustBrightness(const Color(0xFF1E293B));
      final hijabPath = Path()
        ..moveTo(cx - w * 0.25, h * 0.36)
        ..quadraticBezierTo(cx, h * 0.12, cx + w * 0.25, h * 0.36)
        ..lineTo(cx + w * 0.30, h * 0.72)
        ..lineTo(cx - w * 0.30, h * 0.72)
        ..close();
      canvas.drawPath(hijabPath, hijabPaint);
    } else if (isFemale) {
      final backHairPaint = Paint()..color = hairColor;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, h * 0.42),
            width: w * 0.42,
            height: h * 0.42,
          ),
          Radius.circular(w * 0.20),
        ),
        backHairPaint,
      );
    }

    final torsoPath = Path()
      ..moveTo(cx - w * 0.40, h * 1.02)
      ..lineTo(cx - w * 0.34, h * 0.72)
      ..quadraticBezierTo(cx - w * 0.20, h * 0.62, cx, h * 0.62)
      ..quadraticBezierTo(cx + w * 0.20, h * 0.62, cx + w * 0.34, h * 0.72)
      ..lineTo(cx + w * 0.40, h * 1.02)
      ..close();
    canvas.drawPath(torsoPath, Paint()..color = jacketColor);

    final shirtPath = Path()
      ..moveTo(cx - w * 0.12, h * 0.63)
      ..lineTo(cx, h * 0.84)
      ..lineTo(cx + w * 0.12, h * 0.63)
      ..close();
    canvas.drawPath(shirtPath, Paint()..color = shirtColor);

    if (!isFemale) {
      final tiePaint = Paint()..color = AppColors.purple;
      final tiePath = Path()
        ..moveTo(cx - w * 0.024, h * 0.66)
        ..lineTo(cx + w * 0.024, h * 0.66)
        ..lineTo(cx + w * 0.032, h * 0.80)
        ..lineTo(cx, h * 0.84)
        ..lineTo(cx - w * 0.032, h * 0.80)
        ..close();
      canvas.drawPath(tiePath, tiePaint);
    }

    final neckRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx, h * 0.58),
        width: w * 0.14,
        height: h * 0.15,
      ),
      Radius.circular(w * 0.05),
    );
    canvas.drawRRect(neckRect, Paint()..color = skinColor);
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx, h * 0.53),
        width: w * 0.14,
        height: h * 0.08,
      ),
      0,
      3.14,
      false,
      Paint()..color = skinShadow.withValues(alpha: 0.45),
    );

    if (!wearsHijab) {
      final earPaint = Paint()..color = skinColor;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx - w * 0.175, h * 0.39),
          width: w * 0.055,
          height: h * 0.08,
        ),
        earPaint,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx + w * 0.175, h * 0.39),
          width: w * 0.055,
          height: h * 0.08,
        ),
        earPaint,
      );
    }

    final headRect = Rect.fromCenter(
      center: Offset(cx, h * 0.38),
      width: w * 0.34,
      height: h * 0.31,
    );
    canvas.drawOval(headRect, Paint()..color = skinColor);

    if (!wearsHijab) {
      final hairPaint = Paint()..color = hairColor;
      final hairPath = Path()
        ..moveTo(cx - w * 0.175, h * 0.35)
        ..quadraticBezierTo(cx - w * 0.18, h * 0.19, cx, h * 0.19)
        ..quadraticBezierTo(cx + w * 0.18, h * 0.19, cx + w * 0.175, h * 0.35)
        ..quadraticBezierTo(cx + w * 0.10, h * 0.27, cx - w * 0.02, h * 0.28)
        ..quadraticBezierTo(cx - w * 0.12, h * 0.28, cx - w * 0.175, h * 0.35)
        ..close();
      canvas.drawPath(hairPath, hairPaint);
    }

    final featurePaint = Paint()
      ..color = const Color(0xFF1E293B)
      ..style = PaintingStyle.fill;

    final eyeY = h * 0.375;
    canvas.drawCircle(Offset(cx - w * 0.065, eyeY), w * 0.016, featurePaint);
    canvas.drawCircle(Offset(cx + w * 0.065, eyeY), w * 0.016, featurePaint);

    final browPaint = Paint()
      ..color = hairColor
      ..strokeWidth = (w * 0.014).clamp(1.2, 3.0)
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(cx - w * 0.095, h * 0.345),
      Offset(cx - w * 0.035, h * 0.342),
      browPaint,
    );
    canvas.drawLine(
      Offset(cx + w * 0.035, h * 0.342),
      Offset(cx + w * 0.095, h * 0.345),
      browPaint,
    );

    final nosePaint = Paint()
      ..color = skinShadow
      ..strokeWidth = (w * 0.011).clamp(1.0, 2.2)
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(cx, h * 0.385),
      Offset(cx, h * 0.435),
      nosePaint,
    );

    final mouthPaint = Paint()
      ..color = const Color(0xFFB4695D)
      ..strokeWidth = (w * 0.015).clamp(1.3, 2.6)
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final mouthPath = Path()
      ..moveTo(cx - w * 0.048, h * 0.472)
      ..quadraticBezierTo(cx, h * 0.484, cx + w * 0.048, h * 0.472);
    canvas.drawPath(mouthPath, mouthPaint);
  }

  @override
  bool shouldRepaint(covariant _PortraitIllustrationPainter oldDelegate) {
    return oldDelegate.presetIndex != presetIndex ||
        oldDelegate.brightness != brightness;
  }
}
