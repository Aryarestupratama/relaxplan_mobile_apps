import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/stats/state/stats_providers.dart';
import 'package:relaxplan/features/stats/ui/focus_time_screen.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';

import '../../a11y/a11y_helpers.dart';
import '../tasks/task_fixtures.dart';

FocusSession _session(String start, int seconds, {String? taskId}) =>
    FocusSession(
      id: 's-$start',
      taskId: taskId,
      kind: 'focus',
      plannedSeconds: seconds,
      actualSeconds: seconds,
      startedAt: start,
      endedAt: start,
      completed: true,
      createdAt: start,
      updatedAt: start,
      isDeleted: false,
    );

// Kamis 3 Des 2026; minggu 30 Nov sampai 6 Des.
final DateTime _now = DateTime(2026, 12, 3, 10);

final List<FocusSession> _sessions = <FocusSession>[
  _session('2026-11-30T09:30:00', 2700, taskId: 'a'),
  _session('2026-12-01T10:00:00', 3600, taskId: 'a'),
  _session('2026-12-01T14:00:00', 1800, taskId: 'b'),
  _session('2026-12-03T05:00:00', 600),
];

Widget _app({
  List<FocusSession> sessions = const <FocusSession>[],
  List<Task> tasks = const <Task>[],
}) {
  final GoRouter router = GoRouter(
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (context, state) => const FocusTimeScreen(),
      ),
      GoRoute(
        path: AppRoutes.focus,
        builder: (context, state) => const Scaffold(body: Text('layar-fokus')),
      ),
    ],
  );
  return ProviderScope(
    overrides: [
      clockProvider.overrideWithValue(() => _now),
      statsFocusProvider.overrideWith((ref) => Stream.value(sessions)),
      tasksProvider.overrideWith((ref) => Stream.value(tasks)),
    ],
    child: MaterialApp.router(theme: RbTheme.light(), routerConfig: router),
  );
}

List<Task> get _tasks => <Task>[
  makeTask(id: 'a', title: 'Olah data'),
  makeTask(id: 'b', title: 'Proposal'),
];

void main() {
  testWidgets('menampilkan total, grafik, jam fokus, dan per tugas', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 3600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(sessions: _sessions, tasks: _tasks));
    await tester.pump();

    expect(find.text(AppTexts.statsFocus), findsOneWidget);
    expect(find.text('30 Nov - 6 Des'), findsOneWidget);
    expect(find.text('2j 25m'), findsOneWidget);
    expect(find.text(AppTexts.focusTimeTotal(false)), findsOneWidget);
    expect(
      find.text(AppTexts.focusTimeSessions(4, 36)),
      findsOneWidget,
    );
    expect(find.text(AppTexts.focusTimePerDay), findsOneWidget);
    expect(
      find.text(AppTexts.focusTimeSummary(8700, 'Selasa')),
      findsOneWidget,
    );
    expect(find.text('09–12'), findsOneWidget);
    expect(
      find.text(AppTexts.focusTimeBestWindow('pagi')),
      findsOneWidget,
    );
    expect(find.text(AppTexts.focusTimePerTask), findsOneWidget);
    expect(find.text('Olah data – 1j 45m'), findsOneWidget);
    expect(find.text('Proposal – 30m'), findsOneWidget);
    expect(find.text(AppTexts.focusTimeThanks), findsOneWidget);
  });

  testWidgets('memilih jendela jam lain mengganti kalimat jam', (tester) async {
    tester.view.physicalSize = const Size(800, 3600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(sessions: _sessions, tasks: _tasks));
    await tester.pump();

    await tester.tap(find.byKey(const Key('focus_time_window_2')));
    await tester.pump();
    expect(
      find.text(AppTexts.focusTimeWindowTotal('12–15', 1800)),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('focus_time_window_5')));
    await tester.pump();
    expect(
      find.text(AppTexts.focusTimeWindowTotal('21–24', 0)),
      findsOneWidget,
    );
  });

  testWidgets('tanpa sesi: pesan lembut, tanpa grafik, tetap ada Mulai fokus', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pump();

    expect(find.text('0m'), findsOneWidget);
    expect(find.text(AppTexts.focusTimeEmpty), findsOneWidget);
    expect(find.byKey(const Key('focus_time_chart')), findsNothing);
    expect(find.byKey(const Key('focus_time_hours')), findsNothing);
    expect(find.byKey(const Key('focus_time_start')), findsOneWidget);
  });

  testWidgets('minggu sebelumnya kosong; minggu berikutnya dinonaktifkan', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 3600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(sessions: _sessions, tasks: _tasks));
    await tester.pump();

    final Finder next = find.byKey(const Key('focus_time_next'));
    expect(tester.widget<IconButton>(next).onPressed, isNull);

    await tester.tap(find.byKey(const Key('focus_time_previous')));
    await tester.pump();
    expect(find.text('23 Nov - 29 Nov'), findsOneWidget);
    expect(find.text(AppTexts.focusTimeEmpty), findsOneWidget);
    expect(tester.widget<IconButton>(next).onPressed, isNotNull);
  });

  testWidgets('tab Bulan ini: grafik per minggu dan hanya sesi dalam bulan', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 3600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(sessions: _sessions, tasks: _tasks));
    await tester.pump();

    await tester.tap(find.text(AppTexts.statsThisMonth));
    await tester.pump();

    expect(find.text('Desember 2026'), findsOneWidget);
    expect(find.text(AppTexts.focusTimeTotal(true)), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('focus_time_total')),
        matching: find.text('1j 40m'),
      ),
      findsOneWidget,
    );
    expect(find.text(AppTexts.focusTimeSessions(3, 33)), findsOneWidget);
    expect(find.text(AppTexts.focusTimePerWeek), findsOneWidget);
    expect(find.text('M1'), findsOneWidget);
  });

  testWidgets('Mulai fokus membuka layar Fokus', (tester) async {
    tester.view.physicalSize = const Size(800, 3600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(sessions: _sessions, tasks: _tasks));
    await tester.pump();

    await tester.tap(find.byKey(const Key('focus_time_start')));
    await tester.pumpAndSettle();

    expect(find.text('layar-fokus'), findsOneWidget);
  });

  testWidgets('aksesibilitas: target sentuh dan teks 200%', (tester) async {
    useNarrowScreenWithLargeText(tester);
    await tester.pumpWidget(_app(sessions: _sessions, tasks: _tasks));
    await tester.pump();

    await expectAccessibleTargets(tester);
  });
}
