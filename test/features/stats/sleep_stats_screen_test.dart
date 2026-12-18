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
);

// Kamis 3 Des 2026; minggu 30 Nov sampai 6 Des.
final DateTime _now = DateTime(2026, 12, 3, 10);

Widget _app(_Actions actions, {bool reminder = true}) {
  final GoRouter router = GoRouter(
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (context, state) => const SleepStatsScreen(),
      ),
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
    ],
    child: MaterialApp.router(theme: RbTheme.light(), routerConfig: router),
  );
}

void _tall(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 3600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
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
      tester.widget<IconButton>(find.byKey(const Key('sleep_stats_next')))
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
