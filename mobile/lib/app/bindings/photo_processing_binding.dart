import 'package:get/get.dart';

import '../controllers/photo_processing_controller.dart';
import '../services/photo_processing_service.dart';
import '../services/selfie_segmentation_service.dart';

/// Wires ML Kit segmentation, photo processing engine, and controller via GetX.
class PhotoProcessingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SelfieSegmentationService>(
      () => MlKitSelfieSegmentationService(),
    );
    Get.lazyPut<PhotoProcessingService>(
      () => DefaultPhotoProcessingService(
        segmentationService: Get.find<SelfieSegmentationService>(),
      ),
    );
    Get.lazyPut<PhotoProcessingController>(
      () => PhotoProcessingController(
        photoProcessingService: Get.find<PhotoProcessingService>(),
      ),
    );
  }
}
