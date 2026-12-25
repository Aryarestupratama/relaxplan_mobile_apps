import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/settings/state/settings_actions.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/sleep/state/sleep_conflict_providers.dart';
import 'package:relaxplan/features/sleep/state/sleep_log_providers.dart';
import 'package:relaxplan/features/stats/ui/sleep_stats_screen.dart';

import '../../a11y/a11y_helpers.dart';

/// Pengganti [SettingsActions] yang mencatat panggilan tanpa basis data.
class _Actions extends Fake implements SettingsActions {
  final List<String> calls = <String>[];

  @override
  Future<bool> setSleepReminderEnabled({required bool enabled}) async {
    calls.add('reminder:$enabled');
    return true;
  }
}

SettingsRow _row({bool reminder = true}) => SettingsRow(
  id: 'me',
  bedtime: '22:30',
  sleepTargetMinutes: 450,
  sleepReminderEnabled: reminder,
  midsleepAffirmationEnabled: true,
  sleepConflictHintEnabled: true,
  reminderOffsets: '1440,60,0',
  hideTitleOnLockscreen: false,
  dayStartHour: 4,
  defaultView: 'list',
  priorityMethod: 'level',
  pomodoroFocusMinutes: AppConstants.defaultPomodoroFocusMinutes,
  pomodoroShortBreakMinutes: AppConstants.defaultPomodoroShortBreakMinutes,
  pomodoroLongBreakMinutes: AppConstants.defaultPomodoroLongBreakMinutes,
  pomodoroCycles: AppConstants.defaultPomodoroCycles,
  theme: AppConstants.defaultTheme,
);

// Kamis 3 Des 2026; minggu 30 Nov sampai 6 Des.
final DateTime _now = DateTime(2026, 12, 3, 10);

SleepLog _log(String id, String date, String bed, String wake) => SleepLog(
  id: id,
  sleepDate: date,
  bedtime: bed,
  wakeTime: wake,
  createdAt: '2026-12-03T00:00:00.000Z',
  updatedAt: '2026-12-03T00:00:00.000Z',
  isDeleted: false,
);

Widget _app(
  _Actions actions, {
  bool reminder = true,
  List<SleepLog> logs = const <SleepLog>[],
  List<SleepConflictRecord> conflicts = const <SleepConflictRecord>[],
  bool month = false,
  int offset = 0,
}) {
  final GoRouter router = GoRouter(
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (context, state) =>
            SleepStatsScreen(initialMonth: month, initialOffset: offset),
      ),
    ],
  );
  return ProviderScope(
    overrides: [
      clockProvider.overrideWithValue(() => _now),
      settingsProvider.overrideWith(
        (ref) => Stream<SettingsRow>.value(_row(reminder: reminder)),
      ),
      settingsActionsProvider.overrideWithValue(actions),
      sleepLogsProvider.overrideWith(
        (ref) => Stream<List<SleepLog>>.value(logs),
      ),
      sleepConflictsProvider.overrideWith(
        (ref) => Stream<List<SleepConflictRecord>>.value(conflicts),
      ),
    ],
    child: MaterialApp.router(theme: RbTheme.light(), routerConfig: router),
  );
}

void _tall(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 3600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

SleepConflictRecord _conflict(String id, String date) => SleepConflictRecord(
  id: id,
  conflictDate: date,
  action: 'shifted',
  createdAt: '2026-12-03T00:00:00.000Z',
);

void main() {
  testWidgets('Bentrok jam tidur menghitung riwayat periode yang dibuka', (
    tester,
  ) async {
    _tall(tester);
    final List<SleepConflictRecord> conflicts = <SleepConflictRecord>[
      _conflict('a', '2026-12-01'),
      _conflict('b', '2026-12-02'),
      _conflict('c', '2026-12-20'),
    ];
    String caption(int n) =>
        AppTexts.sleepStatsConflictCaption(n, rescheduled: true);

    // Minggu 30 Nov sampai 6 Des memuat dua catatan.
    await tester.pumpWidget(_app(_Actions(), conflicts: conflicts));
    await tester.pump();
    expect(find.text(caption(2)), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      _app(_Actions(), conflicts: conflicts, month: true),
    );
    await tester.pump();
    expect(find.text(caption(3)), findsOneWidget);
  });

  testWidgets('tanpa data tidur: tanda strip, target dari Pengaturan', (
    tester,
  ) async {
    _tall(tester);
    await tester.pumpWidget(_app(_Actions()));
    await tester.pump();

    expect(find.text(AppTexts.sleepStatsTitle), findsOneWidget);
    expect(find.text(AppTexts.sleepStatsAverage(false)), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('sleep_stats_target'))).data,
      'Target 7 jam 30 menit',
    );
    expect(find.text(AppTexts.sleepStatsPerNight), findsOneWidget);
    expect(find.text(AppTexts.sleepStatsNoData), findsOneWidget);
    expect(find.text(AppTexts.sleepStatsHabits), findsOneWidget);
    expect(find.text(AppTexts.sleepStatsAvgBed), findsOneWidget);
    expect(find.text(AppTexts.sleepStatsAvgWake), findsOneWidget);
    expect(find.text(AppTexts.sleepStatsConflicts), findsOneWidget);
    // Rata-rata, tujuh malam, dan tiga baris kebiasaan.
    expect(find.text('–'), findsNWidgets(11));
  });

  testWidgets('dengan catatan: rata-rata, batang, dan kebiasaan nyata', (
    tester,
  ) async {
    _tall(tester);
    await tester.pumpWidget(
      _app(
        _Actions(),
        logs: <SleepLog>[
          _log('a', '2026-12-01', '22:00', '06:00'),
          _log('b', '2026-12-02', '23:00', '06:30'),
        ],
      ),
    );
    await tester.pump();

    String average() => tester
        .widget<Text>(find.byKey(const Key('sleep_stats_average_value')))
        .data!;
    expect(average(), '7j 45m');
    expect(find.text(AppTexts.sleepStatsNoData), findsNothing);
    expect(find.byKey(const Key('sleep_stats_bar_0')), findsNothing);
    expect(find.byKey(const Key('sleep_stats_bar_1')), findsOneWidget);
    expect(find.byKey(const Key('sleep_stats_bar_2')), findsOneWidget);
    Finder inHabits(String value) => find.descendant(
      of: find.byKey(const Key('sleep_stats_habits')),
      matching: find.text(value),
    );
    expect(inHabits('22.30'), findsOneWidget);
    expect(inHabits('06.15'), findsOneWidget);
    // Tanpa riwayat bentrok, barisnya tetap "–" (OQ-P117).
    expect(inHabits('–'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      _app(
        _Actions(),
        month: true,
        logs: <SleepLog>[
          _log('a', '2026-12-01', '22:00', '06:00'),
          _log('b', '2026-12-02', '23:00', '06:30'),
        ],
      ),
    );
    await tester.pump();
    expect(average(), '7j 45m');
    expect(find.byKey(const Key('sleep_stats_bar_0')), findsOneWidget);
    expect(find.byKey(const Key('sleep_stats_bar_1')), findsNothing);
  });

  testWidgets('periode dari Statistik: minggu lalu dan bulan ini', (
    tester,
  ) async {
    _tall(tester);
    await tester.pumpWidget(_app(_Actions(), offset: -1));
    await tester.pump();
    expect(
      find.text(AppTexts.sleepStatsAveragePast('23 Nov - 29 Nov')),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(_app(_Actions(), month: true));
    await tester.pump();
    expect(find.text(AppTexts.sleepStatsAverage(true)), findsOneWidget);
    expect(find.text(AppTexts.sleepStatsPerWeek), findsOneWidget);
    expect(find.text('M5'), findsOneWidget);
  });

  testWidgets('saklar Pengingat tidur menyimpan pengaturan', (tester) async {
    _tall(tester);
    final _Actions actions = _Actions();
    await tester.pumpWidget(_app(actions));
    await tester.pump();

    await tester.tap(find.byKey(const Key('sleep_stats_reminder_switch')));
    await tester.pump();

    expect(actions.calls, <String>['reminder:false']);
  });

  testWidgets('aksesibilitas: target sentuh dan teks 200%', (tester) async {
    useNarrowScreenWithLargeText(tester);
    await tester.pumpWidget(_app(_Actions()));
    await tester.pump();

    await expectAccessibleTargets(tester);
  });
}
