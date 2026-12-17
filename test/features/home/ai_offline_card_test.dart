import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/home/ui/ai_offline_card.dart';

import '../../a11y/a11y_helpers.dart';

void main() {
  testWidgets('menampilkan judul dan keterangan butuh internet', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: RbTheme.light(),
        home: const Scaffold(body: Align(child: AiOfflineCard())),
      ),
    );

    expect(find.text('Bagi dengan AI'), findsOneWidget);
    expect(find.text('Bagi dengan AI butuh internet.'), findsOneWidget);
    expect(find.byType(InkWell), findsNothing);
  });

  testWidgets('teks 200%: tanpa overflow', (tester) async {
    useNarrowScreenWithLargeText(tester);
    await tester.pumpWidget(
      MaterialApp(
        theme: RbTheme.light(),
        home: const Scaffold(
          body: SingleChildScrollView(child: AiOfflineCard()),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
