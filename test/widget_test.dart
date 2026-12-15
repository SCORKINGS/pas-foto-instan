import 'package:flutter/material.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  tearDown(() {
    Get.reset();
  });

  testWidgets('Home, History, and Profile tabs render and navigate cleanly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const PasFotoInstanApp());
    await tester.pumpAndSettle();

    expect(find.text('Pas Foto Instan'), findsOneWidget);
    expect(find.text('Buat Pas Foto'), findsOneWidget);
    expect(find.text('Template Cepat'), findsOneWidget);

    // Navigate to History tab via bottom navigation icon
    await tester.tap(find.byIcon(Icons.photo_library_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat Foto'), findsOneWidget);

    // Navigate to Profile tab via bottom navigation icon
    await tester.tap(find.byIcon(Icons.person_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Profil & Preferensi'), findsOneWidget);
  });

  testWidgets(
      'Self-service workflow: Capture -> Editor -> Background Picker -> Result & Save',
      (WidgetTester tester) async {
    await tester.pumpWidget(const PasFotoInstanApp());
    await tester.pumpAndSettle();

    // Home -> Camera/Gallery
    await tester.tap(find.text('Buat Pas Foto'));
    await tester.pumpAndSettle();
    expect(find.text('Ambil atau Pilih Foto'), findsOneWidget);

    // Camera -> Editor
    await tester.ensureVisible(find.text('Ambil Selfie dengan Kamera'));
    await tester.tap(find.text('Ambil Selfie dengan Kamera'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.text('Editor Pas Foto'), findsOneWidget);

    // Open full Background Picker and select custom image background
    await tester.ensureVisible(find.text('Semua'));
    await tester.tap(find.text('Semua'));
    await tester.pumpAndSettle();

    expect(find.text('Pilih Latar Belakang'), findsOneWidget);
    await tester.tap(find.text('Gambar Kustom'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Aurora Ungu'));
    await tester.tap(find.text('Aurora Ungu'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Terapkan Latar Belakang'));
    await tester.pumpAndSettle();

    expect(find.text('Aurora Ungu'), findsOneWidget);

    // Continue to Result & Save
    await tester.tap(find.text('Lanjut ke Hasil & Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Hasil & Simpan'), findsOneWidget);
    expect(find.text('Simpan Foto'), findsOneWidget);
  });
}
