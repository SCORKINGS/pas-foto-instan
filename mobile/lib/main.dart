import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/bindings/photo_processing_binding.dart';
import 'app/views/photo_test_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PasFotoInstanApp());
}

class PasFotoInstanApp extends StatelessWidget {
  const PasFotoInstanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Pas Foto Instan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0B4EA2),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      initialBinding: PhotoProcessingBinding(),
      home: const PhotoTestView(),
    );
  }
}
