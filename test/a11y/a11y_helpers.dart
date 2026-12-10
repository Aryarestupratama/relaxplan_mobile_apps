import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Layar sempit (360 dp) dan tinggi, dengan teks sistem diperbesar ke
/// [textScale] (bawaan 200%, NFR-P03). Tinggi dibuat besar agar seluruh isi
/// daftar malas (ListView) terbangun dan ikut diperiksa.
void useNarrowScreenWithLargeText(WidgetTester tester, {double textScale = 2}) {
  tester.view.physicalSize = const Size(360, 2600);
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  // Cetak galat layout seketika (selagi pohon widget hidup) agar laporan
  // overflow menyebut widget penyebabnya, bukan "DISPOSED".
  final void Function(FlutterErrorDetails)? previousHandler =
      FlutterError.onError;
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.dumpErrorToConsole(details);
    previousHandler?.call(details);
  };
  addTearDown(() {
    FlutterError.onError = previousHandler;
    tester.view.reset();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
}

/// Memeriksa semua kontrol yang tampil: target sentuh >= 48 x 48 dp dan
/// setiap kontrol berlabel (RULE-P055). Pelanggaran `RenderFlex overflow`
/// pada skala besar menggagalkan tes dengan sendirinya.
Future<void> expectAccessibleTargets(WidgetTester tester) async {
  final SemanticsHandle handle = tester.ensureSemantics();
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  handle.dispose();
}
