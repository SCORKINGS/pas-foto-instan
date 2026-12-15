import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app/controllers/navigation_controller.dart';
import 'app/controllers/photo_history_controller.dart';
import 'app/controllers/photo_workflow_controller.dart';
import 'app/controllers/settings_controller.dart';
import 'app/core/routes/app_pages.dart';
import 'app/core/routes/app_routes.dart';
import 'app/core/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PasFotoInstanApp());
}

/// Dependency injection binding for core self-service MVC GetX controllers.
class AppInitialBinding extends Bindings {
  @override
  void dependencies() {
    final settingsController = Get.put(SettingsController(), permanent: true);
    final historyController =
        Get.put(PhotoHistoryController(), permanent: true);
    Get.put(NavigationController(), permanent: true);
    Get.put(
      PhotoWorkflowController(
        historyController,
        settingsController,
      ),
      permanent: true,
    );
  }
}

/// Root GetMaterialApp widget for Pas Foto Instan.
class PasFotoInstanApp extends StatelessWidget {
  const PasFotoInstanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Pas Foto Instan',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialBinding: AppInitialBinding(),
      initialRoute: AppRoutes.mainShell,
      getPages: AppPages.pages,
      defaultTransition: Transition.cupertino,
    );
  }
}
