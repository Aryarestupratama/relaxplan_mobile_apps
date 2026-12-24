import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/eisenhower/state/assessment_actions.dart';
import 'package:relaxplan/features/eisenhower/state/quadrant.dart';
import 'package:relaxplan/features/inbox/state/inbox_providers.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/data/subtask_progress.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_actions.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_screen_actions.dart';
import 'package:relaxplan/features/tasks/ui/tasks_screen.dart';

import 'task_fixtures.dart';

class _FakeActions implements TaskActions {
  final List<String> calls = <String>[];
  TaskDraft? lastDraft;

  @override
  Future<String?> createReturningId(TaskDraft draft) async => 'new-id';

  @override
  Future<bool> create(TaskDraft draft) async {
    calls.add('create');
    lastDraft = draft;
    return true;
  }

  @override
  Future<bool> update(String id, TaskDraft draft, {int? status}) async {
    calls.add('update:$id');
    lastDraft = draft;
    return true;
  }

  @override
  Future<bool> setStatus(String id, int status) async => true;

  @override
  Future<bool> delete(String id) async => true;
}

class _FakeAssessment implements AssessmentActions {
  final List<String> calls = <String>[];

  @override
  Future<bool> moveToQuadrant(String id, Quadrant quadrant) async => true;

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

SettingsRow _settings(String method) {
  return SettingsRow(
    id: 'me',
    bedtime: '21:00',
    sleepTargetMinutes: 480,
    sleepReminderEnabled: true,
    midsleepAffirmationEnabled: true,
    sleepConflictHintEnabled: true,
    reminderOffsets: '1440,60,0',
    hideTitleOnLockscreen: false,
    dayStartHour: 4,
    defaultView: 'list',
    priorityMethod: method,
    pomodoroFocusMinutes: AppConstants.defaultPomodoroFocusMinutes,
    pomodoroShortBreakMinutes: AppConstants.defaultPomodoroShortBreakMinutes,
    pomodoroLongBreakMinutes: AppConstants.defaultPomodoroLongBreakMinutes,
    pomodoroCycles: AppConstants.defaultPomodoroCycles,
    theme: AppConstants.defaultTheme,
  );
}

Widget _app(_FakeActions actions, _FakeAssessment assessment, String method) {
  final GoRouter router = GoRouter(
    routes: <RouteBase>[
      GoRoute(path: '/', builder: (_, _) => const TasksScreen()),
    ],
  );
  return ProviderScope(
    overrides: [
      tasksProvider.overrideWith((ref) => Stream.value(<Task>[])),
      categoriesProvider.overrideWith((ref) => Stream.value(<Category>[])),
      subtaskProgressProvider.overrideWithValue(
        const <String, SubtaskProgress>{},
      ),
      settingsProvider.overrideWith(
        (ref) => Stream<SettingsRow>.value(_settings(method)),
      ),
      dayClockProvider.overrideWithValue(const DayClock(dayStartHour: 4)),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 19, 10)),
      taskActionsProvider.overrideWithValue(actions),
      inboxUnreadCountProvider.overrideWithValue(0),
      assessmentActionsProvider.overrideWithValue(assessment),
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

Future<void> _openForm(WidgetTester tester, {Task? task}) async {
  unawaited(openTaskForm(tester.element(find.byType(TasksScreen)), task: task));
  await tester.pumpAndSettle();
  // Beri kesempatan pengaturan (aliran) sampai ke provider.
  await tester.pump();
}

Future<void> _tap(WidgetTester tester, String key) async {
  final Finder finder = find.byKey(Key(key));
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id');
  });

  Future<(_FakeActions, _FakeAssessment)> pump(
    WidgetTester tester,
    String method,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final _FakeActions actions = _FakeActions();
    final _FakeAssessment assessment = _FakeAssessment();
    await tester.pumpWidget(_app(actions, assessment, method));
    await tester.pumpAndSettle();
    return (actions, assessment);
  }

  testWidgets('cara level: chip Prioritas tetap membuka pilihan level', (
    tester,
  ) async {
    await pump(tester, 'level');
    await _openForm(tester);

    await _tap(tester, 'task_priority_chip');

    expect(find.text(AppTexts.pickPriorityTitle), findsOneWidget);
    expect(find.text(AppTexts.importanceTitle), findsNothing);
  });

  testWidgets(
    'cara matrix: tugas baru menyimpan penilaian dan prioritas turunan',
    (tester) async {
      final (_FakeActions actions, _) = await pump(tester, 'matrix');
      await _openForm(tester);
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('task_title_field')),
          matching: find.byType(TextField),
        ),
        'Laporan',
      );

      await _tap(tester, 'task_priority_chip');
      expect(find.text(AppTexts.importanceTitle), findsOneWidget);
      await _tap(tester, 'important_no');
      await _tap(tester, 'urgent_yes');
      await _tap(tester, 'importance_done');
      await _tap(tester, 'task_save_button');

      expect(actions.lastDraft?.isImportant, false);
      expect(actions.lastDraft?.isUrgent, true);
      // Mendesak, kurang penting = Sedang (FR-P040a).
      expect(actions.lastDraft?.priority, TaskPriority.medium);
    },
  );

  testWidgets('cara matrix: tugas yang ada menyimpan lewat setAssessment', (
    tester,
  ) async {
    final (_FakeActions actions, _FakeAssessment assessment) = await pump(
      tester,
      'matrix',
    );
    await _openForm(
      tester,
      task: makeTask(id: 'e1', title: 'Lama'),
    );

    await _tap(tester, 'task_priority_chip');
    await _tap(tester, 'important_no');
    await _tap(tester, 'urgent_no');
    await _tap(tester, 'importance_done');
    await _tap(tester, 'task_save_button');

    expect(actions.calls, <String>['update:e1']);
    expect(assessment.calls, <String>['assess:e1:false:false']);
  });

  testWidgets('cara matrix: tanpa mengubah penilaian tidak menyimpan apa pun', (
    tester,
  ) async {
    final (_FakeActions actions, _FakeAssessment assessment) = await pump(
      tester,
      'matrix',
    );
    await _openForm(
      tester,
      task: makeTask(id: 'e1', title: 'Lama'),
    );

    await _tap(tester, 'task_save_button');

    expect(actions.lastDraft?.isImportant, isNull);
    expect(assessment.calls, isEmpty);
  });

  testWidgets('Pakai prioritas biasa membuka level dan tidak menilai', (
    tester,
  ) async {
    final (_FakeActions actions, _FakeAssessment assessment) = await pump(
      tester,
      'matrix',
    );
    await _openForm(
      tester,
      task: makeTask(id: 'e1', title: 'Lama'),
    );

    await _tap(tester, 'task_priority_chip');
    await _tap(tester, 'important_no');
    await _tap(tester, 'importance_use_levels');
    expect(find.text(AppTexts.pickPriorityTitle), findsOneWidget);
    await _tap(tester, 'task_priority_option_${TaskPriority.low}');
    await _tap(tester, 'task_sub_sheet_done');
    await _tap(tester, 'task_save_button');

    expect(actions.lastDraft?.priority, TaskPriority.low);
    expect(actions.lastDraft?.isImportant, isNull);
    expect(assessment.calls, isEmpty);
  });
}
