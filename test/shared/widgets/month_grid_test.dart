import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/shared/widgets/month_grid.dart';

import '../../a11y/a11y_helpers.dart';

const List<String> _labels = <String>[
  'Sen',
  'Sel',
  'Rab',
  'Kam',
  'Jum',
  'Sab',
  'Min',
];

MonthGridDay _day(
  int number, {
  int count = 0,
  bool today = false,
  bool selected = false,
  bool conflict = false,
}) {
  return MonthGridDay(
    dayNumber: '$number',
    taskCount: count,
    isToday: today,
    isSelected: selected,
    hasConflict: conflict,
    semanticsLabel: 'Hari $number, $count tugas',
  );
}

/// Dua minggu; sel pertama minggu pertama kosong (pengisi bulan lain).
List<List<MonthGridDay?>> _weeks() => <List<MonthGridDay?>>[
  <MonthGridDay?>[
    null,
    _day(1, count: 1),
    _day(2, count: 5, conflict: true),
    _day(3),
    _day(4),
    _day(5),
    _day(6),
  ],
  <MonthGridDay?>[
    _day(7, today: true, selected: true),
    _day(8),
    _day(9),
    _day(10),
    _day(11),
    _day(12),
    _day(13),
  ],
];

Widget _wrap(
  void Function(int, int) onSelected, {
  List<List<MonthGridDay?>>? weeks,
}) {
  return MaterialApp(
    theme: RbTheme.light(),
    home: Scaffold(
      body: SingleChildScrollView(
        child: MonthGrid(
          weekdayLabels: _labels,
          weeks: weeks ?? _weeks(),
          onSelected: onSelected,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('menampilkan nama hari dan angka tanggal', (tester) async {
    await tester.pumpWidget(_wrap((_, _) {}));

    for (final String label in _labels) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('1'), findsOneWidget);
    expect(find.text('13'), findsOneWidget);
    // Sel pengisi tidak punya angka.
    expect(find.text('0'), findsNothing);
  });

  testWidgets('mengetuk sel memberi indeks minggu dan hari', (tester) async {
    final List<String> taps = <String>[];
    await tester.pumpWidget(_wrap((w, d) => taps.add('$w:$d')));

    await tester.tap(find.byKey(const Key('month_day_1_3')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('month_day_0_2')));
    await tester.pump();
    expect(taps, <String>['1:3', '0:2']);
  });

  testWidgets('sel bulan lain tampil abu-abu tanpa penanda dan tanpa tap', (
    tester,
  ) async {
    final List<String> taps = <String>[];
    await tester.pumpWidget(
      _wrap(
        (w, d) => taps.add('$w:$d'),
        weeks: <List<MonthGridDay?>>[
          <MonthGridDay?>[
            const MonthGridDay(
              dayNumber: '30',
              taskCount: 0,
              isToday: false,
              isSelected: false,
              hasConflict: false,
              semanticsLabel: '',
              isOutside: true,
            ),
            _day(1, count: 2),
          ],
        ],
      ),
    );

    expect(find.text('30'), findsOneWidget);
    await tester.tap(
      find.byKey(const Key('month_day_0_0')),
      warnIfMissed: false,
    );
    await tester.pump();
    expect(taps, isEmpty);
  });

  testWidgets('sel pengisi tidak bisa diketuk', (tester) async {
    final List<String> taps = <String>[];
    await tester.pumpWidget(_wrap((w, d) => taps.add('$w:$d')));

    await tester.tap(
      find.byKey(const Key('month_day_0_0')),
      warnIfMissed: false,
    );
    await tester.pump();
    expect(taps, isEmpty);
  });

  testWidgets(
    'titik penanda paling banyak tiga dan ikon bentrok hanya bila ada',
    (tester) async {
      await tester.pumpWidget(_wrap((_, _) {}));

      int dotsIn(String key) {
        return find
            .descendant(
              of: find.byKey(Key(key)),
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

      int iconsIn(String key) => find
          .descendant(of: find.byKey(Key(key)), matching: find.byType(Icon))
          .evaluate()
          .length;

      expect(dotsIn('month_day_0_1'), 1);
      expect(dotsIn('month_day_0_2'), 3);
      expect(dotsIn('month_day_0_3'), 0);
      expect(iconsIn('month_day_0_2'), 1);
      expect(iconsIn('month_day_0_1'), 0);
    },
  );

  testWidgets('label pembaca layar sel memakai teks yang diberikan', (
    tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(_wrap((_, _) {}));

    expect(
      tester.getSemantics(find.byKey(const Key('month_day_0_1'))).label,
      'Hari 1, 1 tugas',
    );
    handle.dispose();
  });

  testWidgets('target sentuh 48dp dan utuh pada teks 200%', (tester) async {
    useNarrowScreenWithLargeText(tester);
    await tester.pumpWidget(_wrap((_, _) {}));
    await tester.pumpAndSettle();

    await expectAccessibleTargets(tester);
  });
}
