import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/auth/data/session_profile.dart';
import 'package:relaxplan/features/auth/state/session_controller.dart';
import 'package:relaxplan/features/auth/state/session_state.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/sleep/state/sleep_log_providers.dart';
import 'package:relaxplan/features/stats/data/recap_image_service.dart';
import 'package:relaxplan/features/stats/state/stats_providers.dart';
import 'package:relaxplan/features/stats/ui/share_recap_screen.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';

import '../tasks/task_fixtures.dart';

class _Session extends SessionController {
  @override
  SessionState build() => const SignedIn(
    SessionProfile(
      name: 'Uji Coba',
      email: 'uji@example.test',
      emailVerified: true,
    ),
  );
}

// Kamis 3 Des 2026; minggu 30 Nov sampai 6 Des.
final DateTime _now = DateTime(2026, 12, 3, 10);

class _FakeService implements RecapImageService {
  _FakeService({this.saveResult = RecapSaveResult.saved});

  RecapSaveResult saveResult;
  int shared = 0;
  int saves = 0;
  int settings = 0;

  @override
  Future<bool> share(Uint8List png, {required String fileName}) async {
    shared++;
    return true;
  }

  @override
  Future<RecapSaveResult> saveToGallery(Uint8List png) async {
    saves++;
    return saveResult;
  }

  @override
  Future<bool> openAppSettings() async {
    settings++;
    return true;
  }
}

FocusSession _focus() => FocusSession(
  id: 'f1',
  kind: 'focus',
  plannedSeconds: 1500,
  actualSeconds: 1500,
  startedAt: '2026-12-02T03:00:00.000Z',
  endedAt: '2026-12-02T03:25:00.000Z',
  completed: true,
  createdAt: '2026-12-02T03:00:00.000Z',
  updatedAt: '2026-12-02T03:25:00.000Z',
  isDeleted: false,
);

SleepLog _log() => SleepLog(
  id: 's1',
  sleepDate: '2026-12-02',
  bedtime: '23:00',
  wakeTime: '06:30',
  createdAt: '2026-12-03T00:00:00.000Z',
  updatedAt: '2026-12-03T00:00:00.000Z',
  isDeleted: false,
);

Widget _app({RecapImageService? service}) {
  return ProviderScope(
    overrides: [
      clockProvider.overrideWithValue(() => _now),
      tasksProvider.overrideWith(
        (ref) => Stream<List<Task>>.value(<Task>[
          makeTask(
            id: 'a',
            title: 'Menulis laporan',
            status: TaskStatus.done,
            completedAt: '2026-12-02T03:00:00.000Z',
            categoryId: 'c1',
          ),
        ]),
      ),
      statsFocusProvider.overrideWith(
        (ref) => Stream<List<FocusSession>>.value(<FocusSession>[_focus()]),
      ),
      sleepLogsProvider.overrideWith(
        (ref) => Stream<List<SleepLog>>.value(<SleepLog>[_log()]),
      ),
      sessionControllerProvider.overrideWith(_Session.new),
      categoriesProvider.overrideWith(
        (ref) => Stream<List<Category>>.value(<Category>[makeCategory()]),
      ),
      if (service != null) recapImageServiceProvider.overrideWithValue(service),
    ],
    child: MaterialApp(
      theme: RbTheme.light(),
      locale: const Locale('id'),
      supportedLocales: const <Locale>[Locale('id')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const ShareRecapScreen(),
    ),
  );
}

/// Layar uji tinggi supaya ketiga sakelar di bawah pratinjau ikut dibangun
/// (ListView membangun item secara lazy).
Future<void> _open(WidgetTester tester, {RecapImageService? service}) async {
  tester.view.physicalSize = const Size(800, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_app(service: service));
  await tester.pumpAndSettle();
}

/// Merekam kartu memakai `toImage` (async nyata), jadi ketukan dijalankan di
/// `runAsync`.
Future<void> _tapAsync(WidgetTester tester, Key key) async {
  await tester.runAsync(() async {
    await tester.tap(find.byKey(key));
    await Future<void>.delayed(const Duration(milliseconds: 300));
  });
  await tester.pumpAndSettle();
}

Future<void> _toggle(WidgetTester tester, int index) async {
  final Finder tile = find.byKey(Key('share_option_$index'));
  await tester.ensureVisible(tile);
  await tester.pumpAndSettle();
  await tester.tap(tile);
  await tester.pumpAndSettle();
}

bool _isOn(WidgetTester tester, int index) =>
    tester.widget<SwitchListTile>(find.byKey(Key('share_option_$index'))).value;

void main() {
  testWidgets('tiga sakelar OFF dan kartu hanya data umum', (tester) async {
    await _open(tester);

    for (int i = 0; i < 3; i++) {
      expect(_isOn(tester, i), isFalse);
    }
    expect(find.byKey(const Key('share_card_tasks')), findsNothing);
    expect(find.byKey(const Key('share_card_sleep')), findsNothing);
    expect(find.byKey(const Key('share_card_name')), findsNothing);
    expect(find.text('Menulis laporan'), findsNothing);
    expect(find.text('Uji Coba'), findsNothing);
  });

  testWidgets(
    'Nama tugas menampilkan judul tugas selesai, OFF menyembunyikan',
    (tester) async {
      await _open(tester);

      await _toggle(tester, 0);
      expect(find.text('Menulis laporan'), findsOneWidget);

      await _toggle(tester, 0);
      expect(find.text('Menulis laporan'), findsNothing);
    },
  );

  testWidgets('Namaku dan Data tidur menambah baris di kartu', (tester) async {
    await _open(tester);

    await _toggle(tester, 2);
    expect(find.byKey(const Key('share_card_name')), findsOneWidget);
    expect(find.text('Uji Coba'), findsOneWidget);

    await _toggle(tester, 1);
    expect(find.byKey(const Key('share_card_sleep')), findsOneWidget);
  });

  testWidgets('sakelar tidak diingat: layar dibuka lagi, semuanya OFF', (
    tester,
  ) async {
    await _open(tester);
    await _toggle(tester, 0);
    await _toggle(tester, 2);
    expect(_isOn(tester, 0), isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    for (int i = 0; i < 3; i++) {
      expect(_isOn(tester, i), isFalse);
    }
  });

  testWidgets(
    'gaya Ringkas bawaan; Kategori menampilkan donat besar dan legenda',
    (tester) async {
      await _open(tester);
      expect(find.byKey(const Key('share_card_summary')), findsOneWidget);
      expect(find.byKey(const Key('share_card_legend')), findsNothing);

      await tester.tap(find.byKey(const Key('share_style_1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('share_card_summary')), findsNothing);
      expect(find.byKey(const Key('share_card_donut_big')), findsOneWidget);
      expect(find.byKey(const Key('share_card_legend')), findsOneWidget);
      expect(find.text('Kuliah'), findsOneWidget);
    },
  );

  testWidgets('gaya Fokus menampilkan cincin waktu fokus, sesi, hari terbaik', (
    tester,
  ) async {
    await _open(tester);
    await tester.tap(find.byKey(const Key('share_style_2')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('share_card_focus_ring')), findsOneWidget);
    expect(find.byKey(const Key('share_card_focus_stats')), findsOneWidget);
    expect(find.byKey(const Key('share_card_summary')), findsNothing);
    expect(find.text('1 sesi'), findsOneWidget);
  });

  testWidgets('Bagikan langsung membuka sheet sistem, tanpa sheet tujuan', (
    tester,
  ) async {
    final _FakeService service = _FakeService();
    await _open(tester, service: service);

    await _tapAsync(tester, const Key('share_send'));
    expect(service.shared, 1);
    expect(find.text('Bagikan ke'), findsNothing);
    expect(find.text('Salin gambar'), findsNothing);
  });

  testWidgets('Simpan ke galeri berhasil: toast tersimpan', (tester) async {
    final _FakeService service = _FakeService();
    await _open(tester, service: service);

    await _tapAsync(tester, const Key('share_save'));
    expect(service.saves, 1);
    expect(find.text('Kartu tersimpan di galeri.'), findsOneWidget);
  });

  testWidgets('izin ditolak: dialog tenang, Bagikan saja membagikan', (
    tester,
  ) async {
    final _FakeService service = _FakeService(
      saveResult: RecapSaveResult.denied,
    );
    await _open(tester, service: service);

    await _tapAsync(tester, const Key('share_save'));
    expect(find.byKey(const Key('share_permission_dialog')), findsOneWidget);
    expect(find.text('Buka pengaturan'), findsOneWidget);

    await _tapAsync(tester, const Key('share_permission_share'));
    expect(service.shared, 1);
    expect(find.byKey(const Key('share_permission_dialog')), findsNothing);
  });

  testWidgets('izin ditolak: Buka pengaturan membuka info aplikasi', (
    tester,
  ) async {
    final _FakeService service = _FakeService(
      saveResult: RecapSaveResult.denied,
    );
    await _open(tester, service: service);

    await _tapAsync(tester, const Key('share_save'));
    await _tapAsync(tester, const Key('share_permission_settings'));
    expect(service.settings, 1);
    expect(service.shared, 0);
  });

  testWidgets('gagal selain izin: toast gambar belum bisa disimpan', (
    tester,
  ) async {
    final _FakeService service = _FakeService(
      saveResult: RecapSaveResult.failed,
    );
    await _open(tester, service: service);

    await _tapAsync(tester, const Key('share_save'));
    expect(
      find.text('Gambar belum bisa disimpan. Coba lagi ya.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('share_permission_dialog')), findsNothing);
  });
}
