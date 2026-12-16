import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:pas_foto_instan/app/controllers/navigation_controller.dart';
import 'package:pas_foto_instan/app/controllers/photo_history_controller.dart';
import 'package:pas_foto_instan/app/controllers/photo_workflow_controller.dart';
import 'package:pas_foto_instan/app/controllers/settings_controller.dart';
import 'package:pas_foto_instan/app/data/models/passport_photo_model.dart';
import 'package:pas_foto_instan/app/data/services/api_sync_service.dart';
import 'package:pas_foto_instan/app/models/photo_processing_options.dart';
import 'package:pas_foto_instan/app/models/processed_photo_result.dart';
import 'package:pas_foto_instan/app/models/segmentation_result.dart';
import 'package:pas_foto_instan/app/services/photo_processing_service.dart';
import 'package:pas_foto_instan/main.dart';

class _TestApiSyncService implements ApiSyncService {
  @override
  String baseUrl = 'http://10.0.2.2:3000';

  @override
  void updateBaseUrl(String newUrl) => baseUrl = newUrl;

  @override
  Future<bool> checkHealth() async => true;

  @override
  Future<void> deletePhoto(int id) async {}

  @override
  Future<List<PassportPhotoModel>> fetchPhotos() async => const [];

  @override
  Future<PassportPhotoModel> getPhotoDetail(int id) =>
      throw UnimplementedError();

  @override
  Future<PassportPhotoModel> updatePassportPhoto({
    required int id,
    required PassportPhotoModel photo,
    File? jpgFile,
  }) => throw UnimplementedError();

  @override
  Future<PassportPhotoModel> uploadPassportPhoto({
    required PassportPhotoModel photo,
    required File jpgFile,
  }) => throw UnimplementedError();
}

class _TestPhotoProcessingService implements PhotoProcessingService {
  @override
  Future<void> dispose() async {}

  @override
  Future<File> exportJpg({
    required ProcessedPhotoResult result,
    String? customDirectoryPath,
  }) => throw UnimplementedError();

  @override
  Future<ProcessedPhotoResult> processPhoto({
    required File inputFile,
    required PhotoProcessingOptions options,
  }) => throw UnimplementedError();

  @override
  Future<PhotoProcessingBundle> processPhotoWithMask({
    required File inputFile,
    required PhotoProcessingOptions options,
  }) => throw UnimplementedError();

  @override
  Future<ProcessedPhotoResult> reprocessWithMask({
    required File inputFile,
    required SegmentationResult segmentation,
    required PhotoProcessingOptions options,
  }) => throw UnimplementedError();
}

class _TestBinding extends Bindings {
  @override
  void dependencies() {
    final api = Get.put<ApiSyncService>(_TestApiSyncService(), permanent: true);
    final photoService = Get.put<PhotoProcessingService>(
      _TestPhotoProcessingService(),
      permanent: true,
    );
    final settings = Get.put(
      SettingsController(apiSyncService: api, enablePersistence: false),
      permanent: true,
    );
    final history = Get.put(
      PhotoHistoryController(apiSyncService: api, autoLoadOnInit: false),
      permanent: true,
    );
    Get.put(NavigationController(), permanent: true);
    Get.put(
      PhotoWorkflowController(
        history,
        settings,
        photoProcessingService: photoService,
      ),
      permanent: true,
    );
  }
}

void main() {
  tearDown(Get.reset);

  testWidgets('Home, History, Profile tabs and Capture screen render cleanly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(PasFotoInstanApp(initialBinding: _TestBinding()));
    await tester.pumpAndSettle();

    expect(find.text('Pas Foto Instan'), findsOneWidget);
    expect(find.text('Buat Pas Foto'), findsOneWidget);
    expect(find.text('Template Cepat'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.photo_library_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat Foto'), findsOneWidget);
    expect(find.text('Belum Ada Foto di Riwayat'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.person_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Profil & Preferensi'), findsOneWidget);
    expect(find.text('Test Koneksi API'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.auto_awesome_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buat Pas Foto'));
    await tester.pumpAndSettle();

    expect(find.text('Ambil atau Pilih Foto'), findsOneWidget);
    expect(find.text('Ambil Foto dengan Kamera'), findsOneWidget);
    expect(find.text('Pilih Foto dari Galeri'), findsOneWidget);
  });
}
