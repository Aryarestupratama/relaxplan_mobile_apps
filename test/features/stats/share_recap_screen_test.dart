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
import 'package:relaxplan/features/sleep/state/sleep_log_providers.dart';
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

SleepLog _log() => SleepLog(
  id: 's1',
  sleepDate: '2026-12-02',
  bedtime: '23:00',
  wakeTime: '06:30',
  createdAt: '2026-12-03T00:00:00.000Z',
  updatedAt: '2026-12-03T00:00:00.000Z',
  isDeleted: false,
);

Widget _app() {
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
          ),
        ]),
      ),
      statsFocusProvider.overrideWith(
        (ref) => Stream<List<FocusSession>>.value(const <FocusSession>[]),
      ),
      sleepLogsProvider.overrideWith(
        (ref) => Stream<List<SleepLog>>.value(<SleepLog>[_log()]),
      ),
      sessionControllerProvider.overrideWith(_Session.new),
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
Future<void> _open(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_app());
  await tester.pumpAndSettle();
}

Future<void> _toggle(WidgetTester tester, int index) async {
  final Finder tile = find.byKey(Key('share_option_$index'));
  await tester.ensureVisible(tile);
  await tester.pumpAndSettle();
  await tester.tap(tile);
  await tester.pumpAndSettle();
}

bool _isOn(WidgetTester tester, int index) => tester
    .widget<SwitchListTile>(find.byKey(Key('share_option_$index')))
    .value;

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

  testWidgets('Nama tugas menampilkan judul tugas selesai, OFF menyembunyikan', (
    tester,
  ) async {
    await _open(tester);

    await _toggle(tester, 0);
    expect(find.text('Menulis laporan'), findsOneWidget);

    await _toggle(tester, 0);
    expect(find.text('Menulis laporan'), findsNothing);
  });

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
}
