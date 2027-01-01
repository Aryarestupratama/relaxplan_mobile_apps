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
import 'package:relaxplan/features/eisenhower/state/assessment_actions.dart';
import 'package:relaxplan/features/eisenhower/state/quadrant.dart';
import 'package:relaxplan/features/eisenhower/ui/eisenhower_screen.dart';
import 'package:relaxplan/features/inbox/state/inbox_providers.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';

import '../tasks/task_fixtures.dart';

class _FakeAssessment implements AssessmentActions {
  final List<String> calls = <String>[];

  @override
  Future<bool> moveToQuadrant(String id, Quadrant quadrant) async {
    calls.add('move:$id:${quadrant.name}');
    return true;
  }

  @override
  Future<bool> setAssessment(
    String id, {
    required bool important,
    required bool urgent,
  }) async {
    calls.add('assess:$id:$important:$urgent');
    return true;
  }
}

Widget _app(_FakeAssessment actions) {
  final List<Task> tasks = <Task>[
    // Dinilai tersimpan: penting dan mendesak.
    makeTask(id: 't1', title: 'Satu', isImportant: true, isUrgent: true),
    // Dinilai tersimpan: tidak penting, tidak mendesak (prioritas Tinggi
    // diabaikan karena penilaian ada).
    makeTask(
      id: 't2',
      title: 'Dua',
      priority: TaskPriority.high,
      isImportant: false,
      isUrgent: false,
    ),
  ];
  final GoRouter router = GoRouter(
    routes: <RouteBase>[
      GoRoute(path: '/', builder: (_, _) => const EisenhowerScreen()),
    ],
  );
  return ProviderScope(
    overrides: [
      tasksProvider.overrideWith((ref) => Stream.value(tasks)),
      categoriesProvider.overrideWith((ref) => Stream.value(<Category>[])),
      dayClockProvider.overrideWithValue(const DayClock(dayStartHour: 4)),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 19, 10)),
      assessmentActionsProvider.overrideWithValue(actions),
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

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id');
  });

  Future<_FakeAssessment> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final _FakeAssessment actions = _FakeAssessment();
    await tester.pumpWidget(_app(actions));
    await tester.pumpAndSettle();
    return actions;
  }

  testWidgets('penilaian tersimpan menentukan kuadran', (tester) async {
    await pump(tester);

    expect(
      find.descendant(
        of: find.byKey(const Key('quadrant_page_doNow')),
        matching: find.text('Satu'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('eisenhower_handle_t2')), findsNothing);
  });

  testWidgets('seret pegangan ke kartu kuadran menyimpan penilaian', (
    tester,
  ) async {
    final _FakeAssessment actions = await pump(tester);

    final Offset start = tester.getCenter(
      find.byKey(const Key('eisenhower_handle_t1')),
    );
    final TestGesture gesture = await tester.startGesture(start);
    await tester.pump(const Duration(milliseconds: 600));
    await gesture.moveBy(const Offset(0, -40));
    await tester.pump();
    await gesture.moveTo(
      tester.getCenter(find.byKey(const Key('quadrant_schedule'))),
    );
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(actions.calls, <String>['move:t1:schedule']);
    expect(
      find.text(AppTexts.quadrantMoved(AppTexts.quadrantSchedule)),
      findsOneWidget,
    );
  });

  testWidgets('seret ke kuadran yang sama tidak mengubah apa pun', (
    tester,
  ) async {
    final _FakeAssessment actions = await pump(tester);

    final Offset start = tester.getCenter(
      find.byKey(const Key('eisenhower_handle_t1')),
    );
    final TestGesture gesture = await tester.startGesture(start);
    await tester.pump(const Duration(milliseconds: 600));
    await gesture.moveBy(const Offset(0, -40));
    await tester.pump();
    await gesture.moveTo(
      tester.getCenter(find.byKey(const Key('quadrant_doNow'))),
    );
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(actions.calls, isEmpty);
  });

  testWidgets('sheet Pindahkan tugas memindah kuadran', (tester) async {
    final _FakeAssessment actions = await pump(tester);

    await tester.longPress(find.byKey(const Key('eisenhower_handle_t1')));
    await tester.pumpAndSettle();
    expect(find.text(AppTexts.moveTaskTitle), findsOneWidget);
    expect(find.text(AppTexts.quadrantMoveNote), findsOneWidget);

    await tester.tap(find.byKey(const Key('move_quadrant_quick')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('move_confirm')));
    await tester.pumpAndSettle();

    expect(actions.calls, <String>['move:t1:quick']);
  });

  testWidgets('sheet tanpa perubahan tidak menyimpan', (tester) async {
    final _FakeAssessment actions = await pump(tester);

    await tester.longPress(find.byKey(const Key('eisenhower_handle_t1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('move_confirm')));
    await tester.pumpAndSettle();

    expect(actions.calls, isEmpty);
  });
}
