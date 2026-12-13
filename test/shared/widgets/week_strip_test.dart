import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/shared/widgets/week_strip.dart';

import '../../a11y/a11y_helpers.dart';

List<WeekStripDay> _days({int selected = 1, int today = 0}) {
  const List<String> labels = <String>[
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];
  return <WeekStripDay>[
    for (int i = 0; i < 7; i++)
      WeekStripDay(
        weekdayLabel: labels[i],
        dayNumber: '${7 + i}',
        taskCount: i,
        isToday: i == today,
        isSelected: i == selected,
        semanticsLabel: 'Hari ${7 + i}, $i tugas',
      ),
  ];
}

Widget _wrap(List<WeekStripDay> days, ValueChanged<int> onSelected) {
  return MaterialApp(
    theme: RbTheme.light(),
    home: Scaffold(
      body: WeekStrip(days: days, onSelected: onSelected),
    ),
  );
}

void main() {
  testWidgets('menampilkan tujuh hari dengan nama dan angka', (tester) async {
    await tester.pumpWidget(_wrap(_days(), (_) {}));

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
    expect(find.text('7'), findsOneWidget);
    expect(find.text('13'), findsOneWidget);
  });

  testWidgets('mengetuk sebuah hari memberi indeksnya', (tester) async {
    final List<int> taps = <int>[];
    await tester.pumpWidget(_wrap(_days(), taps.add));

    await tester.tap(find.byKey(const Key('week_day_4')));
    await tester.pump();
    expect(taps, <int>[4]);
  });

  testWidgets('titik penanda paling banyak tiga', (tester) async {
    await tester.pumpWidget(_wrap(_days(), (_) {}));

    int dotsIn(int index) {
      final Finder cell = find.byKey(Key('week_day_$index'));
      return find
          .descendant(
            of: cell,
            matching: find.byWidgetPredicate(
              (Widget w) =>
                  w is Container &&
                  w.decoration is BoxDecoration &&
                  (w.decoration as BoxDecoration).shape == BoxShape.circle,
            ),
          )
          .evaluate()
          .length;
    }

    expect(dotsIn(0), 0);
    expect(dotsIn(2), 2);
    expect(dotsIn(6), 3);
  });

  testWidgets('label pembaca layar memuat tanggal dan jumlah tugas', (
    tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(_wrap(_days(selected: 1), (_) {}));

    expect(
      tester.getSemantics(find.byKey(const Key('week_day_1'))).label,
      'Hari 8, 1 tugas',
    );
    handle.dispose();
  });

  testWidgets('target sentuh 48dp dan utuh pada teks 200%', (tester) async {
    useNarrowScreenWithLargeText(tester);
    await tester.pumpWidget(_wrap(_days(), (_) {}));
    await tester.pumpAndSettle();

    await expectAccessibleTargets(tester);
  });
}
