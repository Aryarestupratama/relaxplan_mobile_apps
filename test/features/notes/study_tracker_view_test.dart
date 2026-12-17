import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/notes/data/study_tracker.dart';
import 'package:relaxplan/features/notes/state/study_tracker_providers.dart';
import 'package:relaxplan/features/notes/ui/study_tracker_view.dart';

StudyTracker _tracker() {
  final DateTime start = DateTime(2026, 12, 14);
  return StudyTracker(
    weekStart: start,
    days: <StudyDay>[
      for (int i = 0; i < 7; i++)
        StudyDay(
          date: '2026-12-${14 + i}',
          studied: i < 2,
          isToday: i == 1,
        ),
    ],
    noteCount: 6,
    focusSeconds: 7800,
    topicCount: 3,
    tasks: const <StudyTaskProgress>[
      StudyTaskProgress(
        taskId: 't1',
        title: 'Laporan Praktikum Termodinamika',
        categoryId: null,
        noteCount: 3,
        fraction: 0.4,
      ),
      StudyTaskProgress(
        taskId: 't2',
        title: 'Tugas tanpa hitungan',
        categoryId: null,
        noteCount: 1,
        fraction: null,
      ),
    ],
    recentTopics: const <String>['Termodinamika', 'Entropi'],
  );
}

void main() {
  setUpAll(() => initializeDateFormatting('id'));

  testWidgets('tracker mengikuti mockup 35', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          studyTrackerProvider.overrideWithValue(
            AsyncValue<StudyTracker>.data(_tracker()),
          ),
        ],
        child: MaterialApp(
          theme: RbTheme.light(),
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          supportedLocales: const <Locale>[Locale('id')],
          home: const Scaffold(
            body: SingleChildScrollView(child: StudyTrackerView()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(AppTexts.trackerWeekTitle), findsOneWidget);
    expect(find.text('6 catatan'), findsOneWidget);
    expect(find.text(AppTexts.trackerNotesLabel), findsOneWidget);
    expect(find.text('2j 10m'), findsOneWidget);
    expect(find.text('3 topik'), findsOneWidget);
    expect(find.text('3 catatan · 40%'), findsOneWidget);
    expect(find.text('1 catatan'), findsOneWidget);
    expect(find.text('Termodinamika'), findsOneWidget);
  });
}
