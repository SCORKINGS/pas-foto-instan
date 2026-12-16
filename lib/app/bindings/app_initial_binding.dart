import 'package:get/get.dart';

import '../controllers/navigation_controller.dart';
import '../controllers/photo_history_controller.dart';
import '../controllers/photo_workflow_controller.dart';
import '../controllers/settings_controller.dart';
import '../data/services/api_sync_service.dart';
import '../services/gallery_saver_service.dart';
import '../services/photo_processing_service.dart';
import '../services/selfie_segmentation_service.dart';

/// Dependency injection binding wiring ML Kit, PhotoProcessingService,
/// HTTP REST API client, and GetX controllers.
class AppInitialBinding extends Bindings {
  @override
  void dependencies() {
    final apiSyncService = Get.put<ApiSyncService>(
      HttpApiSyncService(),
      permanent: true,
    );
    final segmentationService = Get.put<SelfieSegmentationService>(
      MlKitSelfieSegmentationService(),
      permanent: true,
    );
    final photoProcessingService = Get.put<PhotoProcessingService>(
      DefaultPhotoProcessingService(segmentationService: segmentationService),
      permanent: true,
    );
    final gallerySaverService = Get.put<GallerySaverService>(
      MethodChannelGallerySaverService(),
      permanent: true,
    );

    final settingsController = Get.put(
      SettingsController(apiSyncService: apiSyncService),
      permanent: true,
    );
    final historyController = Get.put(
      PhotoHistoryController(
        apiSyncService: apiSyncService,
        waitForSettingsReady: () => settingsController.settingsLoaded,
      ),
      permanent: true,
    );
    Get.put(NavigationController(), permanent: true);
    Get.put(
      PhotoWorkflowController(
        historyController,
        settingsController,
        photoProcessingService: photoProcessingService,
        gallerySaverService: gallerySaverService,
      ),
      permanent: true,
    );
  }
}
