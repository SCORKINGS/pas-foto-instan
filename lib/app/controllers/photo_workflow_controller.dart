import 'dart:async';

import 'package:path_provider/path_provider.dart';

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../core/constants/app_colors.dart';
import '../core/routes/app_routes.dart';
import '../data/models/passport_photo_model.dart';
import '../models/photo_processing_exception.dart';
import '../models/photo_processing_options.dart';
import '../models/processed_photo_result.dart';
import '../models/segmentation_result.dart';
import '../services/gallery_saver_service.dart';
import '../services/photo_processing_service.dart';
import 'photo_history_controller.dart';
import 'settings_controller.dart';

/// Controls the real ML Kit pas foto workflow:
/// Capture/Gallery -> ML Kit Selfie Segmentation -> Editor (cached mask) -> Export & API Sync.
class PhotoWorkflowController extends GetxController {
  PhotoWorkflowController(
    this._historyController,
    this._settingsController, {
    required this._photoProcessingService,
    GallerySaverService? gallerySaverService,
    ImagePicker? imagePicker,
  }) : _gallerySaverService =
           gallerySaverService ?? MethodChannelGallerySaverService(),
       _imagePicker = imagePicker ?? ImagePicker();

  final PhotoHistoryController _historyController;
  final SettingsController _settingsController;
  final PhotoProcessingService _photoProcessingService;
  final GallerySaverService _gallerySaverService;
  final ImagePicker _imagePicker;

  final RxnString editingPhotoId = RxnString();
  final RxnInt editingServerId = RxnInt();

  final Rx<PhotoSourceType> sourceType = PhotoSourceType.camera.obs;
  final Rxn<File> selectedInputFile = Rxn<File>();
  final Rxn<ProcessedPhotoResult> processedResult = Rxn<ProcessedPhotoResult>();

  final Rx<PassportPhotoSize> selectedSize = PassportPhotoSize.size3x4.obs;
  final Rx<PhotoBackgroundColor> selectedBackground =
      PhotoBackgroundColor.red.obs;

  final RxDouble zoomScale = 1.0.obs;
  final RxDouble brightness = 0.0.obs;
  final RxBool backgroundRemoved = true.obs;
  final RxBool showHeadGuide = true.obs;
  final RxBool compareOriginal = false.obs;

  final RxBool isProcessingMlKit = false.obs;
  final RxBool isReapplyingEdit = false.obs;
  final RxBool isSaving = false.obs;
  final RxString processingStatus = ''.obs;
  final RxnString errorMessage = RxnString();
  final RxnString errorDiagnosticDetails = RxnString();
  final RxList<String> warnings = <String>[].obs;

  final Rxn<PassportPhotoModel> generatedResult = Rxn<PassportPhotoModel>();

  SegmentationResult? _cachedSegmentation;
  String? _cachedSegmentationFilePath;
  Timer? _recompositeDebounce;
  int _recompositeRevision = 0;

  String get activeBackgroundLabel {
    if (!backgroundRemoved.value || compareOriginal.value) {
      return 'Latar Asli';
    }
    return selectedBackground.value.label;
  }

  void startNewSession({
    PassportPhotoSize? presetSize,
    PhotoBackgroundColor? presetBackground,
  }) {
    _recompositeDebounce?.cancel();
    editingPhotoId.value = null;
    editingServerId.value = null;
    generatedResult.value = null;
    selectedInputFile.value = null;
    processedResult.value = null;
    _cachedSegmentation = null;
    _cachedSegmentationFilePath = null;
    errorMessage.value = null;
    errorDiagnosticDetails.value = null;
    warnings.clear();

    selectedSize.value =
        presetSize ?? _settingsController.defaultPhotoSize.value;
    selectedBackground.value =
        presetBackground ?? _settingsController.defaultBgColor.value;
    backgroundRemoved.value = _settingsController.mlKitAutoSegment.value;
    showHeadGuide.value = _settingsController.mlKitFaceGuide.value;
    zoomScale.value = 1.0;
    brightness.value = 0.0;
    compareOriginal.value = false;
  }

  Future<void> startFromQuickPreset({
    required PassportPhotoSize size,
    required PhotoBackgroundColor background,
  }) async {
    startNewSession(presetSize: size, presetBackground: background);
    await Get.toNamed(AppRoutes.captureSource);
  }

  /// Picks a real photo via camera or gallery, runs ML Kit segmentation,
  /// caches the mask, and opens the Editor on success.
  Future<void> pickAndSegmentFromSource(PhotoSourceType source) async {
    if (isProcessingMlKit.value) return;

    errorMessage.value = null;
    sourceType.value = source;

    XFile? picked;
    try {
      picked = await _imagePicker.pickImage(
        source: source == PhotoSourceType.camera
            ? ImageSource.camera
            : ImageSource.gallery,
      );
    } on PlatformException catch (e) {
      errorMessage.value = e.message?.isNotEmpty == true
          ? 'Akses kamera/galeri gagal: ${e.message}'
          : 'Izin kamera atau galeri ditolak perangkat.';
      return;
    } catch (_) {
      errorMessage.value = 'Gagal memilih foto dari perangkat.';
      return;
    }

    if (picked == null) {
      return;
    }

    final inputFile = File(picked.path);
    await _runInitialSegmentation(inputFile, navigateToEditor: true);
  }

  Future<void> _runInitialSegmentation(
    File inputFile, {
    required bool navigateToEditor,
  }) async {
    selectedInputFile.value = inputFile;
    processedResult.value = null;
    _cachedSegmentation = null;
    _cachedSegmentationFilePath = null;
    warnings.clear();
    errorMessage.value = null;
    errorDiagnosticDetails.value = null;

    isProcessingMlKit.value = true;
    processingStatus.value =
        'Memproses segmentasi Google ML Kit & menyusun pas foto...';

    try {
      final bundle = await _photoProcessingService.processPhotoWithMask(
        inputFile: inputFile,
        options: _buildCurrentOptions(),
      );
      _cachedSegmentation = bundle.segmentation;
      _cachedSegmentationFilePath = inputFile.path;
      processedResult.value = bundle.result;
      warnings.assignAll(bundle.result.warnings);

      if (navigateToEditor) {
        await Get.toNamed(AppRoutes.photoEditor);
      }
    } on PhotoProcessingException catch (e) {
      errorMessage.value = e.message;
      errorDiagnosticDetails.value = e.diagnosticDetails;
      Get.snackbar(
        'Gagal Memproses Foto',
        e.message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.danger,
        colorText: AppColors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 14,
      );
    } catch (e, st) {
      final msg = 'Terjadi kesalahan saat segmentasi ML Kit: $e';
      errorMessage.value = msg;
      errorDiagnosticDetails.value = '$e\n$st';
      Get.snackbar(
        'Gagal Memproses Foto',
        msg,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.danger,
        colorText: AppColors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 14,
      );
    } finally {
      isProcessingMlKit.value = false;
      processingStatus.value = '';
    }
  }

  /// Opens an existing saved/server photo in Editor. If local file exists,
  /// segments it for real re-editing; otherwise downloads from server URL first.
  Future<void> loadExistingPhotoForEdit(PassportPhotoModel photo) async {
    startNewSession(
      presetSize: photo.size,
      presetBackground: photo.backgroundColor,
    );
    editingPhotoId.value = photo.id;
    editingServerId.value = photo.serverId;
    sourceType.value = photo.sourceType;
    zoomScale.value = photo.zoomScale;
    brightness.value = photo.brightness;
    backgroundRemoved.value = photo.backgroundRemoved;
    generatedResult.value = photo;

    File? editableFile;
    if (photo.imagePath != null && await File(photo.imagePath!).exists()) {
      editableFile = File(photo.imagePath!);
    } else if (photo.photoUrl != null) {
      try {
        final response = await http
            .get(Uri.parse(photo.photoUrl!))
            .timeout(const Duration(seconds: 10));
        if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
          Directory tempDir;
          try {
            tempDir = await getTemporaryDirectory();
          } catch (_) {
            tempDir = Directory.systemTemp;
          }
          final tempFile = File(
            '${tempDir.path}${Platform.pathSeparator}'
            'edit_${photo.id}_${DateTime.now().millisecondsSinceEpoch}.jpg',
          );
          await tempFile.writeAsBytes(response.bodyBytes, flush: true);
          editableFile = tempFile;
        }
      } catch (_) {}
    }

    if (editableFile == null) {
      Get.snackbar(
        'Foto Tidak Tersedia',
        'File lokal tidak ditemukan dan gagal mengunduh dari server.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.danger,
        colorText: AppColors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 14,
      );
      return;
    }

    await _runInitialSegmentation(editableFile, navigateToEditor: true);
  }

  void selectPresetSolidColor(PhotoBackgroundColor color) {
    selectedBackground.value = color;
    backgroundRemoved.value = true;
    compareOriginal.value = false;
    _scheduleRecomposite(immediate: true);
  }

  void setPhotoSize(PassportPhotoSize size) {
    if (selectedSize.value == size) return;
    selectedSize.value = size;
    _scheduleRecomposite(immediate: true);
  }

  void setZoomScale(double value) {
    zoomScale.value = value.clamp(1.0, 1.35);
    _scheduleRecomposite();
  }

  void setBrightness(double value) {
    brightness.value = value.clamp(-0.25, 0.25);
    _scheduleRecomposite();
  }

  void setBackgroundRemoved(bool value) {
    backgroundRemoved.value = value;
    _scheduleRecomposite(immediate: true);
  }

  void resetEditorAdjustments() {
    zoomScale.value = 1.0;
    brightness.value = 0.0;
    backgroundRemoved.value = true;
    compareOriginal.value = false;
    _scheduleRecomposite(immediate: true);
  }

  void _scheduleRecomposite({bool immediate = false}) {
    _recompositeDebounce?.cancel();
    if (immediate) {
      _recompositeWithCachedMask();
      return;
    }
    _recompositeDebounce = Timer(
      const Duration(milliseconds: 120),
      _recompositeWithCachedMask,
    );
  }

  Future<void> _recompositeWithCachedMask() async {
    final inputFile = selectedInputFile.value;
    final mask = _cachedSegmentation;
    if (inputFile == null ||
        mask == null ||
        _cachedSegmentationFilePath != inputFile.path) {
      return;
    }

    final revision = ++_recompositeRevision;
    isReapplyingEdit.value = true;
    errorMessage.value = null;

    try {
      final result = await _photoProcessingService.reprocessWithMask(
        inputFile: inputFile,
        segmentation: mask,
        options: _buildCurrentOptions(),
      );
      if (revision != _recompositeRevision) return;
      processedResult.value = result;
      warnings.assignAll(result.warnings);
    } on PhotoProcessingException catch (e) {
      if (revision == _recompositeRevision) {
        errorMessage.value = e.message;
      }
    } finally {
      if (revision == _recompositeRevision) {
        isReapplyingEdit.value = false;
      }
    }
  }

  Future<void> generatePreviewResult() async {
    if (selectedInputFile.value == null) {
      Get.snackbar(
        'Belum Ada Foto',
        'Pilih atau ambil foto terlebih dahulu.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.danger,
        colorText: AppColors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 14,
      );
      return;
    }

    _recompositeDebounce?.cancel();
    if (_cachedSegmentation != null) {
      await _recompositeWithCachedMask();
    }

    final processed = processedResult.value;
    if (processed == null) {
      Get.snackbar(
        'Hasil Belum Siap',
        'Tunggu proses segmentasi selesai sebelum melanjutkan.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.danger,
        colorText: AppColors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 14,
      );
      return;
    }

    generatedResult.value = PassportPhotoModel(
      id:
          editingPhotoId.value ??
          'pho-${DateTime.now().millisecondsSinceEpoch}',
      serverId: editingServerId.value,
      backgroundColor: selectedBackground.value,
      size: selectedSize.value,
      sourceType: sourceType.value,
      createdAt: DateTime.now(),
      brightness: brightness.value,
      zoomScale: zoomScale.value,
      backgroundRemoved: backgroundRemoved.value,
      imagePath: processed.outputFile.path,
      fileName: processed.fileName,
      width: processed.width,
      height: processed.height,
      fileSizeBytes: processed.fileSizeBytes,
      notes:
          '${selectedSize.value.label} (${processed.width}x${processed.height} px) • $activeBackgroundLabel',
    );

    await Get.toNamed(AppRoutes.photoResult);
  }

  /// Exports final JPG to app storage, public Android Gallery ("Pas Foto"),
  /// and uploads/updates via REST API.
  Future<
    ({
      bool savedLocally,
      bool savedToGallery,
      String? galleryPath,
      bool syncedToServer,
    })
  >
  saveResultToHistory() async {
    final processed = processedResult.value;
    final photo = generatedResult.value;
    if (processed == null || photo == null || isSaving.value) {
      return (
        savedLocally: false,
        savedToGallery: false,
        galleryPath: null,
        syncedToServer: false,
      );
    }

    isSaving.value = true;
    try {
      final exportedFile = await _photoProcessingService.exportJpg(
        result: processed,
      );
      final galleryResult = await _gallerySaverService.saveJpgToGallery(
        exportedFile,
        albumName: 'Pas Foto',
      );
      final updatedModel = photo.copyWith(
        imagePath: exportedFile.path,
        fileName: exportedFile.uri.pathSegments.last,
        width: processed.width,
        height: processed.height,
        fileSizeBytes: processed.fileSizeBytes,
      );

      final outcome = await _historyController.savePhoto(
        updatedModel,
        jpgFile: exportedFile,
        uploadToServer: _settingsController.autoCloudSync.value,
      );

      generatedResult.value = outcome.saved;
      editingPhotoId.value = outcome.saved.id;
      editingServerId.value = outcome.saved.serverId;

      final galleryText = galleryResult.success
          ? 'Tersimpan di Galeri (${galleryResult.displayPath ?? 'Pictures/Pas Foto'}).'
          : (galleryResult.errorMessage ??
                'Tersimpan lokal di penyimpanan aplikasi.');

      Get.snackbar(
        galleryResult.success
            ? (outcome.syncedToServer
                  ? 'Tersimpan di Galeri & Server'
                  : 'Tersimpan di Galeri HP')
            : (outcome.syncedToServer
                  ? 'Tersimpan & Terunggah ke Server'
                  : 'Tersimpan di Perangkat'),
        outcome.syncedToServer
            ? '$galleryText Juga terunggah ke server API.'
            : (outcome.syncWarning != null
                  ? '$galleryText ${outcome.syncWarning}'
                  : galleryText),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.ink,
        colorText: AppColors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 14,
      );

      return (
        savedLocally: true,
        savedToGallery: galleryResult.success,
        galleryPath: galleryResult.displayPath,
        syncedToServer: outcome.syncedToServer,
      );
    } on PhotoProcessingException catch (e) {
      Get.snackbar(
        'Gagal Menyimpan JPG',
        e.message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.danger,
        colorText: AppColors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 14,
      );
      return (
        savedLocally: false,
        savedToGallery: false,
        galleryPath: null,
        syncedToServer: false,
      );
    } finally {
      isSaving.value = false;
    }
  }

  PhotoProcessingOptions _buildCurrentOptions() {
    final size = selectedSize.value;
    return PhotoProcessingOptions(
      backgroundColor: selectedBackground.value.engineOption,
      jpgQuality: _settingsController.jpgQuality.value,
      removeBackground: backgroundRemoved.value,
      targetWidth: size.targetWidth,
      targetHeight: size.targetHeight,
      zoomScale: zoomScale.value,
      brightness: brightness.value,
    );
  }

  @override
  void onClose() {
    _recompositeDebounce?.cancel();
    _photoProcessingService.dispose();
    super.onClose();
  }
}
