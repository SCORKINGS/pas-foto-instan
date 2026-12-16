import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../models/background_color_option.dart';

/// Standard Indonesian passport photo solid background colors.
enum PhotoBackgroundColor {
  white(
    code: 'white',
    label: 'Putih',
    subtitle: 'Paspor & Visa',
    color: AppColors.photoWhite,
    needsBorder: true,
    engineOption: BackgroundColorOption.white,
  ),
  blue(
    code: 'blue',
    label: 'Biru',
    subtitle: 'KTP & Administrasi',
    color: AppColors.photoBlue,
    needsBorder: false,
    engineOption: BackgroundColorOption.blue,
  ),
  red(
    code: 'red',
    label: 'Merah',
    subtitle: 'CPNS & Ijazah',
    color: AppColors.photoRed,
    needsBorder: false,
    engineOption: BackgroundColorOption.red,
  );

  const PhotoBackgroundColor({
    required this.code,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.needsBorder,
    required this.engineOption,
  });

  final String code;
  final String label;
  final String subtitle;
  final Color color;
  final bool needsBorder;
  final BackgroundColorOption engineOption;

  static PhotoBackgroundColor fromCode(String? code) {
    final normalized = (code ?? '').trim().toLowerCase();
    for (final item in values) {
      if (item.code == normalized) {
        return item;
      }
    }
    return PhotoBackgroundColor.red;
  }
}

/// Standard Indonesian passport photo print sizes with real output pixel targets.
enum PassportPhotoSize {
  size2x3(
    code: '2x3',
    label: '2x3',
    dimensionCm: '2 x 3 cm',
    targetWidth: 236,
    targetHeight: 354,
    aspectRatio: 2 / 3,
    description: 'SIM, kartu pelajar, kartu anggota',
  ),
  size3x4(
    code: '3x4',
    label: '3x4',
    dimensionCm: '3 x 4 cm',
    targetWidth: 354,
    targetHeight: 472,
    aspectRatio: 3 / 4,
    description: 'Ijazah, lamaran kerja, SKCK',
  ),
  size4x6(
    code: '4x6',
    label: '4x6',
    dimensionCm: '4 x 6 cm',
    targetWidth: 472,
    targetHeight: 709,
    aspectRatio: 4 / 6,
    description: 'Paspor, visa, seleksi CPNS',
  );

  const PassportPhotoSize({
    required this.code,
    required this.label,
    required this.dimensionCm,
    required this.targetWidth,
    required this.targetHeight,
    required this.aspectRatio,
    required this.description,
  });

  final String code;
  final String label;
  final String dimensionCm;
  final int targetWidth;
  final int targetHeight;
  final double aspectRatio;
  final String description;

  String get pixelResolution => '$targetWidth x $targetHeight px';

  static PassportPhotoSize fromCode(String? code) {
    final normalized = (code ?? '').trim().toLowerCase();
    for (final item in values) {
      if (item.code == normalized) {
        return item;
      }
    }
    return PassportPhotoSize.size3x4;
  }
}

/// Image acquisition source before ML Kit segmentation.
enum PhotoSourceType {
  camera(label: 'Kamera'),
  gallery(label: 'Galeri');

  const PhotoSourceType({required this.label});
  final String label;
}

/// Model representing a processed or server-stored passport photo.
class PassportPhotoModel {
  const PassportPhotoModel({
    required this.id,
    this.serverId,
    required this.backgroundColor,
    required this.size,
    required this.sourceType,
    required this.createdAt,
    this.updatedAt,
    this.brightness = 0.0,
    this.zoomScale = 1.0,
    this.backgroundRemoved = true,
    this.imagePath,
    this.photoUrl,
    this.fileName,
    this.width,
    this.height,
    this.fileSizeBytes,
    this.notes,
  });

  final String id;
  final int? serverId;
  final PhotoBackgroundColor backgroundColor;
  final PassportPhotoSize size;
  final PhotoSourceType sourceType;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final double brightness;
  final double zoomScale;
  final bool backgroundRemoved;

  /// Local JPG file path on the device.
  final String? imagePath;

  /// Remote HTTP URL returned by the REST API.
  final String? photoUrl;

  final String? fileName;
  final int? width;
  final int? height;
  final int? fileSizeBytes;
  final String? notes;

  bool get isSynced => serverId != null;

  String get backgroundDisplayLabel =>
      backgroundRemoved ? backgroundColor.label : 'Latar Asli';

  String get dimensionLabel => (width != null && height != null)
      ? '$width x $height px'
      : size.pixelResolution;

  factory PassportPhotoModel.fromApiJson(
    Map<String, dynamic> json, {
    String? baseUrl,
    String? localImagePath,
  }) {
    final rawId = json['id'];
    final parsedId = rawId is int ? rawId : int.tryParse(rawId.toString());
    final fileName = json['file_name'] as String?;
    String? resolvedUrl = json['photo_url'] as String?;

    if (resolvedUrl != null && baseUrl != null && baseUrl.isNotEmpty) {
      final parsedUri = Uri.tryParse(resolvedUrl);
      if (parsedUri != null &&
          (parsedUri.host == 'localhost' || parsedUri.host == '127.0.0.1') &&
          fileName != null) {
        final normalizedBase = baseUrl.replaceAll(RegExp(r'/+$'), '');
        resolvedUrl =
            '$normalizedBase/storage/photos/${Uri.encodeComponent(fileName)}';
      }
    }

    return PassportPhotoModel(
      id: (parsedId ?? DateTime.now().millisecondsSinceEpoch).toString(),
      serverId: parsedId,
      backgroundColor: PhotoBackgroundColor.fromCode(
        json['background_color'] as String?,
      ),
      size: PassportPhotoSize.fromCode(json['photo_size'] as String?),
      sourceType: PhotoSourceType.gallery,
      createdAt:
          DateTime.tryParse('${json['created_at'] ?? ''}') ?? DateTime.now(),
      updatedAt: DateTime.tryParse('${json['updated_at'] ?? ''}'),
      imagePath: localImagePath,
      photoUrl: resolvedUrl,
      fileName: fileName,
      width: (json['width'] as num?)?.toInt(),
      height: (json['height'] as num?)?.toInt(),
      fileSizeBytes: (json['file_size'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toLocalJson() {
    return <String, dynamic>{
      'id': id,
      'serverId': serverId,
      'backgroundColor': backgroundColor.code,
      'size': size.code,
      'sourceType': sourceType.name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'brightness': brightness,
      'zoomScale': zoomScale,
      'backgroundRemoved': backgroundRemoved,
      'imagePath': imagePath,
      'photoUrl': photoUrl,
      'fileName': fileName,
      'width': width,
      'height': height,
      'fileSizeBytes': fileSizeBytes,
      'notes': notes,
    };
  }

  factory PassportPhotoModel.fromLocalJson(Map<String, dynamic> json) {
    return PassportPhotoModel(
      id: (json['id'] ?? '').toString(),
      serverId: (json['serverId'] as num?)?.toInt(),
      backgroundColor: PhotoBackgroundColor.fromCode(
        json['backgroundColor'] as String?,
      ),
      size: PassportPhotoSize.fromCode(json['size'] as String?),
      sourceType: json['sourceType'] == 'camera'
          ? PhotoSourceType.camera
          : PhotoSourceType.gallery,
      createdAt:
          DateTime.tryParse('${json['createdAt'] ?? ''}') ?? DateTime.now(),
      updatedAt: DateTime.tryParse('${json['updatedAt'] ?? ''}'),
      brightness: (json['brightness'] as num?)?.toDouble() ?? 0.0,
      zoomScale: (json['zoomScale'] as num?)?.toDouble() ?? 1.0,
      backgroundRemoved: (json['backgroundRemoved'] as bool?) ?? true,
      imagePath: json['imagePath'] as String?,
      photoUrl: json['photoUrl'] as String?,
      fileName: json['fileName'] as String?,
      width: (json['width'] as num?)?.toInt(),
      height: (json['height'] as num?)?.toInt(),
      fileSizeBytes: (json['fileSizeBytes'] as num?)?.toInt(),
      notes: json['notes'] as String?,
    );
  }

  PassportPhotoModel copyWith({
    String? id,
    int? serverId,
    PhotoBackgroundColor? backgroundColor,
    PassportPhotoSize? size,
    PhotoSourceType? sourceType,
    DateTime? createdAt,
    DateTime? updatedAt,
    double? brightness,
    double? zoomScale,
    bool? backgroundRemoved,
    String? imagePath,
    String? photoUrl,
    String? fileName,
    int? width,
    int? height,
    int? fileSizeBytes,
    String? notes,
  }) {
    return PassportPhotoModel(
      id: id ?? this.id,
      serverId: serverId ?? this.serverId,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      size: size ?? this.size,
      sourceType: sourceType ?? this.sourceType,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      brightness: brightness ?? this.brightness,
      zoomScale: zoomScale ?? this.zoomScale,
      backgroundRemoved: backgroundRemoved ?? this.backgroundRemoved,
      imagePath: imagePath ?? this.imagePath,
      photoUrl: photoUrl ?? this.photoUrl,
      fileName: fileName ?? this.fileName,
      width: width ?? this.width,
      height: height ?? this.height,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      notes: notes ?? this.notes,
    );
  }
}
