import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/notifications/reminder_permissions.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/inbox/data/inbox_item.dart';
import 'package:relaxplan/features/inbox/data/snooze_option.dart';
import 'package:relaxplan/features/inbox/state/inbox_actions.dart';
import 'package:relaxplan/features/inbox/state/inbox_providers.dart';
import 'package:relaxplan/features/inbox/ui/inbox_screen.dart';
import 'package:relaxplan/features/reminders/state/setup_providers.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';

import '../../a11y/a11y_helpers.dart';

/// Pengganti [InboxActions] yang mencatat panggilan tanpa basis data.
class _FakeActions implements InboxActions {
  _FakeActions({this.snoozeResult, this.deleteOk = true});

  final DateTime? snoozeResult;
  final bool deleteOk;
  final List<String> calls = <String>[];

  @override
  Future<bool> markRead(InboxItem item) async {
    calls.add('read:${item.id}');
    return true;
  }

  @override
  Future<bool> markAllRead() async {
    calls.add('readAll');
    return true;
  }

  @override
  Future<bool> purge() async {
    calls.add('purge');
    return true;
  }

  @override
  Future<DateTime?> snooze(InboxItem item, SnoozeOption option) async {
    calls.add('snooze:${item.id}:${option.name}');
    return snoozeResult;
  }

  @override
  Future<bool> delete(InboxItem item) async {
    calls.add('delete:${item.id}');
    return deleteOk;
  }

  @override
  Future<bool> restore(InboxItem item) async {
    calls.add('restore:${item.id}');
    return true;
  }
}

/// Izin notifikasi palsu: [enabled] menentukan status; mencatat pembukaan
/// pengaturan HP.
class _FakePermissions implements ReminderPermissions {
  _FakePermissions({this.enabled = true, this.opens = true});

  final bool enabled;
  final bool opens;
  int openCalls = 0;

  @override
  Future<ReminderPermissionStatus> read() async => ReminderPermissionStatus(
    notificationsEnabled: enabled,
    exactAlarmsAllowed: true,
  );

  @override
  Future<bool> requestNotifications() async => enabled;

  @override
  Future<bool> requestExactAlarms() async => true;

  @override
  Future<bool> openNotificationSettings() async {
    openCalls++;
    return opens;
  }
}

final DateTime _now = DateTime(2026, 12, 13, 12);

InboxItem _item(
  String id,
  DateTime firedAt, {
  String title = 'Laporan praktikum',
  String kind = 'deadline',
  String payload = 'task:t1',
  bool isRead = false,
  DateTime? snoozedUntil,
}) {
  return InboxItem(
    id: id,
    reminderKey: 'k-$id',
    kind: kind,
    title: title,
    body: 'Tenggat hari ini pukul 16.00.',
    payload: payload,
    firedAt: firedAt,
    isRead: isRead,
    snoozedUntil: snoozedUntil,
  );
}

Widget _app(
  _FakeActions actions, {
  AsyncValue<List<InboxItem>> items = const AsyncData<List<InboxItem>>(
    <InboxItem>[],
  ),
  _FakePermissions? permissions,
}) {
  final GoRouter router = GoRouter(
    initialLocation: '/notifications',
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (c, s) => const Scaffold(body: Text('beranda')),
      ),
      GoRoute(path: '/notifications', builder: (c, s) => const InboxScreen()),
      GoRoute(
        path: '/tasks/:id',
        builder: (c, s) =>
            Scaffold(body: Text('detail:${s.pathParameters['id']}')),
      ),
    ],
  );
  return ProviderScope(
    overrides: [
      clockProvider.overrideWithValue(() => _now),
      dayClockProvider.overrideWithValue(const DayClock(dayStartHour: 4)),
      inboxActionsProvider.overrideWithValue(actions),
      inboxItemsProvider.overrideWithValue(items),
      reminderPermissionsProvider.overrideWithValue(
        permissions ?? _FakePermissions(),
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

void _tall(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

/// Menggeser baris berjudul [title] ke kiri sampai tombol aksinya terbuka.
Future<void> _reveal(WidgetTester tester, String title) async {
  await tester.drag(find.text(title), const Offset(-300, 0));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id');
  });

  testWidgets('kosong: pesan hangat tanpa daftar', (tester) async {
    _tall(tester);
    final _FakeActions actions = _FakeActions();
    await tester.pumpWidget(_app(actions));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada notifikasi'), findsOneWidget);
    expect(find.text('Tandai semua dibaca'), findsNothing);
    // Tanpa data, tab tidak ada; kepala dengan judul dan Kembali tetap ada.
    expect(find.text('Semua'), findsNothing);
    expect(find.text('Notifikasi'), findsOneWidget);
    expect(find.byKey(const Key('inbox_back_button')), findsOneWidget);
    expect(actions.calls, contains('purge'));
  });

  testWidgets('galat: kartu netral dengan Coba lagi', (tester) async {
    _tall(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        items: AsyncError<List<InboxItem>>('x', StackTrace.empty),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Notifikasi belum bisa dimuat. Coba lagi ya.'),
      findsOneWidget,
    );
    expect(find.text('Coba lagi'), findsOneWidget);
  });

  testWidgets('daftar dikelompokkan per hari dengan jam', (
    tester,
  ) async {
    _tall(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        items: AsyncData<List<InboxItem>>(<InboxItem>[
          _item('a', DateTime(2026, 12, 13, 9)),
          _item('b', DateTime(2026, 12, 12, 21), title: 'Baca bab 3'),
          _item('c', DateTime(2026, 12, 6, 9), title: 'Tugas lama'),
        ]),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Laporan praktikum'), findsOneWidget);
    // Judul bagian.
    expect(find.text('Hari ini'), findsOneWidget);
    expect(find.text('Kemarin'), findsOneWidget);
    expect(find.text('6 Desember'), findsOneWidget);
    // Jam di kanan kartu; harinya sudah ada di judul bagian.
    expect(find.text('09.00'), findsNWidgets(2));
    expect(find.text('21.00'), findsOneWidget);
    expect(find.text('Tandai semua dibaca'), findsOneWidget);
    expect(find.text('Itu semua untuk saat ini. Kamu hebat.'), findsOneWidget);
    expect(
      find.text('Riwayat pengingat disimpan di HP-mu selama 30 hari.'),
      findsOneWidget,
    );
    // Tanpa pengingat tidur, catatan gaya hidup tidak perlu.
    expect(find.textContaining('bukan layanan medis'), findsNothing);
  });

  testWidgets('pukul 01.00 masih bagian hari sebelumnya (jam awal hari)', (
    tester,
  ) async {
    _tall(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        items: AsyncData<List<InboxItem>>(<InboxItem>[
          _item(
            's',
            DateTime(2026, 12, 13, 1),
            title: 'Kamu sudah melakukan yang terbaik',
            kind: 'sleep_affirmation',
            payload: 'sleep',
          ),
        ]),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hari ini'), findsNothing);
    expect(find.text('Kemarin'), findsOneWidget);
    expect(find.text('01.00'), findsOneWidget);
  });

  testWidgets('tab menyaring: Tugas, Istirahat, lalu Semua', (tester) async {
    _tall(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        items: AsyncData<List<InboxItem>>(<InboxItem>[
          _item('a', DateTime(2026, 12, 13, 9)),
          _item(
            's',
            DateTime(2026, 12, 13, 8),
            title: 'Waktunya istirahat',
            kind: 'sleep',
            payload: 'sleep',
          ),
        ]),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Laporan praktikum'), findsOneWidget);
    expect(find.text('Waktunya istirahat'), findsOneWidget);

    await tester.tap(find.text('Tugas'));
    await tester.pumpAndSettle();
    expect(find.text('Laporan praktikum'), findsOneWidget);
    expect(find.text('Waktunya istirahat'), findsNothing);
    expect(find.textContaining('bukan layanan medis'), findsNothing);

    await tester.tap(find.text('Istirahat'));
    await tester.pumpAndSettle();
    expect(find.text('Laporan praktikum'), findsNothing);
    expect(find.text('Waktunya istirahat'), findsOneWidget);
    expect(find.textContaining('bukan layanan medis'), findsOneWidget);

    await tester.tap(find.text('Semua'));
    await tester.pumpAndSettle();
    expect(find.text('Laporan praktikum'), findsOneWidget);
    expect(find.text('Waktunya istirahat'), findsOneWidget);
  });

  testWidgets('tab tanpa isi menampilkan pesan hangat', (tester) async {
    _tall(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        items: AsyncData<List<InboxItem>>(<InboxItem>[
          _item('a', DateTime(2026, 12, 13, 9)),
        ]),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Istirahat'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada notifikasi di tab ini.'), findsOneWidget);
    // Tab tetap ada supaya bisa kembali.
    expect(find.text('Semua'), findsOneWidget);
  });

  testWidgets('pengingat tidur membawa catatan gaya hidup (RULE-P046)', (
    tester,
  ) async {
    _tall(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        items: AsyncData<List<InboxItem>>(<InboxItem>[
          _item(
            's',
            DateTime(2026, 12, 13, 9),
            title: 'Waktunya istirahat',
            kind: 'sleep',
            payload: 'sleep',
          ),
        ]),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('bukan layanan medis'), findsOneWidget);
  });

  testWidgets('ketuk baris menandai dibaca dan membuka Detail tugas', (
    tester,
  ) async {
    _tall(tester);
    final _FakeActions actions = _FakeActions();
    await tester.pumpWidget(
      _app(
        actions,
        items: AsyncData<List<InboxItem>>(<InboxItem>[
          _item('a', DateTime(2026, 12, 13, 9)),
        ]),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Laporan praktikum'));
    await tester.pumpAndSettle();

    expect(actions.calls, contains('read:a'));
    expect(find.text('detail:t1'), findsOneWidget);
  });

  testWidgets('ketuk pengingat tidur hanya menandai dibaca', (tester) async {
    _tall(tester);
    final _FakeActions actions = _FakeActions();
    await tester.pumpWidget(
      _app(
        actions,
        items: AsyncData<List<InboxItem>>(<InboxItem>[
          _item(
            's',
            DateTime(2026, 12, 13, 9),
            kind: 'sleep',
            payload: 'sleep',
          ),
        ]),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Laporan praktikum'));
    await tester.pumpAndSettle();
    expect(actions.calls, contains('read:s'));
    expect(find.byType(InboxScreen), findsOneWidget);
  });

  testWidgets('Tandai semua dibaca memanggil aksi', (tester) async {
    _tall(tester);
    final _FakeActions actions = _FakeActions();
    await tester.pumpWidget(
      _app(
        actions,
        items: AsyncData<List<InboxItem>>(<InboxItem>[
          _item('a', DateTime(2026, 12, 13, 9)),
        ]),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('inbox_mark_all_read')));
    await tester.pumpAndSettle();
    expect(actions.calls, contains('readAll'));
  });

  testWidgets('Tunda: pilih opsi, aksi dipanggil, dan kabar tampil', (
    tester,
  ) async {
    _tall(tester);
    final _FakeActions actions = _FakeActions(
      snoozeResult: DateTime(2026, 12, 13, 12, 10),
    );
    await tester.pumpWidget(
      _app(
        actions,
        items: AsyncData<List<InboxItem>>(<InboxItem>[
          _item('a', DateTime(2026, 12, 13, 9)),
        ]),
      ),
    );
    await tester.pumpAndSettle();

    // Tombol Tunda belum ada sebelum baris digeser.
    expect(find.byKey(const Key('inbox_swipe_snooze')), findsNothing);
    await _reveal(tester, 'Laporan praktikum');
    await tester.tap(find.byKey(const Key('inbox_swipe_snooze')));
    await tester.pumpAndSettle();
    expect(find.text('10 menit lagi'), findsOneWidget);
    expect(find.text('1 jam lagi'), findsOneWidget);
    expect(find.text('Besok pagi'), findsOneWidget);

    await tester.tap(find.text('10 menit lagi'));
    await tester.pumpAndSettle();

    expect(actions.calls, contains('snooze:a:shortWhile'));
    expect(find.text('Oke, kami ingatkan lagi pukul 12.10.'), findsOneWidget);
  });

  testWidgets('Tunda gagal menampilkan pesan umum', (tester) async {
    _tall(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        items: AsyncData<List<InboxItem>>(<InboxItem>[
          _item('a', DateTime(2026, 12, 13, 9)),
        ]),
      ),
    );
    await tester.pumpAndSettle();
    await _reveal(tester, 'Laporan praktikum');
    await tester.tap(find.byKey(const Key('inbox_swipe_snooze')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1 jam lagi'));
    await tester.pumpAndSettle();
    expect(
      find.text('Belum bisa menunda sekarang. Coba lagi ya.'),
      findsOneWidget,
    );
  });

  testWidgets('item yang ditunda menampilkan keterangan teks', (tester) async {
    _tall(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        items: AsyncData<List<InboxItem>>(<InboxItem>[
          _item(
            'a',
            DateTime(2026, 12, 13, 9),
            snoozedUntil: DateTime(2026, 12, 13, 15, 30),
          ),
        ]),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ditunda sampai 15.30'), findsOneWidget);
  });

  testWidgets('Hapus memanggil aksi dan Batalkan mengembalikan', (
    tester,
  ) async {
    _tall(tester);
    final _FakeActions actions = _FakeActions();
    await tester.pumpWidget(
      _app(
        actions,
        items: AsyncData<List<InboxItem>>(<InboxItem>[
          _item('a', DateTime(2026, 12, 13, 9)),
        ]),
      ),
    );
    await tester.pumpAndSettle();

    await _reveal(tester, 'Laporan praktikum');
    await tester.tap(find.byKey(const Key('inbox_swipe_delete')));
    await tester.pumpAndSettle();
    expect(actions.calls, contains('delete:a'));
    expect(find.text('Notifikasi dihapus.'), findsOneWidget);

    await tester.tap(find.text('Batalkan'));
    await tester.pumpAndSettle();
    expect(actions.calls, contains('restore:a'));
  });

  testWidgets('Hapus gagal menampilkan pesan umum', (tester) async {
    _tall(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(deleteOk: false),
        items: AsyncData<List<InboxItem>>(<InboxItem>[
          _item('a', DateTime(2026, 12, 13, 9)),
        ]),
      ),
    );
    await tester.pumpAndSettle();
    await _reveal(tester, 'Laporan praktikum');
    await tester.tap(find.byKey(const Key('inbox_swipe_delete')));
    await tester.pumpAndSettle();
    expect(
      find.text('Notifikasi belum bisa dihapus. Coba lagi ya.'),
      findsOneWidget,
    );
  });

  testWidgets('hanya satu baris terbuka sekaligus', (tester) async {
    _tall(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        items: AsyncData<List<InboxItem>>(<InboxItem>[
          _item('a', DateTime(2026, 12, 13, 9)),
          _item('b', DateTime(2026, 12, 13, 8), title: 'Baca bab 3'),
        ]),
      ),
    );
    await tester.pumpAndSettle();

    await _reveal(tester, 'Laporan praktikum');
    expect(find.byKey(const Key('inbox_swipe_snooze')), findsOneWidget);
    await _reveal(tester, 'Baca bab 3');
    expect(find.byKey(const Key('inbox_swipe_snooze')), findsOneWidget);
  });

  testWidgets('ketuk saat ada baris terbuka hanya menutupnya', (tester) async {
    _tall(tester);
    final _FakeActions actions = _FakeActions();
    await tester.pumpWidget(
      _app(
        actions,
        items: AsyncData<List<InboxItem>>(<InboxItem>[
          _item('a', DateTime(2026, 12, 13, 9)),
        ]),
      ),
    );
    await tester.pumpAndSettle();

    await _reveal(tester, 'Laporan praktikum');
    await tester.tap(find.text('Laporan praktikum'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('inbox_swipe_snooze')), findsNothing);
    expect(actions.calls, isNot(contains('read:a')));
    expect(find.text('detail:t1'), findsNothing);
  });

  testWidgets('teks 200%: target sentuh dan label terpenuhi', (tester) async {
    useNarrowScreenWithLargeText(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        items: AsyncData<List<InboxItem>>(<InboxItem>[
          _item(
            'a',
            DateTime(2026, 12, 13, 9),
            snoozedUntil: DateTime(2026, 12, 13, 15, 30),
          ),
          _item(
            's',
            DateTime(2026, 12, 12, 9),
            title: 'Waktunya istirahat',
            kind: 'sleep',
            payload: 'sleep',
          ),
        ]),
      ),
    );
    await tester.pumpAndSettle();
    await expectAccessibleTargets(tester);
  });

  testWidgets('teks 200%: tombol geser memenuhi target sentuh', (tester) async {
    useNarrowScreenWithLargeText(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        items: AsyncData<List<InboxItem>>(<InboxItem>[
          _item('a', DateTime(2026, 12, 13, 9)),
        ]),
      ),
    );
    await tester.pumpAndSettle();
    await _reveal(tester, 'Laporan praktikum');
    expect(find.byKey(const Key('inbox_swipe_snooze')), findsOneWidget);
    await expectAccessibleTargets(tester);
  });

  testWidgets('notifikasi mati: kartu ajakan dan saklar nonaktif', (
    tester,
  ) async {
    _tall(tester);
    final _FakePermissions perms = _FakePermissions(enabled: false);
    await tester.pumpWidget(_app(_FakeActions(), permissions: perms));
    await tester.pumpAndSettle();

    expect(find.text('Notifikasi belum aktif'), findsOneWidget);
    expect(find.text('Buka pengaturan HP'), findsOneWidget);
    expect(find.text('Nanti saja'), findsOneWidget);
    expect(find.text('Pengingat tugas'), findsOneWidget);
    expect(find.text('Jeda fokus'), findsOneWidget);
    expect(find.text('Pengingat tidur'), findsOneWidget);
    expect(find.text('Aktifkan notifikasi untuk memakai ini.'), findsOneWidget);
    expect(find.text('Belum ada notifikasi'), findsNothing);
    final Iterable<Switch> switches = tester.widgetList<Switch>(
      find.byType(Switch),
    );
    expect(switches.length, 3);
    expect(switches.every((Switch s) => s.onChanged == null), isTrue);
  });

  testWidgets('notifikasi mati: Buka pengaturan HP memanggil sistem', (
    tester,
  ) async {
    _tall(tester);
    final _FakePermissions perms = _FakePermissions(enabled: false);
    await tester.pumpWidget(_app(_FakeActions(), permissions: perms));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('notif_off_open_settings')));
    await tester.pumpAndSettle();
    expect(perms.openCalls, 1);
  });

  testWidgets('notifikasi mati: gagal membuka pengaturan memberi Snack', (
    tester,
  ) async {
    _tall(tester);
    final _FakePermissions perms = _FakePermissions(
      enabled: false,
      opens: false,
    );
    await tester.pumpWidget(_app(_FakeActions(), permissions: perms));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('notif_off_open_settings')));
    await tester.pump();
    expect(
      find.text(
        'Pengaturan HP belum bisa dibuka. Coba buka lewat Info aplikasi, ya.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('notifikasi mati: Nanti saja menampilkan riwayat', (
    tester,
  ) async {
    _tall(tester);
    await tester.pumpWidget(
      _app(_FakeActions(), permissions: _FakePermissions(enabled: false)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('notif_off_later')));
    await tester.pumpAndSettle();
    expect(find.text('Notifikasi belum aktif'), findsNothing);
    expect(find.text('Belum ada notifikasi'), findsOneWidget);
  });
}
