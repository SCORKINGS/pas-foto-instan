import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Standard Indonesian passport photo solid background colors.
enum PhotoBackgroundColor {
  white(
    label: 'Putih',
    subtitle: 'Paspor & Visa',
    color: AppColors.photoWhite,
    needsBorder: true,
  ),
  blue(
    label: 'Biru',
    subtitle: 'KTP & Administrasi',
    color: AppColors.photoBlue,
    needsBorder: false,
  ),
  red(
    label: 'Merah',
    subtitle: 'CPNS & Ijazah',
    color: AppColors.photoRed,
    needsBorder: false,
  );

  const PhotoBackgroundColor({
    required this.label,
    required this.subtitle,
    required this.color,
    required this.needsBorder,
  });

  final String label;
  final String subtitle;
  final Color color;
  final bool needsBorder;
}

/// Whether the replaced background is a solid color or a custom image/backdrop.
enum PhotoBackgroundMode {
  solidColor(label: 'Warna Solid'),
  customImage(label: 'Gambar Latar');

  const PhotoBackgroundMode({required this.label});
  final String label;
}

/// Curated studio & custom image background templates.
enum CustomBackgroundImage {
  studioLight(
    label: 'Studio Terang',
    subtitle: 'Vignette putih lembut',
    primaryColor: Color(0xFFF8FAFC),
    secondaryColor: Color(0xFFCBD5E1),
  ),
  royalBlueBackdrop(
    label: 'Backdrop Biru',
    subtitle: 'Gradasi studio biru',
    primaryColor: Color(0xFF3B82F6),
    secondaryColor: Color(0xFF1E3A8A),
  ),
  purpleAurora(
    label: 'Aurora Ungu',
    subtitle: 'Gradasi ungu modern',
    primaryColor: Color(0xFF7C3AED),
    secondaryColor: Color(0xFF3B82F6),
  ),
  minimalOffice(
    label: 'Interior Minimalis',
    subtitle: 'Bokeh kantor modern',
    primaryColor: Color(0xFFE2E8F0),
    secondaryColor: Color(0xFF94A3B8),
  ),
  warmIvory(
    label: 'Ivory Hangat',
    subtitle: 'Tekstur krem lembut',
    primaryColor: Color(0xFFFEF3C7),
    secondaryColor: Color(0xFFD6D3D1),
  ),
  customUpload(
    label: 'Galeri Sendiri',
    subtitle: 'Gambar kustom pilihan',
    primaryColor: Color(0xFF6D28D9),
    secondaryColor: Color(0xFF1E293B),
  );

  const CustomBackgroundImage({
    required this.label,
    required this.subtitle,
    required this.primaryColor,
    required this.secondaryColor,
  });

  final String label;
  final String subtitle;
  final Color primaryColor;
  final Color secondaryColor;
}

/// Standard Indonesian passport photo print sizes.
enum PassportPhotoSize {
  size2x3(
    label: '2x3',
    dimensionCm: '2 x 3 cm',
    pixelResolution: '236 x 354 px',
    aspectRatio: 2 / 3,
    description: 'SIM, kartu pelajar, kartu anggota',
  ),
  size3x4(
    label: '3x4',
    dimensionCm: '3 x 4 cm',
    pixelResolution: '354 x 472 px',
    aspectRatio: 3 / 4,
    description: 'Ijazah, lamaran kerja, SKCK',
  ),
  size4x6(
    label: '4x6',
    dimensionCm: '4 x 6 cm',
    pixelResolution: '472 x 709 px',
    aspectRatio: 4 / 6,
    description: 'Paspor, visa, seleksi CPNS',
  );

  const PassportPhotoSize({
    required this.label,
    required this.dimensionCm,
    required this.pixelResolution,
    required this.aspectRatio,
    required this.description,
  });

  final String label;
  final String dimensionCm;
  final String pixelResolution;
  final double aspectRatio;
  final String description;
}

/// Image acquisition source before ML Kit segmentation.
enum PhotoSourceType {
  camera(label: 'Kamera Selfie'),
  gallery(label: 'Galeri Perangkat');

  const PhotoSourceType({required this.label});
  final String label;
}

/// Model representing a single generated or saved passport photo.
class PassportPhotoModel {
  const PassportPhotoModel({
    required this.id,
    required this.applicantId,
    required this.backgroundColor,
    required this.size,
    required this.sourceType,
    required this.portraitPresetIndex,
    required this.createdAt,
    this.brightness = 0.0,
    this.zoomScale = 1.0,
    this.autoCentered = true,
    this.backgroundRemoved = true,
    this.backgroundMode = PhotoBackgroundMode.solidColor,
    this.customColorHex,
    this.customBackgroundImage,
    this.customBackgroundPath,
    this.edgeSoftness = 0.25,
    this.imagePath,
    this.notes,
  });

  final String id;
  final String applicantId;
  final PhotoBackgroundColor backgroundColor;
  final PassportPhotoSize size;
  final PhotoSourceType sourceType;

  /// Mock portrait style index (0..3) used until real image files are attached.
  final int portraitPresetIndex;
  final DateTime createdAt;
  final double brightness;
  final double zoomScale;
  final bool autoCentered;
  final bool backgroundRemoved;

  /// Solid color vs custom image background support.
  final PhotoBackgroundMode backgroundMode;

  /// Optional custom ARGB color value when user picks outside the 3 presets.
  final int? customColorHex;

  /// Optional built-in or uploaded custom background image template.
  final CustomBackgroundImage? customBackgroundImage;

  /// Local file path placeholder for user-picked custom background image.
  final String? customBackgroundPath;

  /// Cutout edge feathering (0.0..1.0) for natural ML Kit blending.
  final double edgeSoftness;

  /// Local file or remote URL placeholder for future ML Kit / API integration.
  final String? imagePath;
  final String? notes;

  Color get effectiveSolidColor =>
      customColorHex != null ? Color(customColorHex!) : backgroundColor.color;

  String get backgroundDisplayLabel {
    if (!backgroundRemoved) return 'Latar Asli';
    if (backgroundMode == PhotoBackgroundMode.customImage) {
      return customBackgroundImage?.label ?? 'Gambar Kustom';
    }
    if (customColorHex != null) {
      if (customColorHex == AppColors.photoWhite.toARGB32()) return 'Putih';
      if (customColorHex == AppColors.photoBlue.toARGB32()) return 'Biru';
      if (customColorHex == AppColors.photoRed.toARGB32()) return 'Merah';
      return 'Warna Kustom';
    }
    return backgroundColor.label;
  }

  PassportPhotoModel copyWith({
    String? id,
    String? applicantId,
    PhotoBackgroundColor? backgroundColor,
    PassportPhotoSize? size,
    PhotoSourceType? sourceType,
    int? portraitPresetIndex,
    DateTime? createdAt,
    double? brightness,
    double? zoomScale,
    bool? autoCentered,
    bool? backgroundRemoved,
    PhotoBackgroundMode? backgroundMode,
    int? customColorHex,
    bool clearCustomColor = false,
    CustomBackgroundImage? customBackgroundImage,
    String? customBackgroundPath,
    double? edgeSoftness,
    String? imagePath,
    String? notes,
  }) {
    return PassportPhotoModel(
      id: id ?? this.id,
      applicantId: applicantId ?? this.applicantId,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      size: size ?? this.size,
      sourceType: sourceType ?? this.sourceType,
      portraitPresetIndex: portraitPresetIndex ?? this.portraitPresetIndex,
      createdAt: createdAt ?? this.createdAt,
      brightness: brightness ?? this.brightness,
      zoomScale: zoomScale ?? this.zoomScale,
      autoCentered: autoCentered ?? this.autoCentered,
      backgroundRemoved: backgroundRemoved ?? this.backgroundRemoved,
      backgroundMode: backgroundMode ?? this.backgroundMode,
      customColorHex:
          clearCustomColor ? null : (customColorHex ?? this.customColorHex),
      customBackgroundImage:
          customBackgroundImage ?? this.customBackgroundImage,
      customBackgroundPath: customBackgroundPath ?? this.customBackgroundPath,
      edgeSoftness: edgeSoftness ?? this.edgeSoftness,
      imagePath: imagePath ?? this.imagePath,
      notes: notes ?? this.notes,
    );
  }
}
