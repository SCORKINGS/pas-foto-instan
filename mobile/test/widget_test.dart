import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:pas_foto_instan/main.dart';

void main() {
  tearDown(Get.reset);

  testWidgets('Developer preview renders empty state and action controls', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const PasFotoInstanApp());
    await tester.pumpAndSettle();

    expect(find.text('Pas Foto Instan: Lab Segmentasi'), findsOneWidget);
    expect(find.text('Belum ada foto yang dipilih.'), findsOneWidget);
    expect(find.text('Pilih Galeri'), findsOneWidget);
    expect(find.text('Ambil Kamera'), findsOneWidget);
    expect(find.text('Merah'), findsOneWidget);
    expect(find.text('Biru'), findsOneWidget);
    expect(find.text('Putih'), findsOneWidget);
    expect(find.text('Proses Foto'), findsOneWidget);
    expect(find.text('Simpan Hasil JPG'), findsOneWidget);
  });
}
