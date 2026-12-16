import 'package:flutter/material.dart';

/// Color tokens and gradients for Pas Foto Instan (White + Purple + Blue).
class AppColors {
  AppColors._();

  // Primary Brand Palette
  static const Color white = Color(0xFFFFFFFF);
  static const Color purple = Color(0xFF6D28D9);
  static const Color lightPurple = Color(0xFF8B5CF6);
  static const Color blue = Color(0xFF3B82F6);
  static const Color softBackground = Color(0xFFF8FAFC);

  // Supporting Neutrals & Soft Surfaces
  static const Color softPurple = Color(0xFFF3E8FF);
  static const Color softBlue = Color(0xFFEFF6FF);
  static const Color ink = Color(0xFF0F172A);
  static const Color slate = Color(0xFF475569);
  static const Color mutedText = Color(0xFF94A3B8);
  static const Color border = Color(0xFFE2E8F0);
  static const Color divider = Color(0xFFF1F5F9);

  // Semantic Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color softSuccess = Color(0xFFECFDF5);
  static const Color warning = Color(0xFFF59E0B);
  static const Color softWarning = Color(0xFFFFFBEB);
  static const Color danger = Color(0xFFEF4444);
  static const Color softDanger = Color(0xFFFEF2F2);

  // Standard Passport Solid Background Colors (aligned with ML Kit engine)
  static const Color photoWhite = Color(0xFFFFFFFF);
  static const Color photoBlue = Color(0xFF0B4EA2);
  static const Color photoRed = Color(0xFFDB1514);

  // Brand Gradient: #7C3AED -> #4F46E5 -> #3B82F6
  static const Color gradientStart = Color(0xFF7C3AED);
  static const Color gradientMiddle = Color(0xFF4F46E5);
  static const Color gradientEnd = Color(0xFF3B82F6);

  static const LinearGradient brandGradient = LinearGradient(
    colors: [gradientStart, gradientMiddle, gradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient buttonGradient = LinearGradient(
    colors: [gradientStart, gradientMiddle, gradientEnd],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}
