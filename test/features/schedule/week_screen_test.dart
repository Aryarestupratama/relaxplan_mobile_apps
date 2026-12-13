import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/schedule/ui/schedule_screen.dart';
import 'package:relaxplan/features/schedule/state/schedule_view.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/data/subtask_progress.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/state/task_actions.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_checkbox.dart';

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

/// Router uji: Jadwal di `/tasks` (tampilan dari kueri `view`) dan Detail
/// tugas sebagai layar tiruan, seperti di `routerProvider`.
Widget _app(
  _FakeActions actions, {
  List<Task> tasks = const <Task>[],
  List<Category> categories = const <Category>[],
  String initial = '/tasks',
}) {
  final GoRouter router = GoRouter(
    initialLocation: initial,
    routes: <RouteBase>[
      GoRoute(
        path: '/tasks',
        builder: (context, state) => ScheduleScreen(
          view: ScheduleView.fromQuery(state.uri.queryParameters['view']),
          categoryId: state.uri.queryParameters['category'],
        ),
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
      subtaskProgressProvider.overrideWithValue(
        const <String, SubtaskProgress>{},
      ),
      dayClockProvider.overrideWithValue(const DayClock(dayStartHour: 4)),
      // Senin, 7 Desember 2026.
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 7, 10)),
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

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id');
  });

  testWidgets('membuka minggu ini dengan hari ini terpilih', (tester) async {
    await tester.pumpWidget(_app(_FakeActions()));
    await tester.pumpAndSettle();

    expect(find.text('Jadwal'), findsOneWidget);
    expect(find.text('7 - 13 Des 2026'), findsOneWidget);
    expect(find.text('Senin, 7 Desember'), findsOneWidget);
    for (int i = 0; i < 7; i++) {
      expect(find.byKey(Key('week_day_$i')), findsOneWidget);
    }
    // Hari ini sudah terpilih, jadi tombol "Hari ini" tidak ada.
    expect(find.byKey(const Key('week_today')), findsNothing);
    expect(find.byKey(const Key('view_picker_button')), findsOneWidget);
    expect(find.byKey(const Key('search_button')), findsOneWidget);
  });

  testWidgets('hari kosong menampilkan keadaan kosong dengan aksi tambah', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_FakeActions()));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada tugas di hari ini'), findsOneWidget);
    expect(find.text('Tambah tugas'), findsOneWidget);
  });

  testWidgets('Tambah tugas membuka formulir dengan tanggal hari itu', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_FakeActions()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tambah tugas'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('task_title_field')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('task_due_date_pill')),
        matching: find.textContaining('7 Des 2026'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('blok waktu tampil berurutan, tugas tanpa jam di bagian lain', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        categories: <Category>[makeCategory()],
        tasks: <Task>[
          makeTask(
            id: 'late',
            title: 'Rapat sore',
            categoryId: 'c1',
            dueDate: '2026-12-07',
            startTime: '14:00',
            endTime: '15:30',
          ),
          makeTask(
            id: 'early',
            title: 'Kuliah pagi',
            dueDate: '2026-12-07',
            startTime: '08:00',
            endTime: '09:40',
          ),
          makeTask(id: 'free', title: 'Baca bab 3', dueDate: '2026-12-07'),
          makeTask(id: 'other', title: 'Tugas besok', dueDate: '2026-12-08'),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Blok waktu'), findsOneWidget);
    expect(find.text('Tanpa jam tertentu'), findsOneWidget);
    expect(find.text('08.00 - 09.40'), findsOneWidget);
    expect(find.text('14.00 - 15.30'), findsOneWidget);
    expect(find.text('Tugas besok'), findsNothing);

    final double early = tester.getTopLeft(find.text('Kuliah pagi')).dy;
    final double late = tester.getTopLeft(find.text('Rapat sore')).dy;
    final double free = tester.getTopLeft(find.text('Baca bab 3')).dy;
    expect(early, lessThan(late));
    expect(late, lessThan(free));
  });

  testWidgets('blok hasil AI berlabel Dari AI', (tester) async {
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        tasks: <Task>[
          makeTask(
            id: 'ai',
            title: 'Bagian 1 dari 3',
            source: 'ai',
            dueDate: '2026-12-07',
            startTime: '10:00',
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dari AI'), findsOneWidget);
    // Hanya jam mulai: rentang menampilkan satu jam.
    expect(find.text('10.00'), findsWidgets);
  });

  testWidgets('memilih hari lain mengganti judul dan agenda', (tester) async {
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        tasks: <Task>[
          makeTask(id: 'a', title: 'Tugas Senin', dueDate: '2026-12-07'),
          makeTask(id: 'b', title: 'Tugas Rabu', dueDate: '2026-12-09'),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Tugas Senin'), findsOneWidget);

    await tester.tap(find.byKey(const Key('week_day_2')));
    await tester.pumpAndSettle();

    expect(find.text('Rabu, 9 Desember'), findsOneWidget);
    expect(find.text('Tugas Rabu'), findsOneWidget);
    expect(find.text('Tugas Senin'), findsNothing);
    // Bukan hari ini lagi: tombol "Hari ini" muncul.
    expect(find.byKey(const Key('week_today')), findsOneWidget);

    await tester.tap(find.byKey(const Key('week_today')));
    await tester.pumpAndSettle();
    expect(find.text('Senin, 7 Desember'), findsOneWidget);
    expect(find.text('Tugas Senin'), findsOneWidget);
  });

  testWidgets('minggu sebelumnya dan berikutnya menggeser tujuh hari', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        tasks: <Task>[
          makeTask(id: 'n', title: 'Tugas depan', dueDate: '2026-12-14'),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('week_next')));
    await tester.pumpAndSettle();
    expect(find.text('14 - 20 Des 2026'), findsOneWidget);
    expect(find.text('Senin, 14 Desember'), findsOneWidget);
    expect(find.text('Tugas depan'), findsOneWidget);

    await tester.tap(find.byKey(const Key('week_previous')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('week_previous')));
    await tester.pumpAndSettle();
    expect(find.text('30 Nov - 6 Des 2026'), findsOneWidget);
  });

  testWidgets('mengetuk kartu membuka Detail tugas', (tester) async {
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        tasks: <Task>[
          makeTask(
            id: 'x',
            title: 'Blok terbuka',
            dueDate: '2026-12-07',
            startTime: '09:00',
            endTime: '10:00',
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Blok terbuka'));
    await tester.pumpAndSettle();
    expect(find.text('detail:x'), findsOneWidget);
  });

  testWidgets('kotak centang pada blok menyelesaikan tugas', (tester) async {
    final _FakeActions actions = _FakeActions();
    await tester.pumpWidget(
      _app(
        actions,
        tasks: <Task>[
          makeTask(
            id: 'x',
            title: 'Blok selesai',
            dueDate: '2026-12-07',
            startTime: '09:00',
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(TaskCheckbox));
    await tester.pumpAndSettle();
    expect(actions.calls, contains('setStatus:x:2'));
  });

  testWidgets('pemilih tampilan berpindah ke Daftar dan kembali ke Minggu', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_FakeActions()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('view_picker_button')));
    await tester.pumpAndSettle();
    expect(find.text('Pilih tampilan'), findsWidgets);
    expect(find.byKey(const Key('view_option_week')), findsOneWidget);
    expect(find.byKey(const Key('view_option_list')), findsOneWidget);

    await tester.tap(find.byKey(const Key('view_option_list')));
    await tester.pumpAndSettle();
    // Tampilan Daftar: judul Tugas, pemilih tetap ada.
    expect(find.text('Tugas'), findsOneWidget);
    expect(find.text('Belum ada tugas'), findsOneWidget);
    expect(find.byKey(const Key('view_picker_button')), findsOneWidget);
    expect(find.byKey(const Key('week_day_0')), findsNothing);

    await tester.tap(find.byKey(const Key('view_picker_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('view_option_week')));
    await tester.pumpAndSettle();
    expect(find.text('Jadwal'), findsOneWidget);
    expect(find.byKey(const Key('week_day_0')), findsOneWidget);
  });

  testWidgets('memilih tampilan yang sama menutup sheet tanpa berpindah', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_FakeActions()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('view_picker_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('view_option_week')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('view_option_week')), findsNothing);
    expect(find.byKey(const Key('week_day_0')), findsOneWidget);
  });

  testWidgets('rute dengan view=list langsung menampilkan daftar', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_FakeActions(), initial: '/tasks?view=list'));
    await tester.pumpAndSettle();

    expect(find.text('Tugas'), findsOneWidget);
    expect(find.byKey(const Key('week_day_0')), findsNothing);
  });

  testWidgets('rute dengan kategori menampilkan daftar tanpa pemilih', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        categories: <Category>[makeCategory()],
        tasks: <Task>[
          makeTask(id: 'a', title: 'Dalam kategori', categoryId: 'c1'),
        ],
        initial: '/tasks?category=c1',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kuliah'), findsWidgets);
    expect(find.text('Dalam kategori'), findsOneWidget);
    expect(find.byKey(const Key('view_picker_button')), findsNothing);
    expect(find.byKey(const Key('week_day_0')), findsNothing);
  });

  testWidgets('layar sempit dan teks 200%: target sentuh dan label aman', (
    tester,
  ) async {
    useNarrowScreenWithLargeText(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        categories: <Category>[makeCategory()],
        tasks: <Task>[
          makeTask(
            id: 'a',
            title: 'Kuliah pagi yang judulnya cukup panjang untuk dua baris',
            categoryId: 'c1',
            dueDate: '2026-12-07',
            startTime: '08:00',
            endTime: '09:40',
          ),
          makeTask(id: 'b', title: 'Baca bab 3', dueDate: '2026-12-07'),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await expectAccessibleTargets(tester);
  });

  testWidgets('blok bertumpuk ditandai Bentrok dengan tautan Atur ulang', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        tasks: <Task>[
          makeTask(
            id: 'a',
            title: 'Kuliah',
            dueDate: '2026-12-07',
            startTime: '09:00',
            endTime: '10:00',
          ),
          makeTask(
            id: 'b',
            title: 'Rapat',
            dueDate: '2026-12-07',
            startTime: '09:30',
            endTime: '10:30',
          ),
          makeTask(
            id: 'c',
            title: 'Olahraga',
            dueDate: '2026-12-07',
            startTime: '10:30',
            endTime: '11:30',
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // Kuliah-Rapat bertumpuk; Rapat-Olahraga hanya bersentuhan.
    expect(find.text('Bentrok'), findsNWidgets(2));
    expect(find.byKey(const Key('reschedule_a')), findsOneWidget);
    expect(find.byKey(const Key('reschedule_b')), findsOneWidget);
    expect(find.byKey(const Key('reschedule_c')), findsNothing);
  });

  testWidgets('pemilih tampilan memuat tiga pilihan', (tester) async {
    await tester.pumpWidget(_app(_FakeActions()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('view_picker_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('view_option_week')), findsOneWidget);
    expect(find.byKey(const Key('view_option_month')), findsOneWidget);
    expect(find.byKey(const Key('view_option_list')), findsOneWidget);
  });
}
