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
import 'package:relaxplan/features/inbox/state/inbox_providers.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/sleep/data/sleep_conflict_repository.dart';
import 'package:relaxplan/features/sleep/data/sleep_prompt_store.dart';
import 'package:relaxplan/features/sleep/state/sleep_conflict_providers.dart';
import 'package:relaxplan/features/sleep/state/sleep_providers.dart';
import 'package:relaxplan/features/tasks/data/subtask_progress.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/state/task_actions.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_screen_actions.dart';
import 'package:relaxplan/features/tasks/ui/tasks_screen.dart';

import 'task_fixtures.dart';

/// Pengganti [TaskActions] yang mencatat panggilan tanpa basis data.
class _FakeActions implements TaskActions {
  final List<String> calls = <String>[];
  TaskDraft? lastDraft;

  @override
  Future<bool> create(TaskDraft draft) async {
    calls.add('create');
    lastDraft = draft;
    return true;
  }

  @override
  Future<String?> createReturningId(TaskDraft draft) async {
    calls.add('createReturningId');
    lastDraft = draft;
    return 'new-id';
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

/// Pencatat riwayat bentrok yang hanya menyimpan pilihan di memori.
class _FakeConflicts extends Fake implements SleepConflictRepository {
  final List<SleepConflictAction> recorded = <SleepConflictAction>[];

  @override
  Future<void> record(SleepConflictAction action) async {
    recorded.add(action);
  }
}

_FakeConflicts _conflicts = _FakeConflicts();

/// Penyimpanan penanda dialog di memori.
class _MemoryStore implements SleepPromptStore {
  _MemoryStore([Iterable<String> ids = const <String>[]])
    : _ids = <String>{...ids};

  final Set<String> _ids;

  Set<String> get ids => _ids;

  @override
  bool wasPrompted(String taskId) => _ids.contains(taskId);

  @override
  Future<void> markPrompted(String taskId) async => _ids.add(taskId);

  @override
  Future<void> clear() async => _ids.clear();
}

SettingsRow _settings({
  String bedtime = '21:00',
  int target = 480,
  bool hint = true,
}) {
  return SettingsRow(
    id: 'me',
    bedtime: bedtime,
    sleepTargetMinutes: target,
    sleepReminderEnabled: true,
    midsleepAffirmationEnabled: true,
    sleepConflictHintEnabled: hint,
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
}

Widget _app(
  _FakeActions actions,
  _MemoryStore store, {
  SettingsRow? settings,
  List<Task> tasks = const <Task>[],
}) {
  final GoRouter router = GoRouter(
    routes: <RouteBase>[
      GoRoute(path: '/', builder: (context, state) => const TasksScreen()),
    ],
  );
  return ProviderScope(
    overrides: [
      tasksProvider.overrideWith((ref) => Stream.value(tasks)),
      categoriesProvider.overrideWith(
        (ref) => Stream<List<Category>>.value(const <Category>[]),
      ),
      subtaskProgressProvider.overrideWithValue(
        const <String, SubtaskProgress>{},
      ),
      settingsProvider.overrideWith(
        (ref) => Stream<SettingsRow>.value(settings ?? _settings()),
      ),
      dayClockProvider.overrideWithValue(const DayClock(dayStartHour: 4)),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 6, 10)),
      taskActionsProvider.overrideWithValue(actions),
      inboxUnreadCountProvider.overrideWithValue(0),
      sleepPromptStoreProvider.overrideWithValue(store),
      sleepConflictRepositoryProvider.overrideWithValue(_conflicts),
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

Future<void> _openForm(
  WidgetTester tester, {
  Task? task,
  TaskDraft? prefill,
}) async {
  unawaited(
    openTaskForm(
      tester.element(find.byType(TasksScreen)),
      task: task,
      prefill: prefill,
    ),
  );
  await tester.pumpAndSettle();
  // Beri kesempatan pengaturan (aliran) sampai ke provider sebelum Simpan.
  await tester.pump();
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Di dialog jam tidur: memilih kartu [optionKey] (bila diberikan), lalu
/// menekan "Terapkan pilihan". Pilihan awal adalah geser bila ada.
Future<void> _chooseSleep(WidgetTester tester, String? optionKey) async {
  if (optionKey != null) {
    await _tapVisible(tester, find.byKey(Key(optionKey)));
  }
  await _tapVisible(tester, find.byKey(const Key('sleep_apply_button')));
}

/// Formulir tambah terisi nama dan blok waktu [start]..[end] pada 9 Des.
TaskDraft _night({String start = '22:00', String? end = '23:00'}) => TaskDraft(
  title: 'Laporan',
  dueDate: '2026-12-09',
  startTime: start,
  endTime: end,
);

void main() {
  setUp(() => _conflicts = _FakeConflicts());

  setUpAll(() async {
    await initializeDateFormatting('id');
  });

  group('tugas baru (FR-P026)', () {
    testWidgets('blok malam: dialog tampil; Tetap menyimpan apa adanya', (
      tester,
    ) async {
      final _FakeActions actions = _FakeActions();
      final _MemoryStore store = _MemoryStore();
      await tester.pumpWidget(_app(actions, store));
      await tester.pumpAndSettle();

      await _openForm(tester, prefill: _night());
      await _tapVisible(tester, find.byKey(const Key('task_save_button')));

      expect(find.byKey(const Key('sleep_conflict_dialog')), findsOneWidget);
      expect(find.text(AppTexts.sleepConflictTitle), findsOneWidget);
      expect(actions.calls, isEmpty);

      await _chooseSleep(tester, 'sleep_keep_option');

      expect(actions.calls, <String>['createReturningId']);
      expect(actions.lastDraft?.startTime, '22:00');
      expect(actions.lastDraft?.endTime, '23:00');
      expect(store.ids, <String>{'new-id'});
      expect(_conflicts.recorded, <SleepConflictAction>[
        SleepConflictAction.kept,
      ]);
    });

    testWidgets('Geser ke pagi menyimpan jam bangun dengan lama yang sama', (
      tester,
    ) async {
      final _FakeActions actions = _FakeActions();
      final _MemoryStore store = _MemoryStore();
      await tester.pumpWidget(_app(actions, store));
      await tester.pumpAndSettle();

      await _openForm(
        tester,
        prefill: _night(start: '22:00', end: '23:30'),
      );
      await _tapVisible(tester, find.byKey(const Key('task_save_button')));
      expect(find.text('Geser ke pagi, 05.00'), findsOneWidget);

      // Geser adalah pilihan awal (disarankan); cukup menerapkannya.
      await _chooseSleep(tester, null);

      expect(actions.lastDraft?.startTime, '05:00');
      expect(actions.lastDraft?.endTime, '06:30');
      expect(actions.lastDraft?.dueDate, '2026-12-09');
      expect(store.ids, <String>{'new-id'});
      expect(_conflicts.recorded, <SleepConflictAction>[
        SleepConflictAction.shifted,
      ]);
    });

    testWidgets(
      'Pindah ke slot lain: tidak menyimpan, formulir tetap terbuka',
      (tester) async {
        final _FakeActions actions = _FakeActions();
        final _MemoryStore store = _MemoryStore();
        await tester.pumpWidget(_app(actions, store));
        await tester.pumpAndSettle();

        await _openForm(tester, prefill: _night());
        await _tapVisible(tester, find.byKey(const Key('task_save_button')));
        await _chooseSleep(tester, 'sleep_pick_option');

        expect(actions.calls, isEmpty);
        expect(_conflicts.recorded, isEmpty);
        expect(store.ids, isEmpty);
        expect(find.byKey(const Key('task_save_button')), findsOneWidget);
        expect(find.byKey(const Key('task_start_time_pill')), findsOneWidget);
      },
    );

    testWidgets('setelah Pindah, menyimpan lagi tidak menanyakan dialog lagi', (
      tester,
    ) async {
      final _FakeActions actions = _FakeActions();
      final _MemoryStore store = _MemoryStore();
      await tester.pumpWidget(_app(actions, store));
      await tester.pumpAndSettle();

      await _openForm(tester, prefill: _night());
      await _tapVisible(tester, find.byKey(const Key('task_save_button')));
      await _chooseSleep(tester, 'sleep_pick_option');

      await _tapVisible(tester, find.byKey(const Key('task_save_button')));

      expect(find.byKey(const Key('sleep_conflict_dialog')), findsNothing);
      expect(actions.calls, <String>['createReturningId']);
      expect(store.ids, <String>{'new-id'});
    });

    testWidgets('dialog ditutup tanpa memilih: tidak menyimpan apa pun', (
      tester,
    ) async {
      final _FakeActions actions = _FakeActions();
      final _MemoryStore store = _MemoryStore();
      await tester.pumpWidget(_app(actions, store));
      await tester.pumpAndSettle();

      await _openForm(tester, prefill: _night());
      await _tapVisible(tester, find.byKey(const Key('task_save_button')));
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('sleep_conflict_dialog')), findsNothing);
      expect(actions.calls, isEmpty);
      expect(_conflicts.recorded, isEmpty);
      expect(find.byKey(const Key('task_save_button')), findsOneWidget);
    });

    testWidgets('blok siang: tanpa dialog, memakai create biasa', (
      tester,
    ) async {
      final _FakeActions actions = _FakeActions();
      final _MemoryStore store = _MemoryStore();
      await tester.pumpWidget(_app(actions, store));
      await tester.pumpAndSettle();

      await _openForm(
        tester,
        prefill: _night(start: '10:00', end: '11:00'),
      );
      await _tapVisible(tester, find.byKey(const Key('task_save_button')));

      expect(find.byKey(const Key('sleep_conflict_dialog')), findsNothing);
      expect(actions.calls, <String>['create']);
      expect(store.ids, isEmpty);
    });

    testWidgets('saklar saran mati: tanpa dialog', (tester) async {
      final _FakeActions actions = _FakeActions();
      final _MemoryStore store = _MemoryStore();
      await tester.pumpWidget(
        _app(actions, store, settings: _settings(hint: false)),
      );
      await tester.pumpAndSettle();

      await _openForm(tester, prefill: _night());
      await _tapVisible(tester, find.byKey(const Key('task_save_button')));

      expect(find.byKey(const Key('sleep_conflict_dialog')), findsNothing);
      expect(actions.calls, <String>['create']);
    });

    testWidgets('tanpa jam mulai: tanpa dialog', (tester) async {
      final _FakeActions actions = _FakeActions();
      await tester.pumpWidget(_app(actions, _MemoryStore()));
      await tester.pumpAndSettle();

      await _openForm(
        tester,
        prefill: const TaskDraft(title: 'Laporan', dueDate: '2026-12-09'),
      );
      await _tapVisible(tester, find.byKey(const Key('task_save_button')));

      expect(find.byKey(const Key('sleep_conflict_dialog')), findsNothing);
      expect(actions.calls, <String>['create']);
    });

    testWidgets('blok yang tidak muat setelah bangun: tanpa pilihan geser', (
      tester,
    ) async {
      final _FakeActions actions = _FakeActions();
      await tester.pumpWidget(_app(actions, _MemoryStore()));
      await tester.pumpAndSettle();

      await _openForm(
        tester,
        prefill: _night(start: '00:00', end: '23:59'),
      );
      await _tapVisible(tester, find.byKey(const Key('task_save_button')));

      expect(find.byKey(const Key('sleep_conflict_dialog')), findsOneWidget);
      expect(find.byKey(const Key('sleep_shift_option')), findsNothing);
      expect(find.byKey(const Key('sleep_pick_option')), findsOneWidget);
      expect(find.byKey(const Key('sleep_keep_option')), findsOneWidget);
    });
  });

  group('ubah tugas (FR-P026)', () {
    testWidgets('blok malam yang tidak diubah: tanpa dialog', (tester) async {
      final _FakeActions actions = _FakeActions();
      final Task task = makeTask(
        id: 'a',
        title: 'Tugas malam',
        dueDate: '2026-12-09',
        startTime: '22:00',
        endTime: '23:00',
      );
      await tester.pumpWidget(_app(actions, _MemoryStore(), tasks: [task]));
      await tester.pumpAndSettle();

      await _openForm(tester, task: task);
      await _tapVisible(tester, find.byKey(const Key('task_save_button')));

      expect(find.byKey(const Key('sleep_conflict_dialog')), findsNothing);
      expect(actions.calls, <String>['update:a']);
    });

    testWidgets('tugas selesai tidak ditanya', (tester) async {
      final _FakeActions actions = _FakeActions();
      final Task task = makeTask(
        id: 'a',
        title: 'Tugas malam',
        dueDate: '2026-12-09',
        startTime: '22:00',
        endTime: '23:00',
        status: 2,
        completedAt: '2026-12-09T15:00:00.000Z',
      );
      await tester.pumpWidget(_app(actions, _MemoryStore(), tasks: [task]));
      await tester.pumpAndSettle();

      await _openForm(tester, task: task);
      await _tapVisible(tester, find.byKey(const Key('task_save_button')));

      expect(find.byKey(const Key('sleep_conflict_dialog')), findsNothing);
    });
  });
}
