import 'dart:io';

import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../models/background_color_option.dart';
import '../models/photo_processing_exception.dart';
import '../models/photo_processing_options.dart';
import '../models/processed_photo_result.dart';
import '../models/segmentation_result.dart';
import '../services/photo_processing_service.dart';

/// Manages photo selection, background color options, ML processing, and JPG export state.
class PhotoProcessingController extends GetxController {
  PhotoProcessingController({
    required this._photoProcessingService,
    ImagePicker? imagePicker,
  }) : _imagePicker = imagePicker ?? ImagePicker();

  final PhotoProcessingService _photoProcessingService;
  final ImagePicker _imagePicker;

  final Rxn<File> selectedInputFile = Rxn<File>();
  final Rx<BackgroundColorOption> selectedBackground =
      BackgroundColorOption.red.obs;
  final RxBool isProcessing = false.obs;
  final RxBool isSaving = false.obs;
  final RxString processingStatus = ''.obs;
  final RxnString errorMessage = RxnString();
  final Rxn<ProcessedPhotoResult> processedResult = Rxn<ProcessedPhotoResult>();
  final Rxn<File> savedOutputFile = Rxn<File>();
  final RxList<String> warnings = <String>[].obs;

  SegmentationResult? _cachedSegmentation;
  String? _cachedSegmentationFilePath;

  bool get hasInputImage => selectedInputFile.value != null;
  bool get hasProcessedResult => processedResult.value != null;

  Future<void> pickFromGallery() => _pickImage(ImageSource.gallery);

  Future<void> captureFromCamera() => _pickImage(ImageSource.camera);

  Future<void> _pickImage(ImageSource source) async {
    if (isProcessing.value || isSaving.value) {
      return;
    }

    errorMessage.value = null;
    try {
      final XFile? picked = await _imagePicker.pickImage(source: source);
      if (picked == null) {
        return;
      }

      selectedInputFile.value = File(picked.path);
      processedResult.value = null;
      savedOutputFile.value = null;
      warnings.clear();
      _cachedSegmentation = null;
      _cachedSegmentationFilePath = null;
    } on PlatformException catch (e) {
      errorMessage.value = e.message?.isNotEmpty == true
          ? 'Gagal mengakses gambar: ${e.message}'
          : 'Izin kamera atau galeri ditolak perangkat.';
    } catch (_) {
      errorMessage.value = 'Gagal memilih foto dari perangkat.';
    }
  }

  Future<void> selectBackground(BackgroundColorOption color) async {
    if (selectedBackground.value == color) {
      return;
    }
    selectedBackground.value = color;

    final inputFile = selectedInputFile.value;
    if (inputFile != null &&
        _cachedSegmentation != null &&
        _cachedSegmentationFilePath == inputFile.path &&
        !isProcessing.value) {
      await _reapplyBackgroundWithCachedMask(inputFile, _cachedSegmentation!);
    }
  }

  Future<void> processPhoto() async {
    final inputFile = selectedInputFile.value;
    if (inputFile == null) {
      errorMessage.value =
          'Pilih foto dari galeri atau kamera terlebih dahulu.';
      return;
    }

    if (isProcessing.value) {
      return;
    }

    isProcessing.value = true;
    errorMessage.value = null;
    savedOutputFile.value = null;
    processingStatus.value = 'Menjalankan segmentasi subjek dengan ML Kit...';

    try {
      final bundle = await _photoProcessingService.processPhotoWithMask(
        inputFile: inputFile,
        options: PhotoProcessingOptions(
          backgroundColor: selectedBackground.value,
        ),
      );
      _cachedSegmentation = bundle.segmentation;
      _cachedSegmentationFilePath = inputFile.path;
      processedResult.value = bundle.result;
      warnings.assignAll(bundle.result.warnings);
    } on PhotoProcessingException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value =
          'Terjadi kesalahan tidak terduga saat memproses pas foto.';
    } finally {
      isProcessing.value = false;
      processingStatus.value = '';
    }
  }

  Future<void> _reapplyBackgroundWithCachedMask(
    File inputFile,
    SegmentationResult segmentation,
  ) async {
    isProcessing.value = true;
    errorMessage.value = null;
    savedOutputFile.value = null;
    processingStatus.value =
        'Menerapkan warna background ${selectedBackground.value.label}...';

    try {
      final result = await _photoProcessingService.reprocessWithMask(
        inputFile: inputFile,
        segmentation: segmentation,
        options: PhotoProcessingOptions(
          backgroundColor: selectedBackground.value,
        ),
      );
      processedResult.value = result;
      warnings.assignAll(result.warnings);
    } on PhotoProcessingException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Gagal memperbarui warna background.';
    } finally {
      isProcessing.value = false;
      processingStatus.value = '';
    }
  }

  Future<void> saveResultJpg() async {
    final result = processedResult.value;
    if (result == null || isSaving.value || isProcessing.value) {
      return;
    }

    isSaving.value = true;
    errorMessage.value = null;
    try {
      final file = await _photoProcessingService.exportJpg(result: result);
      savedOutputFile.value = file;
    } on PhotoProcessingException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Gagal menyimpan file JPG.';
    } finally {
      isSaving.value = false;
    }
  }

  void clearError() {
    errorMessage.value = null;
  }

  @override
  void onClose() {
    _photoProcessingService.dispose();
    super.onClose();
  }
}
