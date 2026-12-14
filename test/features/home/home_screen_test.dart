import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:relaxplan/core/config/app_config.dart';
import 'package:relaxplan/core/config/app_config_provider.dart';
import 'package:relaxplan/core/config/app_flavor.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/sync/sync_providers.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/auth/state/session_controller.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/home/ui/home_screen.dart';
import 'package:relaxplan/features/home/ui/in_progress_carousel.dart';
import 'package:relaxplan/features/inbox/state/inbox_providers.dart';
import 'package:relaxplan/features/reminders/state/setup_providers.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/sync/state/sync_controller.dart';
import 'package:relaxplan/features/sync/state/sync_state.dart';
import 'package:relaxplan/features/tasks/data/subtask_progress.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_actions.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_checkbox.dart';
import 'package:relaxplan/shared/widgets/progress_ring.dart';

import '../../a11y/a11y_helpers.dart';
import '../reminders/reminder_test_fakes.dart';
import '../tasks/task_fixtures.dart';

/// Pengganti [TaskActions] yang mencatat panggilan tanpa basis data.
class _FakeActions implements TaskActions {
  @override
  Future<String?> createReturningId(TaskDraft draft) async => 'new-id';

  final List<String> calls = <String>[];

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

/// Status sinkron tetap tanpa jaringan (Beranda hanya menampilkannya).
class _FakeSync extends SyncController {
  _FakeSync(this._status);

  final SyncStatus _status;

  @override
  SyncState build() => SyncState(status: _status);
}

AppConfig _config(AppFlavor flavor) {
  return AppConfig.parse(flavor: flavor, rawBaseUrl: 'https://example.test');
}

Widget _app(
  _FakeActions actions, {
  List<Task> tasks = const <Task>[],
  List<Category> categories = const <Category>[],
  Map<String, SubtaskProgress> progress = const <String, SubtaskProgress>{},
  AppFlavor flavor = AppFlavor.prod,
  bool notificationsOn = true,
  SyncStatus syncStatus = SyncStatus.synced,
  int pendingMutations = 0,
  int inboxUnread = 0,
  String? userName,
}) {
  final GoRouter router = GoRouter(
    routes: <RouteBase>[
      GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
      GoRoute(
        path: '/tasks',
        builder: (context, state) => Scaffold(
          body: Text('tasks:${state.uri.queryParameters['category']}'),
        ),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const Scaffold(body: Text('notifikasi')),
      ),
      GoRoute(
        path: '/search',
        builder: (context, state) => const Scaffold(body: Text('pencarian')),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const Scaffold(body: Text('pengaturan')),
      ),
      GoRoute(
        path: '/split',
        builder: (context, state) => const Scaffold(body: Text('bagi-ai')),
      ),
      GoRoute(
        path: '/focus',
        builder: (context, state) =>
            Scaffold(body: Text('fokus:${state.uri.queryParameters['task']}')),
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
      appConfigProvider.overrideWithValue(_config(flavor)),
      tasksProvider.overrideWith((ref) => Stream.value(tasks)),
      categoriesProvider.overrideWith((ref) => Stream.value(categories)),
      subtaskProgressProvider.overrideWithValue(progress),
      dayClockProvider.overrideWithValue(const DayClock(dayStartHour: 4)),
      // Minggu, 6 Des 2026, pukul 10.00.
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 6, 10)),
      taskActionsProvider.overrideWithValue(actions),
      inboxUnreadCountProvider.overrideWithValue(inboxUnread),
      userDisplayNameProvider.overrideWithValue(userName),
      reminderPermissionsProvider.overrideWithValue(
        FakeReminderPermissions(notifications: notificationsOn),
      ),
      setupPreferencesProvider.overrideWithValue(
        FakeSetupPreferences(setupDone: true),
      ),
      syncControllerProvider.overrideWith(() => _FakeSync(syncStatus)),
      pendingMutationCountProvider.overrideWith(
        (ref) => Stream<int>.value(pendingMutations),
      ),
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

/// Layar tinggi agar seluruh isi Beranda terbangun (ListView malas).
void _useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id');
  });

  testWidgets('kosong: sapaan, kartu progres 0/0, panel, dan dua tombol', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(_FakeActions()));
    await tester.pumpAndSettle();

    expect(find.text('Halo!'), findsOneWidget);
    expect(find.text('Minggu, 6 Desember'), findsOneWidget);
    expect(find.text('0/0 tugas hari ini'), findsOneWidget);
    expect(
      find.text('Hari yang tenang. Mulai dari satu langkah kecil.'),
      findsOneWidget,
    );
    expect(find.byType(ProgressRing), findsOneWidget);
    expect(find.text('Belum ada tugas hari ini'), findsOneWidget);
    expect(find.byKey(const Key('home_empty_add_button')), findsOneWidget);
    expect(find.byKey(const Key('home_empty_ai_button')), findsOneWidget);
    // Mockup 7: tanpa kartu ajakan AI, judul daftar, dan "Sedang dikerjakan".
    expect(find.text('Tugas menumpuk?'), findsNothing);
    expect(find.text('Tugas hari ini'), findsNothing);
    expect(find.text('Sedang dikerjakan'), findsNothing);
  });

  testWidgets('kosong tanpa tugas sama sekali: ubin kategori disembunyikan', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        categories: <Category>[makeCategory(id: 'c1', name: 'Kuliah')],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kuliah'), findsNothing);
    expect(find.text('Belum ada tugas hari ini'), findsOneWidget);
  });

  testWidgets('kosong hari ini tetapi ada tugas tanpa tenggat: ubin tampil', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        categories: <Category>[makeCategory(id: 'c1', name: 'Kuliah')],
        tasks: <Task>[makeTask(id: 'a', categoryId: 'c1')],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Belum ada tugas hari ini'), findsOneWidget);
    expect(find.text('Kuliah'), findsOneWidget);
  });

  testWidgets('kosong: tombol Bagi dengan AI membuka Bagi dengan AI', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(_FakeActions()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('home_empty_ai_button')));
    await tester.pumpAndSettle();

    expect(find.text('bagi-ai'), findsOneWidget);
  });

  testWidgets('kartu progres dan tab status memakai tugas hari ini', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        tasks: <Task>[
          makeTask(id: 'a', title: 'Tugas belum', dueDate: '2026-12-06'),
          makeTask(
            id: 'b',
            title: 'Tugas beres',
            dueDate: '2026-12-06',
            status: TaskStatus.done,
          ),
          makeTask(id: 'c', title: 'Tugas besok', dueDate: '2026-12-07'),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1/2 tugas hari ini'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('Kamu sudah melangkah jauh hari ini.'), findsOneWidget);
    expect(find.text('Tugas belum'), findsOneWidget);
    expect(find.text('Tugas beres'), findsNothing);
    expect(find.text('Tugas besok'), findsNothing);

    // Label tab memuat jumlahnya (mockup B).
    expect(find.text('Belum 1'), findsOneWidget);
    expect(find.text('Dikerjakan 0'), findsOneWidget);

    await tester.tap(find.text('Selesai 1'));
    await tester.pumpAndSettle();
    expect(find.text('Tugas beres'), findsOneWidget);
    expect(find.text('Tugas belum'), findsNothing);
    // Di tab Selesai tidak ada baris lipat ganda.
    expect(find.text('Selesai (1)'), findsNothing);

    await tester.tap(find.text('Dikerjakan 0'));
    await tester.pumpAndSettle();
    expect(
      find.text('Belum ada yang sedang dikerjakan hari ini.'),
      findsOneWidget,
    );
  });

  testWidgets('tugas terlambat tampil di tab Belum dengan nada netral', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        tasks: <Task>[
          makeTask(id: 'a', title: 'Tugas lalu', dueDate: '2026-12-05'),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tugas lalu'), findsOneWidget);
    // Di Beranda hanya "Terlambat n hari", tanpa tanggal tenggat.
    expect(find.text('Terlambat 1 hari'), findsOneWidget);
    expect(find.text('Geser jadwal?'), findsOneWidget);
    // Tidak ada tugas bertenggat hari ini, jadi tidak ada kartu progres.
    expect(find.byType(ProgressRing), findsNothing);
  });

  testWidgets('Sedang dikerjakan menampilkan tugas berstatus Dikerjakan', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        tasks: <Task>[
          makeTask(id: 'a', title: 'Tugas jalan', status: TaskStatus.doing),
        ],
        progress: const <String, SubtaskProgress>{
          'a': SubtaskProgress(done: 1, total: 4),
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sedang dikerjakan'), findsOneWidget);
    expect(find.text('Tugas jalan'), findsOneWidget);

    await tester.tap(find.text('Tugas jalan'));
    await tester.pumpAndSettle();
    expect(find.text('detail:a'), findsOneWidget);
  });

  testWidgets('ubin kategori menampilkan jumlah dan membuka Tugas terfilter', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        categories: <Category>[makeCategory(id: 'c1', name: 'Kuliah')],
        tasks: <Task>[
          makeTask(id: 'a', categoryId: 'c1'),
          makeTask(id: 'b', categoryId: 'c1', status: TaskStatus.done),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // Mockup B: tanpa judul "Kategori" yang terlihat.
    expect(find.text('Kategori'), findsNothing);
    expect(find.text('Kuliah'), findsOneWidget);
    expect(find.text('1 Tugas'), findsOneWidget);

    await tester.tap(find.text('Kuliah'));
    await tester.pumpAndSettle();
    expect(find.text('tasks:c1'), findsOneWidget);
  });

  testWidgets('tombol cari membuka Pencarian', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(_FakeActions()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('search_button')));
    await tester.pumpAndSettle();

    expect(find.text('pencarian'), findsOneWidget);
  });

  testWidgets('tombol Pengaturan membuka layar Pengaturan', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(_FakeActions()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('settings_button')));
    await tester.pumpAndSettle();

    expect(find.text('pengaturan'), findsOneWidget);
  });

  testWidgets('lonceng membuka Notifikasi dan lencana memuat jumlah', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(_FakeActions(), inboxUnread: 3));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Buka Notifikasi, 3 belum dibaca'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);

    await tester.tap(find.byKey(const Key('inbox_button')));
    await tester.pumpAndSettle();
    expect(find.text('notifikasi'), findsOneWidget);
  });

  testWidgets('tanpa notifikasi baru lencana tidak tampil', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(_FakeActions()));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Buka Notifikasi'), findsOneWidget);
    expect(find.text('0'), findsNothing);
  });

  testWidgets('ikon daftar di Tugas hari ini membuka layar Tugas', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        tasks: <Task>[
          makeTask(id: 'a', title: 'Tugas belum', dueDate: '2026-12-06'),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Lihat semua'), findsOneWidget);
    await tester.tap(find.byKey(const Key('home_see_all')));
    await tester.pumpAndSettle();
    expect(find.text('tasks:null'), findsOneWidget);
  });

  testWidgets('avatar menampilkan huruf awal nama dan membuka Pengaturan', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(_FakeActions(), userName: 'dinda'));
    await tester.pumpAndSettle();

    expect(find.text('Halo, dinda'), findsOneWidget);
    expect(find.text('D'), findsOneWidget);
    expect(find.byTooltip('Buka Pengaturan'), findsOneWidget);

    await tester.tap(find.byKey(const Key('settings_button')));
    await tester.pumpAndSettle();
    expect(find.text('pengaturan'), findsOneWidget);
  });

  testWidgets('ikon kilau di bar atas membuka Bagi dengan AI', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(_FakeActions()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('home_ai_button')));
    await tester.pumpAndSettle();
    expect(find.text('bagi-ai'), findsOneWidget);
  });

  testWidgets('kartu ajakan AI: tombol membuka Bagi dengan AI', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        tasks: <Task>[
          makeTask(id: 'a', title: 'Tugas belum', dueDate: '2026-12-06'),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tugas menumpuk?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('ai_hint_button')));
    await tester.pumpAndSettle();
    expect(find.text('bagi-ai'), findsOneWidget);
  });

  testWidgets('kartu Sedang dikerjakan: persentase dan tombol putar ke Fokus', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        tasks: <Task>[
          makeTask(id: 'a', title: 'Tugas jalan', status: TaskStatus.doing),
        ],
        progress: const <String, SubtaskProgress>{
          'a': SubtaskProgress(done: 2, total: 5),
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('40%'), findsOneWidget);
    expect(find.byTooltip('Mulai fokus: Tugas jalan'), findsOneWidget);

    await tester.tap(find.byKey(const Key('in_progress_play')));
    await tester.pumpAndSettle();
    expect(find.text('fokus:a'), findsOneWidget);
  });

  testWidgets('kartu Sedang dikerjakan tanpa subtugas tidak punya persentase', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        tasks: <Task>[
          makeTask(id: 'a', title: 'Tugas jalan', status: TaskStatus.doing),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // Kartu progres (0%) ikut tampil karena daftar hari ini kosong; yang
    // diperiksa hanya carousel.
    expect(
      find.descendant(
        of: find.byType(InProgressCarousel),
        matching: find.textContaining('%'),
      ),
      findsNothing,
    );
    expect(find.byKey(const Key('in_progress_play')), findsOneWidget);
  });

  testWidgets('daftar hari ini: tenggat ringkas "Hari ini" dan jam saja', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        tasks: <Task>[
          makeTask(id: 'a', title: 'Tanpa jam', dueDate: '2026-12-06'),
          makeTask(
            id: 'b',
            title: 'Dengan jam',
            dueDate: '2026-12-06',
            dueTime: '16:00',
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hari ini'), findsOneWidget);
    expect(find.text('16.00'), findsOneWidget);
    expect(find.text('Hari ini, 16.00'), findsNothing);
  });

  testWidgets('baris lipat Selesai (n) membuka dan menutup tugas selesai', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        tasks: <Task>[
          makeTask(id: 'a', title: 'Tugas belum', dueDate: '2026-12-06'),
          makeTask(
            id: 'b',
            title: 'Tugas beres',
            dueDate: '2026-12-06',
            status: TaskStatus.done,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Selesai (1)'), findsOneWidget);
    expect(find.text('Tugas beres'), findsNothing);

    await tester.tap(find.byKey(const Key('done_section_toggle')));
    await tester.pumpAndSettle();
    expect(find.text('Tugas beres'), findsOneWidget);

    await tester.tap(find.byKey(const Key('done_section_toggle')));
    await tester.pumpAndSettle();
    expect(find.text('Tugas beres'), findsNothing);
  });

  testWidgets('tanpa tugas selesai tidak ada baris lipat Selesai', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        tasks: <Task>[
          makeTask(id: 'a', title: 'Tugas belum', dueDate: '2026-12-06'),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('done_section_toggle')), findsNothing);
  });

  testWidgets('menyelesaikan tugas dari Beranda memberi konfirmasi', (
    tester,
  ) async {
    _useTallScreen(tester);
    final _FakeActions actions = _FakeActions();
    await tester.pumpWidget(
      _app(
        actions,
        tasks: <Task>[makeTask(id: 'a', dueDate: '2026-12-06')],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(TaskCheckbox));
    await tester.pumpAndSettle();

    expect(actions.calls, <String>['setStatus:a:${TaskStatus.done}']);
    expect(find.text('Kerja bagus! Satu tugas selesai.'), findsOneWidget);
  });

  testWidgets('notifikasi mati: kartu pengingat tampil dan dapat ditutup', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(_FakeActions(), notificationsOn: false));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('reminder_hint_card')), findsOneWidget);

    await tester.tap(find.byKey(const Key('reminder_hint_close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('reminder_hint_card')), findsNothing);
  });

  testWidgets('notifikasi menyala: tanpa kartu pengingat', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(_FakeActions()));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('reminder_hint_card')), findsNothing);
  });

  testWidgets('status sinkron: Tersimpan, tanpa banner offline', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(_FakeActions()));
    await tester.pumpAndSettle();

    expect(find.text('Tersimpan'), findsOneWidget);
    expect(find.byKey(const Key('offline_banner')), findsNothing);
  });

  testWidgets('antrean berisi: Menunggu sinkron', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(_FakeActions(), pendingMutations: 2));
    await tester.pumpAndSettle();

    expect(find.text('Menunggu sinkron'), findsOneWidget);
  });

  testWidgets('offline: chip, banner, dan Mengerti menutup banner', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(
      _app(_FakeActions(), syncStatus: SyncStatus.offline),
    );
    await tester.pumpAndSettle();

    expect(find.text('Offline'), findsOneWidget);
    expect(find.byKey(const Key('offline_banner')), findsOneWidget);
    // Fitur inti tetap tersedia.
    expect(find.text('Tambah tugas'), findsWidgets);

    await tester.tap(find.byKey(const Key('offline_banner_dismiss')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('offline_banner')), findsNothing);
    expect(find.text('Offline'), findsOneWidget);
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
              dueDate: '2026-12-06',
              dueTime: '14:00',
              estimateMinutes: 90,
            ),
            makeTask(
              id: 'b',
              title: 'Tugas beres',
              dueDate: '2026-12-06',
              status: TaskStatus.done,
            ),
            makeTask(id: 'c', title: 'Tugas terlambat', dueDate: '2026-12-05'),
            makeTask(
              id: 'd',
              title: 'Sedang dikerjakan',
              categoryId: 'c1',
              status: TaskStatus.doing,
            ),
          ],
          categories: <Category>[
            makeCategory(),
            makeCategory(
              id: 'c2',
              name: 'Kegiatan organisasi dan kepanitiaan',
              colorKey: 'mint',
            ),
          ],
          notificationsOn: false,
          syncStatus: SyncStatus.offline,
        ),
      );
      await tester.pumpAndSettle();

      await expectAccessibleTargets(tester);
    },
  );
}
