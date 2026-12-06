import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_actions.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_checkbox.dart';
import 'package:relaxplan/features/tasks/ui/tasks_screen.dart';

import 'task_fixtures.dart';

/// Pengganti [TaskActions] yang mencatat panggilan tanpa basis data.
class _FakeActions implements TaskActions {
  final List<String> calls = <String>[];
  TaskDraft? lastDraft;
  int? lastStatus;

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
    lastStatus = status;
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

Widget _app(
  _FakeActions actions, {
  List<Task> tasks = const <Task>[],
  List<Category> categories = const <Category>[],
}) {
  return ProviderScope(
    overrides: [
      tasksProvider.overrideWith((ref) => Stream.value(tasks)),
      categoriesProvider.overrideWith((ref) => Stream.value(categories)),
      dayClockProvider.overrideWithValue(const DayClock(dayStartHour: 4)),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 6, 10)),
      taskActionsProvider.overrideWithValue(actions),
    ],
    child: MaterialApp(
      theme: RbTheme.light(),
      locale: const Locale('id'),
      supportedLocales: const <Locale>[Locale('id')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const TasksScreen(),
    ),
  );
}

Finder _field(String key) =>
    find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextField));

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id');
  });

  testWidgets('daftar kosong menampilkan keadaan kosong dan aksi tambah', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_FakeActions()));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada tugas'), findsOneWidget);
    expect(find.text('Tambah tugas'), findsNWidgets(2)); // aksi + tombol
  });

  testWidgets('tugas belum selesai tampil; grup Selesai terlipat', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        tasks: <Task>[
          makeTask(id: 'a', title: 'Tugas aktif'),
          makeTask(id: 'b', title: 'Tugas beres', status: TaskStatus.done),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tugas aktif'), findsOneWidget);
    expect(find.text('Selesai (1)'), findsOneWidget);
    expect(find.text('Tugas beres'), findsNothing);

    await tester.tap(find.text('Selesai (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Tugas beres'), findsOneWidget);
  });

  testWidgets('menyelesaikan tugas: ada konfirmasi dan bisa dibatalkan', (
    tester,
  ) async {
    final _FakeActions actions = _FakeActions();
    await tester.pumpWidget(
      _app(
        actions,
        tasks: <Task>[makeTask(id: 'a', title: 'Tugas aktif')],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(TaskCheckbox));
    await tester.pumpAndSettle();

    expect(actions.calls, <String>['setStatus:a:${TaskStatus.done}']);
    expect(find.text('Kerja bagus! Satu tugas selesai.'), findsOneWidget);

    await tester.tap(find.text('Batalkan'));
    await tester.pumpAndSettle();
    expect(actions.calls.last, 'setStatus:a:${TaskStatus.todo}');
  });

  testWidgets('tambah tugas: validasi lalu simpan', (tester) async {
    final _FakeActions actions = _FakeActions();
    await tester.pumpWidget(
      _app(
        actions,
        tasks: <Task>[makeTask(id: 'a', title: 'Tugas aktif')],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Nama tugas'), findsOneWidget);

    // Kosong: galat tampil dan tidak ada yang disimpan.
    await _tapVisible(tester, find.byKey(const Key('task_save_button')));
    expect(find.text('Tulis nama tugasnya dulu, ya.'), findsOneWidget);
    expect(actions.calls, isEmpty);

    // Isi nama dan estimasi, lalu simpan.
    await tester.enterText(_field('task_title_field'), 'Laporan');
    await tester.enterText(_field('task_estimate_field'), '45');
    await _tapVisible(tester, find.byKey(const Key('task_save_button')));

    expect(actions.calls, <String>['create']);
    expect(actions.lastDraft?.title, 'Laporan');
    expect(actions.lastDraft?.estimateMinutes, 45);
    expect(actions.lastDraft?.priority, TaskPriority.medium);
    expect(find.text('Tugas ditambahkan.'), findsOneWidget);
  });

  testWidgets('ubah tugas: isian terisi dan status berubah dikirim', (
    tester,
  ) async {
    final _FakeActions actions = _FakeActions();
    await tester.pumpWidget(
      _app(
        actions,
        tasks: <Task>[makeTask(id: 'a', title: 'Tugas aktif')],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tugas aktif'));
    await tester.pumpAndSettle();

    expect(find.text('Ubah tugas'), findsOneWidget);
    expect(
      tester.widget<TextField>(_field('task_title_field')).controller?.text,
      'Tugas aktif',
    );

    await _tapVisible(tester, find.text('Dikerjakan'));
    await _tapVisible(tester, find.byKey(const Key('task_save_button')));

    expect(actions.calls, <String>['update:a']);
    expect(actions.lastStatus, TaskStatus.doing);
    expect(find.text('Perubahan tersimpan.'), findsOneWidget);
  });

  testWidgets('hapus tugas meminta konfirmasi lebih dulu', (tester) async {
    final _FakeActions actions = _FakeActions();
    await tester.pumpWidget(
      _app(
        actions,
        tasks: <Task>[makeTask(id: 'a', title: 'Tugas aktif')],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tugas aktif'));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.byKey(const Key('task_delete_button')));

    expect(find.text('Hapus tugas ini?'), findsOneWidget);
    expect(actions.calls, isEmpty);

    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();

    expect(actions.calls, <String>['delete:a']);
    expect(find.text('Tugas dihapus.'), findsOneWidget);
  });

  testWidgets('pemilih kategori memuat Tanpa kategori dan kategori lokal', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        tasks: <Task>[makeTask(id: 'a', title: 'Tugas aktif')],
        categories: <Category>[makeCategory()],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('Tanpa kategori'), findsWidgets);
    expect(find.text('Kuliah'), findsWidgets);
  });
}
