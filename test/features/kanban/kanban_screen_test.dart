import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/inbox/state/inbox_providers.dart';
import 'package:relaxplan/features/kanban/ui/kanban_screen.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/data/subtask_progress.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_actions.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';

import '../tasks/task_fixtures.dart';

class _FakeActions implements TaskActions {
  final List<String> calls = <String>[];

  @override
  Future<String?> createReturningId(TaskDraft draft) async => 'new-id';

  @override
  Future<bool> create(TaskDraft draft) async => true;

  @override
  Future<bool> update(String id, TaskDraft draft, {int? status}) async => true;

  @override
  Future<bool> setStatus(String id, int status) async {
    calls.add('setStatus:$id:$status');
    return true;
  }

  @override
  Future<bool> delete(String id) async => true;
}

Widget _app(_FakeActions actions) {
  final List<Task> tasks = <Task>[
    makeTask(id: 't1', title: 'Satu', status: TaskStatus.todo),
    makeTask(id: 't2', title: 'Dua', status: TaskStatus.doing),
    makeTask(id: 't3', title: 'Tiga', status: TaskStatus.done),
  ];
  final GoRouter router = GoRouter(
    routes: <RouteBase>[
      GoRoute(path: '/', builder: (_, _) => const KanbanScreen()),
    ],
  );
  return ProviderScope(
    overrides: [
      tasksProvider.overrideWith((ref) => Stream.value(tasks)),
      categoriesProvider.overrideWith((ref) => Stream.value(<Category>[])),
      subtaskProgressProvider.overrideWithValue(
        const <String, SubtaskProgress>{},
      ),
      subtasksOfTaskProvider.overrideWith(
        (ref, id) => Stream.value(<Subtask>[]),
      ),
      dayClockProvider.overrideWithValue(const DayClock(dayStartHour: 4)),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 19, 10)),
      taskActionsProvider.overrideWithValue(actions),
      inboxUnreadCountProvider.overrideWithValue(0),
    ],
    child: MaterialApp.router(
      theme: RbTheme.light(),
      locale: const Locale('id'),
      supportedLocales: const <Locale>[Locale('id')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: router,
    ),
  );
}

/// Menyeret pegangan kartu [taskId] ke chip kolom [status].
Future<void> _dragToChip(WidgetTester tester, String taskId, int status) async {
  final Offset start = tester.getCenter(
    find.byKey(Key('kanban_handle_$taskId')),
  );
  final TestGesture gesture = await tester.startGesture(start);
  await tester.pump(const Duration(milliseconds: 600));
  await gesture.moveBy(const Offset(0, -40));
  await tester.pump();
  await gesture.moveTo(
    tester.getCenter(find.byKey(Key('kanban_chip_$status'))),
  );
  await tester.pump();
  await gesture.up();
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id');
  });

  Future<_FakeActions> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final _FakeActions actions = _FakeActions();
    await tester.pumpWidget(_app(actions));
    await tester.pumpAndSettle();
    return actions;
  }

  testWidgets('seret ke Selesai mengubah status dan menawarkan urungkan', (
    tester,
  ) async {
    final _FakeActions actions = await pump(tester);

    await _dragToChip(tester, 't2', TaskStatus.done);

    expect(actions.calls, <String>['setStatus:t2:2']);
    expect(find.text(AppTexts.taskDoneSnack), findsOneWidget);
    await tester.tap(find.text(AppTexts.undo));
    await tester.pumpAndSettle();
    expect(actions.calls.last, 'setStatus:t2:1');
  });

  testWidgets('seret kembali ke Belum mengubah status tanpa ucapan selesai', (
    tester,
  ) async {
    final _FakeActions actions = await pump(tester);

    await _dragToChip(tester, 't2', TaskStatus.todo);

    expect(actions.calls, <String>['setStatus:t2:0']);
    expect(find.text(AppTexts.taskDoneSnack), findsNothing);
  });

  testWidgets('seret ke kolom yang sama tidak mengubah apa pun', (
    tester,
  ) async {
    final _FakeActions actions = await pump(tester);

    await _dragToChip(tester, 't2', TaskStatus.doing);

    expect(actions.calls, isEmpty);
  });

  testWidgets('ketuk pegangan tetap membuka sheet Pindahkan tugas', (
    tester,
  ) async {
    await pump(tester);

    await tester.longPress(find.byKey(const Key('kanban_handle_t2')));
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.moveTaskTitle), findsOneWidget);
  });
}
