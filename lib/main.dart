import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/bindings/app_initial_binding.dart';
import 'app/core/routes/app_pages.dart';
import 'app/core/routes/app_routes.dart';
import 'app/core/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PasFotoInstanApp());
}

/// Root GetMaterialApp widget for Pas Foto Instan.
class PasFotoInstanApp extends StatelessWidget {
  const PasFotoInstanApp({super.key, this.initialBinding});

  final Bindings? initialBinding;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Pas Foto Instan',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialBinding: initialBinding ?? AppInitialBinding(),
      initialRoute: AppRoutes.mainShell,
      getPages: AppPages.pages,
      defaultTransition: Transition.cupertino,
    );
  }
}
