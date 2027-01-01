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
import 'package:relaxplan/features/inbox/state/inbox_providers.dart';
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
  String initial = '/tasks?view=month',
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
      inboxUnreadCountProvider.overrideWithValue(0),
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

/// Menggulirkan [finder] ke area terlihat, memproses frame-nya, lalu
/// mengetuknya. `WidgetTester.ensureVisible` hanya memindahkan posisi gulir
/// tanpa `pump`, jadi tanpa langkah ini `tap` masih memakai posisi lama dan
/// meleset dari layar uji 800 x 600.
Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Layar uji tinggi agar seluruh isi Jadwal terbangun dan bisa diketuk.
void _tallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id');
  });

  testWidgets(
    'rute view=month menampilkan bulan ini dengan hari ini terpilih',
    (tester) async {
      _tallScreen(tester);
      await tester.pumpWidget(_app(_FakeActions()));
      await tester.pumpAndSettle();

      expect(find.text('Jadwal'), findsOneWidget);
      expect(find.text('Desember 2026'), findsOneWidget);
      expect(find.text('Senin, 7 Desember'), findsOneWidget);
      // Lima minggu; sel pertama (30 Nov) pengisi.
      expect(find.byKey(const Key('month_day_4_6')), findsOneWidget);
      expect(find.byKey(const Key('month_day_5_0')), findsNothing);
      expect(find.byKey(const Key('month_day_1_0')), findsOneWidget);
      expect(find.byKey(const Key('month_today')), findsNothing);
      expect(find.byKey(const Key('week_day_0')), findsNothing);
    },
  );

  testWidgets('memilih tanggal mengganti judul dan agenda', (tester) async {
    _tallScreen(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        tasks: <Task>[
          makeTask(id: 'a', title: 'Tugas Senin', dueDate: '2026-12-07'),
          makeTask(id: 'b', title: 'Tugas tanggal 15', dueDate: '2026-12-15'),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Tugas Senin'), findsOneWidget);

    // 15 Desember 2026 adalah Selasa pada baris ketiga (indeks 2).
    await _tapVisible(tester, find.byKey(const Key('month_day_2_1')));

    expect(find.text('Selasa, 15 Desember'), findsOneWidget);
    expect(find.text('Tugas tanggal 15'), findsOneWidget);
    expect(find.text('Tugas Senin'), findsNothing);
    expect(find.byKey(const Key('month_today')), findsOneWidget);

    await _tapVisible(tester, find.byKey(const Key('month_today')));
    expect(find.text('Senin, 7 Desember'), findsOneWidget);
    expect(find.text('Tugas Senin'), findsOneWidget);
  });

  testWidgets('geser kisi mengganti bulan', (tester) async {
    _tallScreen(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        tasks: <Task>[
          makeTask(id: 'j', title: 'Tugas Januari', dueDate: '2027-01-01'),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.fling(
      find.byKey(const Key('month_swipe')),
      const Offset(-300, 0),
      1000,
    );
    await tester.pumpAndSettle();
    // Pindah bulan memilih tanggal 1 bulan itu.
    expect(find.text('Januari 2027'), findsOneWidget);
    expect(find.text('Jumat, 1 Januari'), findsOneWidget);
    expect(find.text('Tugas Januari'), findsOneWidget);

    await tester.fling(
      find.byKey(const Key('month_swipe')),
      const Offset(300, 0),
      1000,
    );
    await tester.pumpAndSettle();
    // Kembali ke bulan hari ini: hari ini terpilih lagi.
    expect(find.text('Desember 2026'), findsOneWidget);
    expect(find.text('Senin, 7 Desember'), findsOneWidget);

    await tester.fling(
      find.byKey(const Key('month_swipe')),
      const Offset(300, 0),
      1000,
    );
    await tester.pumpAndSettle();
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('Minggu, 1 November'), findsOneWidget);
  });

  group('selaras mockup 14 (bulan)', () {
    testWidgets('bulan dan pemilih satu baris, tanpa panah bulan', (
      tester,
    ) async {
      _tallScreen(tester);
      await tester.pumpWidget(_app(_FakeActions()));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('month_picker_button')), findsOneWidget);
      expect(find.byKey(const Key('month_previous')), findsNothing);
      expect(find.byKey(const Key('month_next')), findsNothing);
      expect(find.text('Minggu'), findsWidgets);
    });

    testWidgets('judul hari memuat jumlah tugas dan daftar berupa kartu', (
      tester,
    ) async {
      _tallScreen(tester);
      await tester.pumpWidget(
        _app(
          _FakeActions(),
          tasks: <Task>[
            makeTask(
              id: 'a',
              title: 'Kuliah Termodinamika',
              dueDate: '2026-12-07',
              startTime: '08:00',
              endTime: '09:30',
            ),
            makeTask(id: 'b', title: 'Tanpa jam', dueDate: '2026-12-07'),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('2 tugas'), findsOneWidget);
      expect(find.byKey(const Key('month_task_a')), findsOneWidget);
      expect(find.byKey(const Key('month_task_b')), findsOneWidget);
      expect(find.text('08.00 - 09.30'), findsOneWidget);
      expect(find.text('Tambah tugas di hari ini'), findsOneWidget);
    });

    testWidgets('tombol tambah membuka formulir', (tester) async {
      _tallScreen(tester);
      await tester.pumpWidget(
        _app(
          _FakeActions(),
          tasks: <Task>[makeTask(id: 'a', dueDate: '2026-12-07')],
        ),
      );
      await tester.pumpAndSettle();

      await _tapVisible(tester, find.byKey(const Key('month_add_task')));
      expect(find.byKey(const Key('task_title_field')), findsOneWidget);
    });

    testWidgets('kotak centang pada kartu menyelesaikan tugas', (tester) async {
      _tallScreen(tester);
      final _FakeActions actions = _FakeActions();
      await tester.pumpWidget(
        _app(
          actions,
          tasks: <Task>[makeTask(id: 'a', dueDate: '2026-12-07')],
        ),
      );
      await tester.pumpAndSettle();

      await _tapVisible(
        tester,
        find.descendant(
          of: find.byKey(const Key('month_task_a')),
          matching: find.byType(TaskCheckbox),
        ),
      );
      expect(actions.calls, contains('setStatus:a:2'));
    });

    testWidgets('sel bulan lain tampil abu-abu dan tidak bisa dipilih', (
      tester,
    ) async {
      _tallScreen(tester);
      await tester.pumpWidget(_app(_FakeActions()));
      await tester.pumpAndSettle();

      // 30 November pada baris pertama, kolom pertama.
      // Tanggal 30 juga ada di bulan ini, jadi cari di dalam sel itu saja.
      expect(
        find.descendant(
          of: find.byKey(const Key('month_day_0_0')),
          matching: find.text('30'),
        ),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const Key('month_day_0_0')),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();
      expect(find.text('Senin, 7 Desember'), findsOneWidget);
    });
  });

  testWidgets('hari kosong menampilkan keadaan kosong dengan aksi tambah', (
    tester,
  ) async {
    _tallScreen(tester);
    await tester.pumpWidget(_app(_FakeActions()));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada tugas di hari ini'), findsOneWidget);
    await _tapVisible(tester, find.text('Tambah tugas'));
    expect(find.byKey(const Key('task_title_field')), findsOneWidget);
  });

  testWidgets('blok bertumpuk: sel bertanda bentrok, agenda punya ringkasan', (
    tester,
  ) async {
    _tallScreen(tester);
    final _FakeActions actions = _FakeActions();
    await tester.pumpWidget(
      _app(
        actions,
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
            startTime: '16:00',
            endTime: '17:00',
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // 7 Desember: baris indeks 1, kolom 0; ikon jam bentrok di selnya.
    expect(
      find.descendant(
        of: find.byKey(const Key('month_day_1_0')),
        matching: find.byType(Icon),
      ),
      findsOneWidget,
    );
    // Dua blok bentrok: dua chip dan satu ringkasan.
    expect(find.text('Bentrok'), findsNWidgets(2));
    expect(find.text('1 jadwal bentrok di hari ini'), findsOneWidget);

    await _tapVisible(tester, find.byKey(const Key('conflict_reschedule')));
    // Atur ulang membuka formulir ubah tugas dengan isian tugas itu.
    expect(find.byKey(const Key('task_title_field')), findsOneWidget);
    expect(find.text('Rapat'), findsWidgets);
  });

  testWidgets('pemilih tampilan menyorot Jadwal di Bulan dan tetap di Bulan', (
    tester,
  ) async {
    _tallScreen(tester);
    await tester.pumpWidget(_app(_FakeActions(), initial: '/tasks?view=month'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('view_picker_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('view_option_schedule')), findsOneWidget);

    await tester.tap(find.byKey(const Key('view_option_schedule')));
    await tester.pumpAndSettle();
    expect(find.text('Desember 2026'), findsOneWidget);
    expect(find.byKey(const Key('month_day_1_0')), findsOneWidget);
  });

  testWidgets('layar utuh pada teks 200% dan layar sempit', (tester) async {
    useNarrowScreenWithLargeText(tester);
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
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
