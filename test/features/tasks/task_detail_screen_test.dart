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
import 'package:relaxplan/features/notes/state/note_providers.dart';
import 'package:relaxplan/features/planner/state/plan_title_provider.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/subtask_actions.dart';
import 'package:relaxplan/features/tasks/state/task_actions.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/shared/widgets/progress_ring.dart';
import 'package:relaxplan/features/tasks/ui/task_checkbox.dart';
import 'package:relaxplan/features/tasks/ui/task_detail_screen.dart';

import '../../a11y/a11y_helpers.dart';
import 'task_fixtures.dart';

Note _note(
  String id,
  String topic, {
  String? taskId,
  String date = '2026-12-03',
}) => Note(
  id: id,
  taskId: taskId,
  noteDate: date,
  topic: topic,
  isPinned: false,
  createdAt: '2026-12-03T01:00:00.000Z',
  updatedAt: '2026-12-03T01:00:00.000Z',
  isDeleted: false,
);

class _FakeTaskActions implements TaskActions {
  @override
  Future<String?> createReturningId(TaskDraft draft) async => 'new-id';

  final List<String> calls = <String>[];
  int? lastStatus;

  @override
  Future<bool> create(TaskDraft draft) async => true;

  @override
  Future<bool> update(String id, TaskDraft draft, {int? status}) async {
    calls.add('update:$id');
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

class _FakeSubtaskActions implements SubtaskActions {
  final List<String> calls = <String>[];
  SubtaskAddResult addResult = SubtaskAddResult.added;

  @override
  Future<SubtaskAddResult> add(String taskId, String title) async {
    calls.add('add:$taskId:$title');
    return addResult;
  }

  @override
  Future<bool> setDone(String id, {required bool done}) async {
    calls.add('setDone:$id:$done');
    return true;
  }

  @override
  Future<bool> delete(String id) async {
    calls.add('delete:$id');
    return true;
  }
}

Widget _app({
  required Task? task,
  List<Subtask> subtasks = const <Subtask>[],
  required _FakeTaskActions taskActions,
  required _FakeSubtaskActions subtaskActions,
  String? planTitle,
  List<Note> notes = const <Note>[],
}) {
  final GoRouter router = GoRouter(
    initialLocation: '/tasks/t1',
    routes: <RouteBase>[
      GoRoute(
        path: '/tasks/:id',
        builder: (context, state) =>
            TaskDetailScreen(taskId: state.pathParameters['id'] ?? ''),
      ),
    ],
  );
  return ProviderScope(
    overrides: [
      taskByIdProvider('t1').overrideWith((ref) => Stream.value(task)),
      subtasksOfTaskProvider('t1')
          .overrideWith((ref) => Stream.value(subtasks)),
      planTitleProvider('p1').overrideWith((ref) => Stream.value(planTitle)),
      notesProvider.overrideWith((ref) => Stream.value(notes)),
      categoriesProvider.overrideWith(
        (ref) => Stream.value(<Category>[makeCategory()]),
      ),
      dayClockProvider.overrideWithValue(const DayClock(dayStartHour: 4)),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 6, 10)),
      taskActionsProvider.overrideWithValue(taskActions),
      subtaskActionsProvider.overrideWithValue(subtaskActions),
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

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _field(String key) =>
    find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextField));

void main() {
  late _FakeTaskActions taskActions;
  late _FakeSubtaskActions subtaskActions;

  setUpAll(() async {
    await initializeDateFormatting('id');
  });

  setUp(() {
    taskActions = _FakeTaskActions();
    subtaskActions = _FakeSubtaskActions();
  });

  Future<void> pump(
    WidgetTester tester, {
    Task? task,
    List<Subtask> subtasks = const <Subtask>[],
    String? planTitle,
    List<Note> notes = const <Note>[],
  }) async {
    await tester.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      _app(
        task: task,
        subtasks: subtasks,
        taskActions: taskActions,
        subtaskActions: subtaskActions,
        planTitle: planTitle,
        notes: notes,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('menampilkan judul, deskripsi, kategori, dan estimasi', (
    tester,
  ) async {
    await pump(
      tester,
      task: Task(
        id: 't1',
        categoryId: 'c1',
        source: 'manual',
        title: 'Laporan praktikum',
        description: 'Bab 1 sampai 3',
        priority: TaskPriority.high,
        status: TaskStatus.todo,
        estimateMinutes: 90,
        createdAt: '2026-12-06T01:00:00.000Z',
        updatedAt: '2026-12-06T01:00:00.000Z',
        isDeleted: false,
      ),
    );

    expect(find.text('Laporan praktikum'), findsOneWidget);
    expect(find.text('Bab 1 sampai 3'), findsOneWidget);
    expect(find.text('Kuliah'), findsOneWidget);
    expect(find.text('Estimasi 1 jam 30 mnt'), findsOneWidget);
  });

  testWidgets('tugas tidak ditemukan menampilkan keadaan kosong', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('Tugas tidak ditemukan'), findsOneWidget);
    expect(find.byKey(const Key('task_detail_edit_button')), findsNothing);
  });

  testWidgets('tanpa subtugas: ada ajakan dan isian tambah', (tester) async {
    await pump(tester, task: makeTask(id: 't1'));

    expect(find.textContaining('Belum ada subtugas'), findsOneWidget);
    expect(find.byKey(const Key('task_detail_add_subtask')), findsOneWidget);
  });

  testWidgets('subtugas tampil dengan hitungan dan dapat dicentang', (
    tester,
  ) async {
    await pump(
      tester,
      task: makeTask(id: 't1'),
      subtasks: <Subtask>[
        makeSubtask(id: 's1', title: 'Cari referensi', done: true),
        makeSubtask(id: 's2', title: 'Tulis ringkasan', sortOrder: 1),
      ],
    );

    expect(find.text('Cari referensi'), findsOneWidget);
    expect(find.text('Tulis ringkasan'), findsOneWidget);
    expect(find.text('1/2'), findsOneWidget);

    await _tapVisible(tester, find.byType(TaskCheckbox).last);
    expect(subtaskActions.calls, <String>['setDone:s2:true']);

    await _tapVisible(tester, find.byType(TaskCheckbox).first);
    expect(subtaskActions.calls.last, 'setDone:s1:false');
  });

  testWidgets('menghapus subtugas memanggil aksi dan memberi umpan balik', (
    tester,
  ) async {
    await pump(
      tester,
      task: makeTask(id: 't1'),
      subtasks: <Subtask>[makeSubtask(id: 's1', title: 'Cari referensi')],
    );

    await tester.longPress(find.text('Cari referensi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();

    expect(subtaskActions.calls, <String>['delete:s1']);
    expect(find.text('Subtugas dihapus.'), findsOneWidget);
  });

  testWidgets('menambah subtugas: validasi lalu simpan dan isian dikosongkan', (
    tester,
  ) async {
    await pump(tester, task: makeTask(id: 't1'));

    await _tapVisible(tester, find.byKey(const Key('task_detail_add_subtask')));
    await _tapVisible(tester, find.byKey(const Key('subtask_add_button')));
    expect(find.text('Tulis nama subtugasnya dulu, ya.'), findsOneWidget);
    expect(subtaskActions.calls, isEmpty);

    await tester.enterText(_field('subtask_add_field'), 'Cari referensi');
    await _tapVisible(tester, find.byKey(const Key('subtask_add_button')));

    expect(subtaskActions.calls, <String>['add:t1:Cari referensi']);
    expect(
      tester.widget<TextField>(_field('subtask_add_field')).controller?.text,
      isEmpty,
    );
  });

  testWidgets('gagal menambah: pesan ramah tampil dan ketikan dipertahankan', (
    tester,
  ) async {
    subtaskActions.addResult = SubtaskAddResult.failed;
    await pump(tester, task: makeTask(id: 't1'));

    await _tapVisible(tester, find.byKey(const Key('task_detail_add_subtask')));
    await tester.enterText(_field('subtask_add_field'), 'Cari referensi');
    await _tapVisible(tester, find.byKey(const Key('subtask_add_button')));

    expect(
      find.text('Ada yang belum berjalan. Coba lagi, ya.'),
      findsOneWidget,
    );
    expect(
      tester.widget<TextField>(_field('subtask_add_field')).controller?.text,
      'Cari referensi',
    );
  });

  testWidgets('sudah 20 subtugas: isian tambah diganti keterangan batas', (
    tester,
  ) async {
    await pump(
      tester,
      task: makeTask(id: 't1'),
      subtasks: <Subtask>[
        for (int i = 0; i < 20; i++)
          makeSubtask(id: 's$i', title: 'Langkah $i', sortOrder: i),
      ],
    );

    expect(find.byKey(const Key('subtask_add_field')), findsNothing);
    expect(find.textContaining('sampai 20 subtugas'), findsOneWidget);
  });

  testWidgets('mengubah status ke Selesai memberi konfirmasi dan Batalkan', (
    tester,
  ) async {
    await pump(
      tester,
      task: makeTask(id: 't1', status: TaskStatus.doing),
    );

    await _tapVisible(tester, find.byKey(const Key('task_detail_done_button')));

    expect(taskActions.calls, <String>['setStatus:t1:${TaskStatus.done}']);
    expect(find.text('Kerja bagus! Satu tugas selesai.'), findsOneWidget);

    await tester.tap(find.text('Batalkan'));
    await tester.pumpAndSettle();
    expect(taskActions.calls.last, 'setStatus:t1:${TaskStatus.doing}');
  });

  group('selaras mockup 12 (Detail tugas)', () {
    testWidgets('kepala: titik kategori dan judul, tanpa cincin progres', (
      tester,
    ) async {
      await pump(
        tester,
        task: makeTask(id: 't1', title: 'Olah data', categoryId: 'c1'),
        subtasks: <Subtask>[
          makeSubtask(id: 's1', title: 'A', done: true),
          makeSubtask(id: 's2', title: 'B', sortOrder: 1),
        ],
      );

      final Finder hero = find.byKey(const Key('task_detail_hero'));
      expect(
        find.descendant(of: hero, matching: find.text('Olah data')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: hero, matching: find.text('Kuliah')),
        findsOneWidget,
      );
      expect(find.byType(ProgressRing), findsNothing);
      expect(find.text('50%'), findsNothing);
      expect(find.text('1/2'), findsOneWidget);
    });

    testWidgets('Bagian dari tampil untuk tugas hasil rencana', (tester) async {
      await pump(
        tester,
        task: makeTask(id: 't1', planId: 'p1', source: 'ai'),
        planTitle: 'Laporan Praktikum',
      );
      expect(find.text('Bagian dari: Laporan Praktikum'), findsOneWidget);
      // Tanpa baris Ingatkan, tanda "Dari AI" tetap terlihat.
      expect(find.text('Dari AI'), findsOneWidget);
    });

    testWidgets('baris Tanggal, Waktu, dan Prioritas', (tester) async {
      await pump(
        tester,
        task: makeTask(
          id: 't1',
          dueDate: '2026-12-04',
          startTime: '10:30',
          endTime: '12:30',
        ),
      );
      expect(find.byKey(const Key('task_detail_date')), findsOneWidget);
      expect(find.text('Jum, 4 Des · 10.30 - 12.30'), findsOneWidget);
      expect(find.byKey(const Key('task_detail_priority')), findsOneWidget);
      expect(find.text('Sedang'), findsOneWidget);
    });

    testWidgets('baris Ingatkan dengan tanda Dari AI', (tester) async {
      await pump(
        tester,
        task: makeTask(
          id: 't1',
          dueDate: '2026-12-04',
          reminderOffsets: '30',
          source: 'ai',
        ),
      );
      expect(find.byKey(const Key('task_detail_remind')), findsOneWidget);
      expect(find.text('Ingatkan 30 menit sebelum'), findsOneWidget);
      expect(find.text('Dari AI'), findsOneWidget);
    });

    testWidgets('tanpa pengingat tugas tidak ada baris Ingatkan', (
      tester,
    ) async {
      await pump(
        tester,
        task: makeTask(id: 't1', dueDate: '2026-12-04'),
      );
      expect(find.byKey(const Key('task_detail_remind')), findsNothing);
    });

    testWidgets('tanpa tenggat dan jam tidak ada baris Tanggal dan Waktu', (
      tester,
    ) async {
      await pump(tester, task: makeTask(id: 't1'));
      expect(find.byKey(const Key('task_detail_date')), findsNothing);
      expect(find.byKey(const Key('task_detail_time')), findsNothing);
    });

    testWidgets(
      'Catatan belajar: hanya catatan tugas ini, plus tautan tambah',
      (tester) async {
        await pump(
          tester,
          task: makeTask(id: 't1'),
          notes: <Note>[
            _note('n1', 'Konsep termodinamika bab 3', taskId: 't1'),
            _note('n2', 'Catatan tugas lain', taskId: 't2'),
          ],
        );
        expect(find.text('Catatan belajar'), findsOneWidget);
        expect(find.text('Konsep termodinamika bab 3'), findsOneWidget);
        expect(find.text('3 Des'), findsOneWidget);
        expect(find.text('Catatan tugas lain'), findsNothing);
        expect(find.byKey(const Key('task_detail_add_note')), findsOneWidget);
      },
    );

    testWidgets('menu titik tiga mengubah status', (tester) async {
      await pump(tester, task: makeTask(id: 't1'));

      await tester.tap(find.byKey(const Key('task_detail_more_button')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(Key('task_detail_status_${TaskStatus.doing}')),
      );
      await tester.pumpAndSettle();

      expect(taskActions.calls, <String>['setStatus:t1:${TaskStatus.doing}']);
    });

    testWidgets('tugas selesai: tombol bulat membatalkan selesai', (
      tester,
    ) async {
      await pump(
        tester,
        task: makeTask(id: 't1', status: TaskStatus.done),
      );

      expect(find.byKey(const Key('task_detail_focus_button')), findsNothing);
      await tester.tap(find.byKey(const Key('task_detail_done_button')));
      await tester.pumpAndSettle();
      expect(taskActions.calls, <String>['setStatus:t1:${TaskStatus.todo}']);
    });

    testWidgets('Mulai fokus tampil untuk tugas belum selesai', (tester) async {
      await pump(tester, task: makeTask(id: 't1'));
      expect(find.text('Mulai fokus'), findsOneWidget);
    });
  });

  testWidgets('Ubah tugas: isian terisi dan perubahan tersimpan', (
    tester,
  ) async {
    await pump(
      tester,
      task: makeTask(id: 't1', title: 'Tugas aktif'),
    );

    await tester.tap(find.byKey(const Key('task_detail_edit_button')));
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.editTask), findsWidgets);
    expect(
      tester.widget<TextField>(_field('task_title_field')).controller?.text,
      'Tugas aktif',
    );

    await _tapVisible(tester, find.byKey(const Key('task_save_button')));

    expect(taskActions.calls, <String>['update:t1']);
    expect(find.text('Perubahan tersimpan.'), findsOneWidget);
  });

  testWidgets('hapus tugas dari detail meminta konfirmasi lebih dulu', (
    tester,
  ) async {
    await pump(
      tester,
      task: makeTask(id: 't1', title: 'Tugas aktif'),
    );

    await tester.tap(find.byKey(const Key('task_detail_edit_button')));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.byKey(const Key('task_delete_button')));

    expect(find.text('Hapus tugas ini?'), findsOneWidget);
    expect(taskActions.calls, isEmpty);

    await tester.tap(
      find.widgetWithText(OutlinedButton, AppTexts.deleteTask),
    );
    await tester.pumpAndSettle();

    expect(taskActions.calls, <String>['delete:t1']);
    expect(find.text('Tugas dihapus.'), findsOneWidget);
  });

  testWidgets(
    'aksesibilitas: teks 200%, tanpa overflow, target 48dp, berlabel',
    (tester) async {
      useNarrowScreenWithLargeText(tester);
      await tester.pumpWidget(
        _app(
          task: Task(
            id: 't1',
            categoryId: 'c1',
            source: 'manual',
            title: 'Menyusun laporan praktikum kimia organik semester tiga',
            description: 'Bab 1 sampai 3, lengkapi dengan lampiran data hasil.',
            priority: TaskPriority.high,
            status: TaskStatus.todo,
            dueDate: '2026-12-06',
            dueTime: '14:00',
            estimateMinutes: 90,
            createdAt: '2026-12-06T01:00:00.000Z',
            updatedAt: '2026-12-06T01:00:00.000Z',
            isDeleted: false,
          ),
          subtasks: <Subtask>[
            makeSubtask(id: 's1', title: 'Cari referensi', done: true),
            makeSubtask(id: 's2', title: 'Tulis ringkasan', sortOrder: 1),
          ],
          taskActions: taskActions,
          subtaskActions: subtaskActions,
        ),
      );
      await tester.pumpAndSettle();

      await expectAccessibleTargets(tester);
    },
  );
}
