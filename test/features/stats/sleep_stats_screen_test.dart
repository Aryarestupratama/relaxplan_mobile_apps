import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/router/app_routes.dart';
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
}) {
  final GoRouter router = GoRouter(
    routes: <RouteBase>[
      GoRoute(path: '/', builder: (context, state) => const SleepStatsScreen()),
      GoRoute(
        path: AppRoutes.tasks,
        builder: (context, state) => const Scaffold(body: Text('jadwal')),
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
  testWidgets('Bentrok jam tidur menghitung riwayat periode yang dipilih', (
    tester,
  ) async {
    _tall(tester);
    await tester.pumpWidget(
      _app(
        _Actions(),
        conflicts: <SleepConflictRecord>[
          _conflict('a', '2026-12-01'),
          _conflict('b', '2026-12-02'),
          _conflict('c', '2026-12-20'),
        ],
      ),
    );
    await tester.pump();

    Finder inHabits(String value) => find.descendant(
      of: find.byKey(const Key('sleep_stats_habits')),
      matching: find.text(value),
    );
    // Minggu 30 Nov sampai 6 Des memuat dua catatan.
    expect(inHabits(AppTexts.sleepStatsConflictCount(2)), findsOneWidget);

    await tester.tap(find.text(AppTexts.statsThisMonth));
    await tester.pump();
    expect(inHabits(AppTexts.sleepStatsConflictCount(3)), findsOneWidget);
  });

  testWidgets('tanpa data tidur: tanda strip, target dan jam dari Pengaturan', (
    tester,
  ) async {
    _tall(tester);
    await tester.pumpWidget(_app(_Actions()));
    await tester.pump();

    expect(find.text(AppTexts.sleepStatsTitle), findsOneWidget);
    expect(find.text('30 Nov - 6 Des'), findsOneWidget);
    expect(find.text(AppTexts.sleepStatsAverage(false)), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('sleep_stats_target'))).data,
      'Target 7 jam 30 menit',
    );
    expect(find.text(AppTexts.statsEncourage), findsOneWidget);
    expect(find.text(AppTexts.sleepStatsPerNight), findsOneWidget);
    expect(find.text(AppTexts.sleepStatsNoData), findsOneWidget);
    expect(find.text(AppTexts.sleepStatsHabits), findsOneWidget);
    expect(find.text(AppTexts.sleepStatsAvgBed), findsOneWidget);
    expect(find.text(AppTexts.sleepStatsAvgWake), findsOneWidget);
    expect(find.text(AppTexts.sleepStatsConflicts), findsOneWidget);
    // Satu "–" untuk rata-rata dan tiga untuk kebiasaan.
    expect(find.text('–'), findsNWidgets(4));
    expect(find.text(AppTexts.sleepStatsStepBody('22:30')), findsOneWidget);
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
    expect(find.text('–'), findsOneWidget);

    await tester.tap(find.text(AppTexts.statsThisMonth));
    await tester.pump();
    expect(average(), '7j 45m');
    expect(find.byKey(const Key('sleep_stats_bar_0')), findsOneWidget);
    expect(find.byKey(const Key('sleep_stats_bar_1')), findsNothing);
  });

  testWidgets('tab Bulan ini dan minggu sebelumnya mengganti rentang', (
    tester,
  ) async {
    _tall(tester);
    await tester.pumpWidget(_app(_Actions()));
    await tester.pump();

    await tester.tap(find.byKey(const Key('sleep_stats_previous')));
    await tester.pump();
    expect(find.text('23 Nov - 29 Nov'), findsOneWidget);

    await tester.tap(find.text(AppTexts.statsThisMonth));
    await tester.pump();
    expect(find.text('Desember 2026'), findsOneWidget);
    expect(find.text(AppTexts.sleepStatsAverage(true)), findsOneWidget);
    expect(find.text(AppTexts.sleepStatsPerWeek), findsOneWidget);
    expect(find.text('M5'), findsOneWidget);
    expect(
      tester
          .widget<IconButton>(find.byKey(const Key('sleep_stats_next')))
          .onPressed,
      isNull,
    );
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

  testWidgets('Lihat jadwal malam ini membuka Jadwal', (tester) async {
    _tall(tester);
    await tester.pumpWidget(_app(_Actions()));
    await tester.pump();

    await tester.tap(find.byKey(const Key('sleep_stats_schedule')));
    await tester.pumpAndSettle();

    expect(find.text('jadwal'), findsOneWidget);
  });

  testWidgets('aksesibilitas: target sentuh dan teks 200%', (tester) async {
    useNarrowScreenWithLargeText(tester);
    await tester.pumpWidget(_app(_Actions()));
    await tester.pump();

    await expectAccessibleTargets(tester);
  });
}
