import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/planner/ui/split_weekday_row.dart';

import '../../a11y/a11y_helpers.dart';

Widget _wrap(Set<int> skipped, ValueChanged<int> onToggle) => MaterialApp(
  theme: RbTheme.light(),
  home: Scaffold(
    body: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: SplitWeekdayRow(skipped: skipped, onToggle: onToggle),
    ),
  ),
);

void main() {
  testWidgets('tujuh hari, hanya yang dilewati bercentang', (tester) async {
    await tester.pumpWidget(_wrap(<int>{7}, (_) {}));

    for (final String label in <String>[
      'Sen',
      'Sel',
      'Rab',
      'Kam',
      'Jum',
      'Sab',
      'Min',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    expect(
      find.descendant(
        of: find.byKey(const Key('split_skip_7')),
        matching: find.byType(Icon),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('split_skip_1')),
        matching: find.byType(Icon),
      ),
      findsNothing,
    );
  });

  testWidgets('ketuk memanggil onToggle dengan nomor hari ISO', (tester) async {
    final List<int> toggled = <int>[];
    await tester.pumpWidget(_wrap(<int>{}, toggled.add));

    await tester.tap(find.byKey(const Key('split_skip_3')));
    await tester.tap(find.byKey(const Key('split_skip_7')));

    expect(toggled, <int>[3, 7]);
  });

  testWidgets('label pembaca layar menyebut hari lengkap', (tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(_wrap(<int>{1}, (_) {}));

    expect(find.bySemanticsLabel('Lewati hari Senin'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('teks 200% di layar 360dp: tanpa overflow, target 48dp', (
    tester,
  ) async {
    useNarrowScreenWithLargeText(tester);
    await tester.pumpWidget(_wrap(<int>{2, 7}, (_) {}));

    await expectAccessibleTargets(tester);
  });
}
