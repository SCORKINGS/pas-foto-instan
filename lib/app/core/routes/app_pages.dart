import 'package:get/get.dart';

import '../../views/history/photo_history_view.dart';
import '../../views/home/home_view.dart';
import '../../views/main_shell_view.dart';
import '../../views/photo/background_picker_view.dart';
import '../../views/photo/capture_source_view.dart';
import '../../views/photo/photo_editor_view.dart';
import '../../views/photo/photo_result_view.dart';
import '../../views/profile/profile_view.dart';
import 'app_routes.dart';

/// GetX route bindings and page declarations for Pas Foto Instan.
class AppPages {
  AppPages._();

  static final List<GetPage<dynamic>> pages = [
    GetPage(name: AppRoutes.mainShell, page: () => const MainShellView()),
    GetPage(name: AppRoutes.home, page: () => const HomeView()),
    GetPage(
      name: AppRoutes.captureSource,
      page: () => const CaptureSourceView(),
    ),
    GetPage(name: AppRoutes.photoEditor, page: () => const PhotoEditorView()),
    GetPage(
      name: AppRoutes.backgroundPicker,
      page: () => const BackgroundPickerView(),
    ),
    GetPage(name: AppRoutes.photoResult, page: () => const PhotoResultView()),
    GetPage(name: AppRoutes.photoHistory, page: () => const PhotoHistoryView()),
    GetPage(name: AppRoutes.profile, page: () => const ProfileView()),
  ];
}
