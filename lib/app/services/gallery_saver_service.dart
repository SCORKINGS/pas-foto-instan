import 'dart:io';

import 'package:flutter/services.dart';

/// Outcome of exporting a processed JPG to the device's public Gallery folder.
class GallerySaveResult {
  const GallerySaveResult({
    required this.success,
    this.displayPath,
    this.uri,
    this.errorMessage,
  });

  final bool success;
  final String? displayPath;
  final String? uri;
  final String? errorMessage;
}

/// Saves JPG files into the public Android Gallery album ("Pas Foto").
abstract class GallerySaverService {
  Future<GallerySaveResult> saveJpgToGallery(
    File jpgFile, {
    String albumName = 'Pas Foto',
  });
}

/// MethodChannel implementation backed by Android MediaStore (`Pictures/Pas Foto`).
class MethodChannelGallerySaverService implements GallerySaverService {
  static const MethodChannel _channel = MethodChannel(
    'com.kelompok6.pasfoto/gallery',
  );

  @override
  Future<GallerySaveResult> saveJpgToGallery(
    File jpgFile, {
    String albumName = 'Pas Foto',
  }) async {
    if (!await jpgFile.exists()) {
      return const GallerySaveResult(
        success: false,
        errorMessage: 'File JPG tidak ditemukan di perangkat.',
      );
    }

    final segments = jpgFile.uri.pathSegments;
    final rawName = segments.isNotEmpty ? segments.last : '';
    final fileName = rawName.isNotEmpty
        ? rawName
        : 'pas_foto_${DateTime.now().millisecondsSinceEpoch}.jpg';

    try {
      final response = await _channel.invokeMapMethod<String, dynamic>(
        'saveJpgToGallery',
        {
          'filePath': jpgFile.path,
          'fileName': fileName,
          'albumName': albumName,
        },
      );
      return GallerySaveResult(
        success: true,
        uri: response?['uri'] as String?,
        displayPath:
            (response?['displayPath'] as String?) ??
            'Pictures/$albumName/$fileName',
      );
    } on MissingPluginException {
      return const GallerySaveResult(
        success: false,
        errorMessage:
            'Penyimpanan ke Galeri hanya tersedia di perangkat Android.',
      );
    } on PlatformException catch (e) {
      return GallerySaveResult(
        success: false,
        errorMessage: e.message ?? 'Gagal menyimpan foto ke Galeri HP.',
      );
    }
  }
}
