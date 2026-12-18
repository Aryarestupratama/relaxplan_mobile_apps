import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/stats/state/month_stats.dart';
import 'package:relaxplan/features/stats/ui/statistics_month_view.dart';

Future<void> _pump(WidgetTester tester, MonthStats stats) async {
  tester.view.physicalSize = const Size(800, 3600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        categoryMapProvider.overrideWithValue(const <String, Category>{}),
      ],
      child: MaterialApp(
        theme: RbTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: StatisticsMonthView(
              stats: stats,
              now: DateTime(2026, 12, 15),
              onSoon: () {},
            ),
          ),
        ),
      ),
    ),
  );
}

MonthStats _stats(List<({DateTime day, String? categoryId})> done) =>
    MonthStats.compute(
      month: DateTime(2026, 12, 1),
      now: DateTime(2026, 12, 15),
      done: done,
      focus: <({DateTime day, int seconds})>[
        (day: DateTime(2026, 12, 9), seconds: 2700),
      ],
    );

void main() {
  testWidgets('menampilkan ringkasan, kalender, dan sorotan', (tester) async {
    await _pump(
      tester,
      _stats(<({DateTime day, String? categoryId})>[
        (day: DateTime(2026, 11, 20), categoryId: null),
        (day: DateTime(2026, 12, 1), categoryId: null),
        (day: DateTime(2026, 12, 9), categoryId: null),
        (day: DateTime(2026, 12, 9), categoryId: null),
      ]),
    );

    expect(find.text(AppTexts.statsMonthWarm), findsOneWidget);
    expect(
      find.text(AppTexts.statsMonthPraiseNow(3, 15)),
      findsOneWidget,
    );
    expect(find.byKey(const Key('stats_month_up')), findsOneWidget);
    expect(find.text('Naik 2 dari November'), findsOneWidget);
    expect(find.text(AppTexts.statsMonthDaysCount(2, 15)), findsOneWidget);
    expect(find.text(AppTexts.statsMonthHighlights), findsOneWidget);
    expect(find.text(AppTexts.statsLongestFocusBody(45)), findsOneWidget);
  });

  testWidgets('bulan tanpa tugas: pesan lembut, tanpa sorotan tugas', (
    tester,
  ) async {
    await _pump(tester, _stats(const []));

    expect(find.text(AppTexts.statsEncourage), findsOneWidget);
    expect(find.text(AppTexts.statsMonthWarm), findsNothing);
    expect(find.byKey(const Key('stats_month_up')), findsNothing);
    expect(find.text(AppTexts.statsMonthDaysCount(0, 15)), findsOneWidget);
  });
}
