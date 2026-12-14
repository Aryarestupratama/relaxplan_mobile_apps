import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/home/ui/ai_hint_card.dart';

import '../../a11y/a11y_helpers.dart';

Widget _wrap(VoidCallback onAction) {
  return MaterialApp(
    theme: RbTheme.light(),
    home: Scaffold(
      // Align: Scaffold memaksa anaknya setinggi layar; kartu harus setinggi
      // isinya agar posisi tombol terbaca.
      body: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: AiHintCard(onAction: onAction),
        ),
      ),
    ),
  );
}

void main() {
  const String message = 'Biar AI membagi progresnya per hari.';

  testWidgets('menampilkan judul, kalimat, dan memanggil aksi', (tester) async {
    int actions = 0;
    await tester.pumpWidget(_wrap(() => actions++));

    expect(find.text('Tugas menumpuk?'), findsOneWidget);
    expect(find.text(message), findsOneWidget);

    await tester.tap(find.byKey(const Key('ai_hint_button')));
    expect(actions, 1);
  });

  testWidgets('teks normal: tombol di sisi kanan teks (satu baris)', (
    tester,
  ) async {
    // Font tes (Ahem) selebar ukurannya; layar lebar agar satu baris muat.
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_wrap(() {}));

    final Offset button = tester.getTopLeft(
      find.byKey(const Key('ai_hint_button')),
    );
    final Offset body = tester.getBottomLeft(find.text(message));
    // Tombol dimulai di atas dasar kalimat dan di kanannya.
    expect(button.dy, lessThan(body.dy));
    expect(button.dx, greaterThan(tester.getTopRight(find.text(message)).dx));
  });

  testWidgets('teks 200%: tombol turun ke bawah kalimat, tanpa overflow', (
    tester,
  ) async {
    useNarrowScreenWithLargeText(tester);
    await tester.pumpWidget(_wrap(() {}));

    final Offset button = tester.getTopLeft(
      find.byKey(const Key('ai_hint_button')),
    );
    final Offset body = tester.getBottomLeft(find.text(message));
    expect(button.dy, greaterThanOrEqualTo(body.dy));
    await expectAccessibleTargets(tester);
  });
}
