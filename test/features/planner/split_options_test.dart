import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/planner/data/study_period.dart';
import 'package:relaxplan/features/planner/ui/split_options.dart';

Widget _wrap(Widget child) => MaterialApp(
  theme: RbTheme.light(),
  home: Scaffold(
    body: Padding(padding: const EdgeInsets.all(16), child: child),
  ),
);

void main() {
  group('SplitPeriodGrid', () {
    testWidgets('empat pilihan; hanya yang terpilih bertanda terpilih', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          SplitPeriodGrid(
            selected: StudyPeriod.morning,
            onChanged: (StudyPeriod? _) {},
          ),
        ),
      );
      for (final String label in <String>['Pagi', 'Siang', 'Sore', 'Malam']) {
        expect(find.text(label), findsOneWidget);
      }
      final SemanticsHandle handle = tester.ensureSemantics();
      expect(
        tester.getSemantics(find.byKey(const Key('split_period_morning'))),
        containsSemantics(isSelected: true, hasSelectedState: true),
      );
      expect(
        tester.getSemantics(find.byKey(const Key('split_period_noon'))),
        containsSemantics(isSelected: false, hasSelectedState: true),
      );
      handle.dispose();
    });

    testWidgets('ketuk: memilih; ketuk yang terpilih: melepas', (
      tester,
    ) async {
      final List<StudyPeriod?> changes = <StudyPeriod?>[];
      await tester.pumpWidget(
        _wrap(
          SplitPeriodGrid(
            selected: StudyPeriod.morning,
            onChanged: changes.add,
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('split_period_noon')));
      await tester.tap(find.byKey(const Key('split_period_morning')));
      expect(changes, <StudyPeriod?>[StudyPeriod.noon, null]);
    });

    testWidgets('teks sistem 200%: tidak meluap', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _wrap(
            SplitPeriodGrid(selected: null, onChanged: (StudyPeriod? _) {}),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('SplitReminderList', () {
    testWidgets('tiga pilihan berteks sama dengan mockup 13', (tester) async {
      await tester.pumpWidget(
        _wrap(
          SplitReminderList(selected: const <int>{30}, onChanged: (_) {}),
        ),
      );
      expect(find.text('30 menit sebelum'), findsOneWidget);
      expect(find.text('1 jam sebelum'), findsOneWidget);
      expect(find.text('1 hari sebelum'), findsOneWidget);
    });

    testWidgets('ketuk: satu pilihan; ketuk yang terpilih: kosong', (
      tester,
    ) async {
      final List<Set<int>> changes = <Set<int>>[];
      await tester.pumpWidget(
        _wrap(
          SplitReminderList(selected: const <int>{30}, onChanged: changes.add),
        ),
      );
      await tester.tap(find.byKey(const Key('split_remind_1440')));
      await tester.tap(find.byKey(const Key('split_remind_30')));
      expect(changes, <Set<int>>[
        <int>{1440},
        <int>{},
      ]);
    });
  });
}
