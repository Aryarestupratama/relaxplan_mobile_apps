import 'dart:async';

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
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/data/subtask_progress.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_actions.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_checkbox.dart';
import 'package:relaxplan/features/tasks/ui/task_detail_screen.dart';
import 'package:relaxplan/features/tasks/ui/task_screen_actions.dart';
import 'package:relaxplan/features/tasks/ui/tasks_screen.dart';

import '../../a11y/a11y_helpers.dart';
import 'task_fixtures.dart';

/// Pengganti [TaskActions] yang mencatat panggilan tanpa basis data.
class _FakeActions implements TaskActions {
  @override
  Future<String?> createReturningId(TaskDraft draft) async => 'new-id';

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
  Map<String, SubtaskProgress> progress = const <String, SubtaskProgress>{},
  String? categoryId,
}) {
  final GoRouter router = GoRouter(
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (context, state) => TasksScreen(categoryId: categoryId),
      ),
      GoRoute(
        path: '/tasks/:id',
        builder: (context, state) =>
            Scaffold(body: Text('detail:${state.pathParameters['id']}')),
      ),
    ],
  );
  return ProviderScope(
    overrides: [
      tasksProvider.overrideWith((ref) => Stream.value(tasks)),
      categoriesProvider.overrideWith((ref) => Stream.value(categories)),
      subtaskProgressProvider.overrideWithValue(progress),
      dayClockProvider.overrideWithValue(const DayClock(dayStartHour: 4)),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 6, 10)),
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

Finder _field(String key) =>
    find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextField));

/// Membuka formulir tugas seperti tombol "+" di navigasi bawah (TASK-P072):
/// tombol itu bukan bagian layar Tugas lagi.
Future<void> _openForm(WidgetTester tester, {Task? task}) async {
  unawaited(openTaskForm(tester.element(find.byType(TasksScreen)), task: task));
  await tester.pumpAndSettle();
}

/// Mencentang "Selesai" di filter status lalu menerapkannya.
Future<void> _showDone(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('list_status_filter')));
  await tester.pumpAndSettle();
  await _tapVisible(
    tester,
    find.widgetWithText(CheckboxListTile, AppTexts.kanbanDone),
  );
  await _tapVisible(tester, find.byKey(const Key('list_filter_apply')));
}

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
    // Hanya aksi pada keadaan kosong; tombol "+" ada di navigasi bawah.
    expect(find.text('Tambah tugas'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
  });

  testWidgets('tugas belum selesai tampil; Selesai tampil lewat filter', (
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
    expect(find.text('Tugas beres'), findsNothing);

    await _showDone(tester);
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

    await _openForm(tester);
    expect(find.byKey(const Key('task_title_field')), findsOneWidget);

    // Kosong: galat tampil dan tidak ada yang disimpan.
    await _tapVisible(tester, find.byKey(const Key('task_save_button')));
    expect(find.text('Tulis nama tugasnya dulu, ya.'), findsOneWidget);
    expect(actions.calls, isEmpty);

    // Isi nama dan estimasi, lalu simpan.
    await tester.enterText(_field('task_title_field'), 'Laporan');
    // Estimasi dipilih di sub-sheet yang dibuka chip "Estimasi".
    await _tapVisible(tester, find.byKey(const Key('task_estimate_chip')));
    await _tapVisible(tester, find.byKey(const Key('task_estimate_quick_120')));
    await _tapVisible(tester, find.byKey(const Key('task_estimate_done')));
    await _tapVisible(tester, find.byKey(const Key('task_save_button')));

    expect(actions.calls, <String>['create']);
    expect(actions.lastDraft?.title, 'Laporan');
    expect(actions.lastDraft?.estimateMinutes, 120);
    expect(actions.lastDraft?.priority, TaskPriority.medium);
    expect(find.text('Tugas ditambahkan.'), findsOneWidget);
  });

  testWidgets('mengetuk kartu membuka detail tugas', (tester) async {
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        tasks: <Task>[makeTask(id: 'a', title: 'Tugas aktif')],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tugas aktif'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(TaskDetailScreen), findsOneWidget);
  });

  testWidgets('kartu menampilkan kemajuan subtugas', (tester) async {
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        tasks: <Task>[makeTask(id: 'a', title: 'Tugas aktif')],
        progress: const <String, SubtaskProgress>{
          'a': SubtaskProgress(done: 1, total: 4),
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1/4 subtugas'), findsOneWidget);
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

    await _openForm(tester);
    await _tapVisible(tester, find.byKey(const Key('task_category_chip')));

    expect(find.text(AppTexts.categoryNewTitle), findsOneWidget);
    expect(find.text('Kuliah'), findsWidgets);
  });

  testWidgets('dengan categoryId hanya memuat tugas kategori itu', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        categoryId: 'c1',
        categories: <Category>[makeCategory(id: 'c1', name: 'Kuliah')],
        tasks: <Task>[
          makeTask(id: 'a', title: 'Tugas kuliah', categoryId: 'c1'),
          makeTask(id: 'b', title: 'Tugas lain', categoryId: 'c2'),
          makeTask(id: 'c', title: 'Tugas tanpa kategori'),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tugas kuliah'), findsOneWidget);
    expect(find.text('Tugas lain'), findsNothing);
    expect(find.text('Tugas tanpa kategori'), findsNothing);
    // Judul bar atas memakai nama kategori, bukan "Tugas".
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('Kuliah')),
      findsOneWidget,
    );
  });

  testWidgets(
    'aksesibilitas: teks 200%, tanpa overflow, target 48dp, berlabel',
    (tester) async {
      useNarrowScreenWithLargeText(tester);
      await tester.pumpWidget(
        _app(
          _FakeActions(),
          tasks: <Task>[
            makeTask(
              id: 'a',
              title: 'Menyusun laporan praktikum kimia organik semester tiga',
              categoryId: 'c1',
              priority: TaskPriority.high,
              dueDate: '2026-12-06',
              dueTime: '14:00',
              estimateMinutes: 90,
            ),
            makeTask(id: 'b', title: 'Tugas terlambat', dueDate: '2026-12-04'),
            makeTask(id: 'c', title: 'Tugas beres', status: TaskStatus.done),
          ],
          categories: <Category>[makeCategory()],
          progress: const <String, SubtaskProgress>{
            'a': SubtaskProgress(done: 2, total: 5),
          },
        ),
      );
      await tester.pumpAndSettle();
      await _showDone(tester);

      await expectAccessibleTargets(tester);
    },
  );
  group('pengingat per tugas (mockup 10 dan 11)', () {
    Task dated({String? reminderOffsets}) => makeTask(
      id: 'a',
      title: 'Tugas aktif',
      dueDate: '2026-12-09',
      dueTime: '16:00',
      reminderOffsets: reminderOffsets,
    );

    testWidgets('memilih pilihan lalu Selesai: chip dan draf terisi', (
      tester,
    ) async {
      final _FakeActions actions = _FakeActions();
      final Task task = dated();
      await tester.pumpWidget(_app(actions, tasks: <Task>[task]));
      await tester.pumpAndSettle();

      await _openForm(tester, task: task);
      await _tapVisible(tester, find.byKey(const Key('task_due_date_pill')));
      expect(find.text('Tenggat dan pengingat'), findsOneWidget);
      await _tapVisible(
        tester,
        find.byKey(const Key('task_reminder_option_30')),
      );
      await _tapVisible(tester, find.byKey(const Key('task_due_sheet_done')));

      // Formulir ubah meringkas tanggal, jam, dan pengingat dalam satu baris.
      expect(find.textContaining('30 menit sebelum'), findsOneWidget);
      await _tapVisible(tester, find.byKey(const Key('task_save_button')));
      expect(actions.lastDraft?.reminderOffsets, '30');
    });

    testWidgets('mengetuk pilihan yang aktif kembali ke pengaturan global', (
      tester,
    ) async {
      final _FakeActions actions = _FakeActions();
      final Task task = dated(reminderOffsets: '60');
      await tester.pumpWidget(_app(actions, tasks: <Task>[task]));
      await tester.pumpAndSettle();

      await _openForm(tester, task: task);
      // Formulir ubah meringkas tanggal, jam, dan pengingat dalam satu baris.
      expect(find.textContaining('1 jam sebelum'), findsOneWidget);
      await _tapVisible(tester, find.byKey(const Key('task_due_date_pill')));
      await _tapVisible(
        tester,
        find.byKey(const Key('task_reminder_option_60')),
      );
      await _tapVisible(tester, find.byKey(const Key('task_due_sheet_done')));

      expect(find.text('1 jam sebelum'), findsNothing);
      await _tapVisible(tester, find.byKey(const Key('task_save_button')));
      expect(actions.lastDraft?.reminderOffsets, isNull);
    });

    testWidgets('panah kembali membuang perubahan di sheet', (tester) async {
      final _FakeActions actions = _FakeActions();
      final Task task = dated();
      await tester.pumpWidget(_app(actions, tasks: <Task>[task]));
      await tester.pumpAndSettle();

      await _openForm(tester, task: task);
      await _tapVisible(tester, find.byKey(const Key('task_due_date_pill')));
      await _tapVisible(
        tester,
        find.byKey(const Key('task_reminder_option_30')),
      );
      await _tapVisible(tester, find.byKey(const Key('task_due_sheet_back')));

      expect(find.text('30 menit sebelum'), findsNothing);
      await _tapVisible(tester, find.byKey(const Key('task_save_button')));
      expect(actions.lastDraft?.reminderOffsets, isNull);
    });

    testWidgets('tanpa tanggal, pilihan pengingat tidak bisa dipilih', (
      tester,
    ) async {
      final _FakeActions actions = _FakeActions();
      await tester.pumpWidget(_app(actions));
      await tester.pumpAndSettle();

      await _openForm(tester);
      await tester.enterText(_field('task_title_field'), 'Laporan');
      await _tapVisible(tester, find.byKey(const Key('task_due_date_pill')));
      expect(
        find.text('Pilih tanggal dulu agar pengingat bisa diatur.'),
        findsOneWidget,
      );
      await _tapVisible(
        tester,
        find.byKey(const Key('task_reminder_option_30')),
      );
      await _tapVisible(tester, find.byKey(const Key('task_due_sheet_done')));
      await _tapVisible(tester, find.byKey(const Key('task_save_button')));

      expect(actions.lastDraft?.reminderOffsets, isNull);
    });

    testWidgets('chip Prioritas membuka pilihan dan menyimpan hasilnya', (
      tester,
    ) async {
      final _FakeActions actions = _FakeActions();
      await tester.pumpWidget(_app(actions));
      await tester.pumpAndSettle();

      await _openForm(tester);
      await tester.enterText(_field('task_title_field'), 'Laporan');
      await _tapVisible(tester, find.byKey(const Key('task_priority_chip')));
      await _tapVisible(
        tester,
        find.byKey(Key('task_priority_option_${TaskPriority.high}')),
      );
      await _tapVisible(tester, find.byKey(const Key('task_sub_sheet_done')));
      await _tapVisible(tester, find.byKey(const Key('task_save_button')));

      expect(actions.lastDraft?.priority, TaskPriority.high);
    });
  });

  group('blok waktu (TASK-P072)', () {
    testWidgets('tanpa tenggat, isian blok waktu tidak tampil', (tester) async {
      await tester.pumpWidget(
        _app(
          _FakeActions(),
          tasks: <Task>[makeTask(id: 'a', title: 'Tugas aktif')],
        ),
      );
      await tester.pumpAndSettle();

      await _openForm(tester);

      expect(find.byKey(const Key('task_due_date_pill')), findsOneWidget);
      expect(find.byKey(const Key('task_start_time_pill')), findsNothing);
      expect(find.byKey(const Key('task_end_time_pill')), findsNothing);
    });

    testWidgets('tugas dengan blok: nilai tampil dan ikut tersimpan', (
      tester,
    ) async {
      final _FakeActions actions = _FakeActions();
      final Task task = makeTask(
        id: 'a',
        title: 'Tugas aktif',
        dueDate: '2026-12-09',
        startTime: '09:00',
        endTime: '10:30',
      );
      await tester.pumpWidget(_app(actions, tasks: <Task>[task]));
      await tester.pumpAndSettle();

      await _openForm(tester, task: task);
      expect(find.text('Rab, 9 Des, 09.00 - 10.30'), findsOneWidget);

      await _tapVisible(tester, find.byKey(const Key('task_save_button')));

      expect(actions.calls, <String>['update:a']);
      expect(actions.lastDraft?.startTime, '09:00');
      expect(actions.lastDraft?.endTime, '10:30');
    });

    testWidgets('jam selesai sebelum jam mulai: galat ramah, tidak disimpan', (
      tester,
    ) async {
      final _FakeActions actions = _FakeActions();
      final Task task = makeTask(
        id: 'a',
        title: 'Tugas aktif',
        dueDate: '2026-12-09',
        startTime: '10:00',
        endTime: '09:00',
      );
      await tester.pumpWidget(_app(actions, tasks: <Task>[task]));
      await tester.pumpAndSettle();

      await _openForm(tester, task: task);
      await _tapVisible(tester, find.byKey(const Key('task_save_button')));

      expect(find.text('Jam selesai harus setelah jam mulai.'), findsOneWidget);
      expect(actions.calls, isEmpty);
    });

    testWidgets('Hapus blok waktu mengosongkan kedua jam', (tester) async {
      final _FakeActions actions = _FakeActions();
      final Task task = makeTask(
        id: 'a',
        title: 'Tugas aktif',
        dueDate: '2026-12-09',
        startTime: '09:00',
        endTime: '10:30',
      );
      await tester.pumpWidget(_app(actions, tasks: <Task>[task]));
      await tester.pumpAndSettle();

      await _openForm(tester, task: task);
      await _tapVisible(tester, find.byKey(const Key('task_block_chip')));
      await _tapVisible(
        tester,
        find.byKey(const Key('task_clear_block_button')),
      );
      expect(find.text('09.00'), findsNothing);
      expect(find.text('Jam mulai'), findsOneWidget);
      expect(find.byKey(const Key('task_clear_block_button')), findsNothing);

      await _tapVisible(tester, find.byKey(const Key('task_save_button')));

      expect(actions.lastDraft?.startTime, isNull);
      expect(actions.lastDraft?.endTime, isNull);
    });

    testWidgets('Hapus tenggat ikut mengosongkan blok waktu', (tester) async {
      final _FakeActions actions = _FakeActions();
      final Task task = makeTask(
        id: 'a',
        title: 'Tugas aktif',
        dueDate: '2026-12-09',
        startTime: '09:00',
        endTime: '10:30',
      );
      await tester.pumpWidget(_app(actions, tasks: <Task>[task]));
      await tester.pumpAndSettle();

      await _openForm(tester, task: task);
      // Hapus tenggat ada di sheet Tenggat dan pengingat (mockup 11).
      await _tapVisible(tester, find.byKey(const Key('task_due_date_pill')));
      await _tapVisible(tester, find.byKey(const Key('task_due_sheet_clear')));
      await _tapVisible(tester, find.byKey(const Key('task_due_sheet_done')));
      expect(find.byKey(const Key('task_start_time_pill')), findsNothing);

      await _tapVisible(tester, find.byKey(const Key('task_save_button')));

      expect(actions.lastDraft?.dueDate, isNull);
      expect(actions.lastDraft?.startTime, isNull);
      expect(actions.lastDraft?.endTime, isNull);
    });
  });

  group('selaras mockup 8 (TASK-P083)', () {
    testWidgets('pil tenggat memakai tanggal singkat tanpa tahun dan jam', (
      tester,
    ) async {
      final Task task = makeTask(
        id: 'a',
        title: 'Tugas aktif',
        dueDate: '2026-12-09',
        dueTime: '16:00',
      );
      await tester.pumpWidget(_app(_FakeActions(), tasks: <Task>[task]));
      await tester.pumpAndSettle();

      await _openForm(tester, task: task);

      expect(find.text('Rab, 9 Des, 16.00'), findsOneWidget);
    });

    testWidgets('Tanpa kategori berada setelah kategori', (tester) async {
      await tester.pumpWidget(
        _app(
          _FakeActions(),
          tasks: <Task>[makeTask(id: 'a', title: 'Tugas aktif')],
          categories: <Category>[makeCategory()],
        ),
      );
      await tester.pumpAndSettle();

      await _openForm(tester);
      await _tapVisible(tester, find.byKey(const Key('task_category_chip')));

      // Sheet pilihan berada di atas formulir; daftarnya vertikal.
      final Finder picker = find.byType(BottomSheet).last;
      final Finder category = find.descendant(
        of: picker,
        matching: find.text('Kuliah'),
      );
      final Finder create = find.descendant(
        of: picker,
        matching: find.text(AppTexts.categoryNewTitle),
      );
      expect(
        tester.getTopLeft(category).dy,
        lessThan(tester.getTopLeft(create).dy),
      );
    });

    testWidgets('Detail tambahan: estimasi dan catatan membuka sub-sheet', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          _FakeActions(),
          tasks: <Task>[makeTask(id: 'a', title: 'Tugas aktif')],
        ),
      );
      await tester.pumpAndSettle();

      await _openForm(tester);
      expect(find.byKey(const Key('task_estimate_value')), findsNothing);

      await _tapVisible(tester, find.byKey(const Key('task_estimate_chip')));
      expect(find.byKey(const Key('task_estimate_value')), findsOneWidget);
      await _tapVisible(tester, find.byKey(const Key('task_estimate_back')));

      await _tapVisible(tester, find.byKey(const Key('task_note_chip')));
      expect(find.byKey(const Key('task_note_field')), findsOneWidget);
    });

    testWidgets('tugas dengan estimasi menampilkan nilainya di chip', (
      tester,
    ) async {
      final Task task = makeTask(
        id: 'a',
        title: 'Tugas aktif',
        estimateMinutes: 90,
      );
      await tester.pumpWidget(_app(_FakeActions(), tasks: <Task>[task]));
      await tester.pumpAndSettle();

      await _openForm(tester, task: task);

      // Kartu tugas di belakang formulir memuat teks yang sama.
      expect(
        find.descendant(
          of: find.byKey(const Key('task_estimate_section')),
          matching: find.text('1 jam 30 mnt'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('Bagi dengan AI berada di kiri Simpan', (tester) async {
      await tester.pumpWidget(
        _app(
          _FakeActions(),
          tasks: <Task>[makeTask(id: 'a', title: 'Tugas aktif')],
        ),
      );
      await tester.pumpAndSettle();

      await _openForm(tester);

      expect(
        tester.getTopLeft(find.byKey(const Key('task_split_button'))).dx,
        lessThan(
          tester.getTopLeft(find.byKey(const Key('task_save_button'))).dx,
        ),
      );
    });

    testWidgets('formulir ubah menawarkan tambah subtugas', (tester) async {
      final Task task = makeTask(id: 'a', title: 'Tugas aktif');
      await tester.pumpWidget(_app(_FakeActions(), tasks: <Task>[task]));
      await tester.pumpAndSettle();

      await _openForm(tester, task: task);

      expect(find.byKey(const Key('task_inline_add_subtask')), findsOneWidget);
    });

    testWidgets(
      'subtugas: yang ditambahkan dan yang masih diketik ikut draft',
      (tester) async {
        final _FakeActions actions = _FakeActions();
        await tester.pumpWidget(
          _app(
            actions,
            tasks: <Task>[makeTask(id: 'a', title: 'Tugas aktif')],
          ),
        );
        await tester.pumpAndSettle();

        await _openForm(tester);
        await tester.enterText(_field('task_title_field'), 'Laporan');
        await _tapVisible(
          tester,
          find.byKey(const Key('task_add_subtask_link')),
        );
        await tester.enterText(
          find.byKey(const Key('task_subtask_sheet_field')),
          'Kumpulkan referensi',
        );
        await _tapVisible(
          tester,
          find.byKey(const Key('task_subtask_sheet_add')),
        );
        expect(find.text('Kumpulkan referensi'), findsOneWidget);

        // Belum ditekan tambah: ikut masuk saat Selesai.
        await tester.enterText(
          find.byKey(const Key('task_subtask_sheet_field')),
          'Susun kerangka',
        );
        await _tapVisible(tester, find.byKey(const Key('task_subtasks_done')));
        expect(find.text('2 subtugas'), findsOneWidget);
        await _tapVisible(tester, find.byKey(const Key('task_save_button')));

        expect(actions.calls, <String>['create']);
        expect(actions.lastDraft?.subtasks, <String>[
          'Kumpulkan referensi',
          'Susun kerangka',
        ]);
      },
    );

    testWidgets('subtugas kosong: galat ramah dan tidak ditambahkan', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          _FakeActions(),
          tasks: <Task>[makeTask(id: 'a', title: 'Tugas aktif')],
        ),
      );
      await tester.pumpAndSettle();

      await _openForm(tester);
      await _tapVisible(tester, find.byKey(const Key('task_add_subtask_link')));
      await _tapVisible(
        tester,
        find.byKey(const Key('task_subtask_sheet_add')),
      );

      expect(find.text('Tulis nama subtugasnya dulu, ya.'), findsOneWidget);
      expect(find.byKey(const Key('task_subtask_item_0')), findsNothing);
    });

    testWidgets('subtugas sementara bisa dihapus sebelum disimpan', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          _FakeActions(),
          tasks: <Task>[makeTask(id: 'a', title: 'Tugas aktif')],
        ),
      );
      await tester.pumpAndSettle();

      await _openForm(tester);
      await _tapVisible(tester, find.byKey(const Key('task_add_subtask_link')));
      await tester.enterText(
        find.byKey(const Key('task_subtask_sheet_field')),
        'Satu',
      );
      await _tapVisible(
        tester,
        find.byKey(const Key('task_subtask_sheet_add')),
      );
      expect(find.byKey(const Key('task_subtask_item_0')), findsOneWidget);

      await _tapVisible(tester, find.byTooltip('Hapus subtugas: Satu'));

      expect(find.byKey(const Key('task_subtask_item_0')), findsNothing);
    });
  });
}
