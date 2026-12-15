import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../core/constants/app_colors.dart';
import '../core/routes/app_routes.dart';
import '../data/models/passport_photo_model.dart';
import '../data/services/ml_kit_photo_service.dart';
import 'photo_history_controller.dart';
import 'settings_controller.dart';

/// Controls the self-service passport photo editing workflow:
/// Capture/Gallery -> ML Kit Auto Cutout -> Photo Editor -> Background Picker -> Result & Save.
class PhotoWorkflowController extends GetxController {
  PhotoWorkflowController(
    this._historyController,
    this._settingsController, {
    MlKitPhotoService? mlKitService,
  }) : _mlKitService = mlKitService ?? MockMlKitPhotoService();

  final PhotoHistoryController _historyController;
  final SettingsController _settingsController;
  final MlKitPhotoService _mlKitService;

  final RxnString editingPhotoId = RxnString();

  final Rx<PhotoSourceType> sourceType = PhotoSourceType.camera.obs;
  final RxInt portraitPresetIndex = 0.obs;

  final Rx<PassportPhotoSize> selectedSize = PassportPhotoSize.size3x4.obs;
  final Rx<PhotoBackgroundMode> backgroundMode =
      PhotoBackgroundMode.solidColor.obs;
  final Rx<PhotoBackgroundColor> selectedBackground =
      PhotoBackgroundColor.white.obs;
  final Rxn<Color> customSolidColor = Rxn<Color>();
  final Rx<CustomBackgroundImage> selectedCustomImage =
      CustomBackgroundImage.studioLight.obs;

  final RxDouble zoomScale = 1.0.obs;
  final RxDouble brightness = 0.0.obs;
  final RxDouble edgeSoftness = 0.25.obs;
  final RxBool autoCentered = true.obs;
  final RxBool backgroundRemoved = true.obs;
  final RxBool showHeadGuide = true.obs;
  final RxBool compareOriginal = false.obs;

  final RxBool isProcessingMlKit = false.obs;
  final RxBool isSaving = false.obs;
  final Rxn<MlKitPhotoAnalysisResult> lastAnalysis =
      Rxn<MlKitPhotoAnalysisResult>();
  final Rxn<PassportPhotoModel> generatedResult = Rxn<PassportPhotoModel>();

  /// Effective solid color shown in editor & result when [backgroundMode] is solidColor.
  Color get effectiveSolidColor =>
      customSolidColor.value ?? selectedBackground.value.color;

  /// Human-readable active background name.
  String get activeBackgroundLabel {
    if (!backgroundRemoved.value || compareOriginal.value) {
      return 'Latar Asli';
    }
    if (backgroundMode.value == PhotoBackgroundMode.customImage) {
      return selectedCustomImage.value.label;
    }
    if (customSolidColor.value != null) {
      final argb = customSolidColor.value!.toARGB32();
      if (argb == AppColors.photoWhite.toARGB32()) return 'Putih';
      if (argb == AppColors.photoBlue.toARGB32()) return 'Biru';
      if (argb == AppColors.photoRed.toARGB32()) return 'Merah';
      return 'Warna Kustom';
    }
    return selectedBackground.value.label;
  }

  /// Starts a fresh self-service photo editing session using user preferences.
  void startNewSession() {
    editingPhotoId.value = null;
    generatedResult.value = null;
    selectedSize.value = _settingsController.defaultPhotoSize.value;
    backgroundMode.value = _settingsController.defaultBgMode.value;
    selectedBackground.value = _settingsController.defaultBgColor.value;
    customSolidColor.value = null;
    selectedCustomImage.value = _settingsController.defaultCustomImage.value;
    autoCentered.value = _settingsController.mlKitFaceGuide.value;
    backgroundRemoved.value = _settingsController.mlKitAutoSegment.value;
    zoomScale.value = 1.0;
    brightness.value = 0.0;
    edgeSoftness.value = 0.25;
    showHeadGuide.value = true;
    compareOriginal.value = false;
    lastAnalysis.value = null;
  }

  /// Launches editor immediately from a Home quick preset.
  Future<void> startFromQuickPreset({
    required PassportPhotoSize size,
    required PhotoBackgroundMode mode,
    PhotoBackgroundColor solidColor = PhotoBackgroundColor.white,
    CustomBackgroundImage customImage = CustomBackgroundImage.studioLight,
    int presetIndex = 0,
  }) async {
    startNewSession();
    selectedSize.value = size;
    backgroundMode.value = mode;
    selectedBackground.value = solidColor;
    selectedCustomImage.value = customImage;
    portraitPresetIndex.value = presetIndex;

    lastAnalysis.value = const MlKitPhotoAnalysisResult(
      faceDetected: true,
      isCentered: true,
      isLightingAdequate: true,
      backgroundSegmented: true,
      confidenceScore: 0.97,
      summaryMessage: 'Latar dihapus otomatis oleh ML Kit.',
    );
    Get.toNamed(AppRoutes.photoEditor);
  }

  /// Opens an existing saved photo from History inside the Photo Editor.
  void loadExistingPhotoForEdit(PassportPhotoModel photo) {
    editingPhotoId.value = photo.id;
    sourceType.value = photo.sourceType;
    portraitPresetIndex.value = photo.portraitPresetIndex;
    selectedSize.value = photo.size;
    backgroundMode.value = photo.backgroundMode;
    selectedBackground.value = photo.backgroundColor;
    customSolidColor.value =
        photo.customColorHex != null ? Color(photo.customColorHex!) : null;
    selectedCustomImage.value =
        photo.customBackgroundImage ?? CustomBackgroundImage.studioLight;
    zoomScale.value = photo.zoomScale;
    brightness.value = photo.brightness;
    edgeSoftness.value = photo.edgeSoftness;
    autoCentered.value = photo.autoCentered;
    backgroundRemoved.value = photo.backgroundRemoved;
    compareOriginal.value = false;
    generatedResult.value = photo;
    lastAnalysis.value = const MlKitPhotoAnalysisResult(
      faceDetected: true,
      isCentered: true,
      isLightingAdequate: true,
      backgroundSegmented: true,
      confidenceScore: 0.98,
      summaryMessage: 'Siap diedit ulang.',
    );
  }

  Future<void> proceedToEditor({
    required PhotoSourceType source,
    required int presetIndex,
  }) async {
    sourceType.value = source;
    portraitPresetIndex.value = presetIndex;
    isProcessingMlKit.value = true;

    try {
      final result = await _mlKitService.analyzeAndSegment(
        sourceType: source,
        portraitPresetIndex: presetIndex,
      );
      lastAnalysis.value = result;
      Get.toNamed(AppRoutes.photoEditor);
    } finally {
      isProcessingMlKit.value = false;
    }
  }

  void selectPresetSolidColor(PhotoBackgroundColor color) {
    backgroundMode.value = PhotoBackgroundMode.solidColor;
    selectedBackground.value = color;
    customSolidColor.value = null;
    backgroundRemoved.value = true;
    compareOriginal.value = false;
  }

  void selectCustomSolidColor(Color color) {
    backgroundMode.value = PhotoBackgroundMode.solidColor;
    customSolidColor.value = color;
    backgroundRemoved.value = true;
    compareOriginal.value = false;
  }

  void selectCustomBackgroundImage(CustomBackgroundImage template) {
    backgroundMode.value = PhotoBackgroundMode.customImage;
    selectedCustomImage.value = template;
    backgroundRemoved.value = true;
    compareOriginal.value = false;
  }

  void setPhotoSize(PassportPhotoSize size) {
    selectedSize.value = size;
  }

  void setZoomScale(double value) {
    zoomScale.value = value.clamp(0.85, 1.35);
  }

  void setBrightness(double value) {
    brightness.value = value.clamp(-0.25, 0.25);
  }

  void setEdgeSoftness(double value) {
    edgeSoftness.value = value.clamp(0.0, 1.0);
  }

  void resetEditorAdjustments() {
    zoomScale.value = 1.0;
    brightness.value = 0.0;
    edgeSoftness.value = 0.25;
    autoCentered.value = true;
    backgroundRemoved.value = true;
    compareOriginal.value = false;
  }

  void generatePreviewResult() {
    generatedResult.value = PassportPhotoModel(
      id: editingPhotoId.value ?? 'pho-${DateTime.now().millisecondsSinceEpoch}',
      applicantId: 'self-user',
      backgroundColor: selectedBackground.value,
      size: selectedSize.value,
      sourceType: sourceType.value,
      portraitPresetIndex: portraitPresetIndex.value,
      createdAt: DateTime.now(),
      brightness: brightness.value,
      zoomScale: zoomScale.value,
      autoCentered: autoCentered.value,
      backgroundRemoved: backgroundRemoved.value,
      backgroundMode: backgroundMode.value,
      customColorHex: customSolidColor.value?.toARGB32(),
      customBackgroundImage:
          backgroundMode.value == PhotoBackgroundMode.customImage
              ? selectedCustomImage.value
              : null,
      edgeSoftness: edgeSoftness.value,
      notes: 'Ukuran ${selectedSize.value.label} • $activeBackgroundLabel',
    );

    Get.toNamed(AppRoutes.photoResult);
  }

  Future<void> saveResultToHistory() async {
    final photo = generatedResult.value;
    if (photo == null) return;

    isSaving.value = true;
    try {
      await _historyController.savePhoto(photo);
      editingPhotoId.value = photo.id;
      Get.snackbar(
        'Pas Foto Tersimpan',
        'Disimpan ke perangkat & riwayat (${photo.size.label} • $activeBackgroundLabel).',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.ink,
        colorText: AppColors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 14,
      );
    } finally {
      isSaving.value = false;
    }
  }
}
