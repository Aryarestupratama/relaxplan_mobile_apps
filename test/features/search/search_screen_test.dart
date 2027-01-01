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
import 'package:relaxplan/features/notes/state/note_providers.dart';
import 'package:relaxplan/features/reminders/state/setup_providers.dart';
import 'package:relaxplan/features/search/state/search_providers.dart';
import 'package:relaxplan/features/search/ui/search_screen.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_actions.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_checkbox.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../a11y/a11y_helpers.dart';
import '../tasks/task_fixtures.dart';

/// Pengganti [TaskActions] yang mencatat panggilan tanpa basis data.
class _FakeActions implements TaskActions {
  @override
  Future<String?> createReturningId(TaskDraft draft) async => 'new-id';

  final List<String> calls = <String>[];

  @override
  Future<bool> create(TaskDraft draft) async {
    calls.add('create');
    return true;
  }

  @override
  Future<bool> update(String id, TaskDraft draft, {int? status}) async {
    calls.add('update:$id');
    return true;
  }

  @override
  Future<bool> setStatus(String id, int status) async {
    calls.add('setStatus:$id:$status');
    return true;
  }

  @override
  Future<bool> delete(String id) async {
    calls.add('delete:$id');
    return true;
  }
}

Future<SharedPreferences> _prefs([
  Map<String, Object> initial = const <String, Object>{},
]) async {
  SharedPreferences.setMockInitialValues(initial);
  return SharedPreferences.getInstance();
}

Widget _app(
  _FakeActions actions, {
  required SharedPreferences prefs,
  List<Task> tasks = const <Task>[],
  List<Subtask> subtasks = const <Subtask>[],
}) {
  final GoRouter router = GoRouter(
    routes: <RouteBase>[
      GoRoute(path: '/', builder: (context, state) => const SearchScreen()),
      GoRoute(
        path: '/tasks/:id',
        builder: (context, state) =>
            Scaffold(body: Text('detail:${state.pathParameters['id']}')),
      ),
    ],
  );
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      tasksProvider.overrideWith((ref) => Stream.value(tasks)),
      allSubtasksProvider.overrideWith((ref) => Stream.value(subtasks)),
      categoriesProvider.overrideWith(
        (ref) => Stream.value(const <Category>[]),
      ),
      dayClockProvider.overrideWithValue(const DayClock(dayStartHour: 4)),
      notesProvider.overrideWith((ref) => Stream.value(const <Note>[])),
      searchAttachmentsProvider.overrideWith(
        (ref) => Stream.value(const <Attachment>[]),
      ),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 6, 10)),
      taskActionsProvider.overrideWithValue(actions),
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

Future<void> _type(WidgetTester tester, String query) async {
  await tester.enterText(find.byType(TextField), query);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id');
  });

  testWidgets('sebelum mengetik: pintasan, tanpa daftar', (tester) async {
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        prefs: await _prefs(),
        tasks: <Task>[makeTask(title: 'Laporan')],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Coba cari'), findsOneWidget);
    expect(find.text('Laporan'), findsNothing);
    expect(find.byKey(const Key('search_clear')), findsNothing);
  });

  testWidgets('mengetik menyaring, termasuk tugas selesai dan subtugas', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        prefs: await _prefs(),
        tasks: <Task>[
          makeTask(id: 'a', title: 'Laporan kimia'),
          makeTask(id: 'b', title: 'Praktikum', status: TaskStatus.done),
          makeTask(id: 'c', title: 'Belanja'),
        ],
        subtasks: <Subtask>[makeSubtask(taskId: 'b', title: 'Laporan akhir')],
      ),
    );
    await tester.pumpAndSettle();

    await _type(tester, 'laporan');

    expect(find.text('Tugas (2)'), findsOneWidget);
    expect(find.text('Laporan kimia'), findsOneWidget);
    expect(find.text('Praktikum'), findsOneWidget);
    expect(find.text('Belanja'), findsNothing);
  });

  testWidgets('tanpa hasil: pesan kosong dan tombol menghapus kueri', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        prefs: await _prefs(),
        tasks: <Task>[makeTask(title: 'Laporan')],
      ),
    );
    await tester.pumpAndSettle();

    await _type(tester, 'zzz');
    expect(find.text(AppTexts.searchAllEmptyTitle), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Hapus pencarian'));
    await tester.pumpAndSettle();

    expect(find.text('Coba cari'), findsOneWidget);
    expect(find.text('zzz'), findsNothing);
  });

  testWidgets('mengetuk hasil membuka Detail', (tester) async {
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        prefs: await _prefs(),
        tasks: <Task>[makeTask(id: 'a', title: 'Laporan')],
      ),
    );
    await tester.pumpAndSettle();
    await _type(tester, 'lap');

    await tester.tap(find.text('Laporan'));
    await tester.pumpAndSettle();

    expect(find.text('detail:a'), findsOneWidget);
  });

  testWidgets('hasil tugas punya kotak centang yang menyelesaikan tugas', (
    tester,
  ) async {
    final _FakeActions actions = _FakeActions();
    await tester.pumpWidget(
      _app(
        actions,
        prefs: await _prefs(),
        tasks: <Task>[makeTask(id: 'a', title: 'Laporan')],
      ),
    );
    await tester.pumpAndSettle();
    await _type(tester, 'laporan');

    await tester.tap(find.byType(TaskCheckbox));
    await tester.pumpAndSettle();

    expect(actions.calls, <String>['setStatus:a:${TaskStatus.done}']);
    expect(find.text('detail:a'), findsNothing);
  });

  testWidgets('pencarian terakhir disimpan di perangkat dan bisa dihapus', (
    tester,
  ) async {
    final SharedPreferences prefs = await _prefs(<String, Object>{
      AppConstants.prefRecentSearches: <String>['kimia'],
    });
    await tester.pumpWidget(_app(_FakeActions(), prefs: prefs));
    await tester.pumpAndSettle();

    expect(find.text('kimia'), findsOneWidget);

    await _type(tester, 'laporan');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(prefs.getStringList(AppConstants.prefRecentSearches), <String>[
      'laporan',
      'kimia',
    ]);

    await tester.tap(find.byKey(const Key('search_clear')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppTexts.delete));
    await tester.pumpAndSettle();

    expect(prefs.getStringList(AppConstants.prefRecentSearches), isNull);
    expect(find.text('kimia'), findsNothing);
  });

  testWidgets(
    'aksesibilitas: teks 200%, tanpa overflow, target 48dp, berlabel',
    (tester) async {
      useNarrowScreenWithLargeText(tester);
      await tester.pumpWidget(
        _app(
          _FakeActions(),
          prefs: await _prefs(),
          tasks: <Task>[
            makeTask(
              id: 'a',
              title: 'Menyusun laporan praktikum kimia organik semester tiga',
              dueDate: '2026-12-05',
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      await expectAccessibleTargets(tester);

      await _type(tester, 'laporan');
      await expectAccessibleTargets(tester);
    },
  );
}
