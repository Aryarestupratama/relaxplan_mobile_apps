import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/focus/data/active_focus.dart';
import 'package:relaxplan/features/focus/data/focus_values.dart';
import 'package:relaxplan/features/focus/state/focus_controller.dart';
import 'package:relaxplan/features/focus/state/focus_providers.dart';
import 'package:relaxplan/features/focus/state/focus_state.dart';
import 'package:relaxplan/features/focus/state/focus_wakelock.dart';
import 'package:relaxplan/features/focus/ui/focus_screen.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/shared/widgets/app_segmented_control.dart';

import '../../a11y/a11y_helpers.dart';
import '../tasks/task_fixtures.dart';

/// Controller palsu: keadaan awal ditentukan tes dan tidak menyentuh basis
/// data, jam, maupun notifikasi.
class _FakeFocusController extends FocusController {
  _FakeFocusController(this.initial);

  final FocusState initial;
  int starts = 0;
  int stops = 0;
  int completes = 0;
  int dismisses = 0;
  int breaks = 0;
  int continues = 0;
  int extensions = 0;
  String? startedTaskId;
  String? startedKind;
  int? startedExtra;

  @override
  FocusState build() => initial;

  @override
  Future<bool> start({
    String? taskId,
    String kind = FocusKind.focus,
    int extraMinutes = 0,
  }) async {
    starts++;
    startedTaskId = taskId;
    startedKind = kind;
    startedExtra = extraMinutes;
    state = FocusRunning(
      ActiveFocus(startedAt: _now, plannedSeconds: 1500, taskId: taskId),
    );
    return true;
  }

  @override
  Future<bool> stop() async {
    stops++;
    state = const FocusSummary(
      FocusResult(plannedSeconds: 1500, actualSeconds: 600, completed: false),
    );
    return true;
  }

  @override
  Future<bool> completeIfDue() async {
    completes++;
    return false;
  }

  @override
  Future<bool> startBreak() async {
    breaks++;
    state = FocusRunning(
      ActiveFocus(
        startedAt: _now,
        plannedSeconds: 300,
        kind: FocusKind.shortBreak,
      ),
    );
    return true;
  }

  @override
  Future<bool> continueFocus() async {
    continues++;
    state = FocusRunning(ActiveFocus(startedAt: _now, plannedSeconds: 1500));
    return true;
  }

  @override
  Future<bool> extendBreak() async {
    extensions++;
    return true;
  }

  @override
  void dismissSummary() {
    dismisses++;
    state = const FocusIdle();
  }
}

/// Wakelock palsu: mencatat urutan nyala (true) dan lepas (false).
class _RecordingWakelock implements FocusWakelock {
  final List<bool> calls = <bool>[];

  @override
  Future<void> set({required bool enabled}) async => calls.add(enabled);
}

final DateTime _now = DateTime.utc(2026, 12, 12, 10);

Widget _app(
  _FakeFocusController controller, {
  String? taskId,
  DateTime? clockNow,
  Task? task,
  _RecordingWakelock? wakelock,
}) {
  final GoRouter router = GoRouter(
    initialLocation: AppRoutes.focusPath(taskId: taskId),
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const Scaffold(body: Text('layar:home')),
      ),
      GoRoute(
        path: AppRoutes.focus,
        builder: (context, state) => FocusScreen(
          taskId: state.uri.queryParameters[AppRoutes.focusTaskQuery],
        ),
      ),
    ],
  );
  return ProviderScope(
    overrides: [
      focusControllerProvider.overrideWith(() => controller),
      focusMinutesProvider.overrideWithValue(
        (kind) => switch (kind) {
          FocusKind.shortBreak => 5,
          FocusKind.longBreak => 15,
          _ => 25,
        },
      ),
      focusCyclesProvider.overrideWithValue(4),
      clockProvider.overrideWithValue(() => clockNow ?? _now),
      focusSessionsTodayProvider.overrideWith((ref) => Stream<int>.value(1)),
      allSubtasksProvider.overrideWith(
        (ref) => Stream<List<Subtask>>.value(const <Subtask>[]),
      ),
      taskByIdProvider.overrideWith((ref, id) => Stream<Task?>.value(task)),
      focusWakelockProvider.overrideWithValue(wakelock ?? _RecordingWakelock()),
    ],
    child: MaterialApp.router(
      // Pengurangan gerak: napas cincin (loop tak hingga) dan pergantian fase
      // tidak menahan `pumpAndSettle`.
      builder: (BuildContext context, Widget? child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child!,
      ),
      theme: RbTheme.light(),
      locale: const Locale('id'),
      supportedLocales: const <Locale>[Locale('id')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: router,
    ),
  );
}

ActiveFocus _running({DateTime? startedAt}) =>
    ActiveFocus(startedAt: startedAt ?? _now, plannedSeconds: 1500);

/// Membuang layar sebelum tes selesai supaya timer hitung mundur berhenti.
Future<void> _dispose(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
}

/// Mengetuk widget yang bisa berada di luar layar uji (800 x 600): geser
/// dulu, tunggu, baru ketuk. `ensureVisible` saja tidak memanggil `pump`,
/// jadi `tap` langsung sesudahnya memakai posisi lama dan meleset.
Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
}

void main() {
  testWidgets('siap mulai (mockup 22): segmen, cincin, kartu, sesi hari ini', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_FakeFocusController(const FocusIdle())));
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.focusTitle), findsWidgets);
    expect(find.text(AppTexts.focusKindShort), findsOneWidget);
    expect(find.text(AppTexts.focusKindLong), findsOneWidget);
    expect(find.text('25:00'), findsOneWidget);
    expect(find.text('+5 menit'), findsOneWidget);
    expect(find.text(AppTexts.focusTaskLabel), findsNothing);
    expect(find.text(AppTexts.focusNoTask), findsOneWidget);
    expect(find.byKey(const Key('focus_pick_task_button')), findsOneWidget);
    expect(find.text(AppTexts.focusSessionToday(1, 4)), findsOneWidget);
    expect(find.byKey(const Key('focus_cycle_dot_3')), findsNothing);
    expect(find.byKey(const Key('focus_start_button')), findsOneWidget);
    // Tanpa tugas, tidak ada tautan "Mulai tanpa memilih tugas".
    expect(find.byKey(const Key('focus_start_no_task_button')), findsNothing);
    expect(find.byKey(const Key('focus_jeda_hint')), findsNothing);
    expect(find.byKey(const Key('focus_settings_button')), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets(
    'layar menyala selama sesi berjalan, dilepas saat layar ditutup',
    (tester) async {
      final _RecordingWakelock wakelock = _RecordingWakelock();
      await tester.pumpWidget(
        _app(_FakeFocusController(const FocusIdle()), wakelock: wakelock),
      );
      await tester.pumpAndSettle();
      expect(wakelock.calls, isEmpty);

      await _tapVisible(tester, find.byKey(const Key('focus_start_button')));
      await tester.pumpAndSettle();
      expect(wakelock.calls, <bool>[true]);

      await _dispose(tester);
      expect(wakelock.calls, <bool>[true, false]);
    },
  );

  testWidgets('layar dilepas begitu sesi dihentikan (ringkasan)', (
    tester,
  ) async {
    final _RecordingWakelock wakelock = _RecordingWakelock();
    final _FakeFocusController controller = _FakeFocusController(
      FocusRunning(_running()),
    );
    await tester.pumpWidget(_app(controller, wakelock: wakelock));
    await tester.pumpAndSettle();
    expect(wakelock.calls, <bool>[true]);

    await controller.stop();
    await tester.pumpAndSettle();
    expect(wakelock.calls, <bool>[true, false]);
    await _dispose(tester);
    expect(wakelock.calls, <bool>[true, false]);
  });

  testWidgets('+5 menit menambah lama sesi ini dan ikut ke controller', (
    tester,
  ) async {
    final _FakeFocusController controller = _FakeFocusController(
      const FocusIdle(),
    );
    await tester.pumpWidget(_app(controller));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('focus_extend_chip')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('focus_extend_chip')));
    await tester.pumpAndSettle();
    expect(find.text('35:00'), findsOneWidget);

    await _tapVisible(tester, find.byKey(const Key('focus_start_button')));
    await tester.pumpAndSettle();
    expect(controller.startedKind, FocusKind.focus);
    expect(controller.startedExtra, 10);
    await _dispose(tester);
  });

  testWidgets('+5 menit berhenti di batas tambahan', (tester) async {
    await tester.pumpWidget(_app(_FakeFocusController(const FocusIdle())));
    await tester.pumpAndSettle();

    for (int i = 0; i < 12; i++) {
      await tester.tap(find.byKey(const Key('focus_extend_chip')));
      await tester.pumpAndSettle();
    }
    expect(find.text('85:00'), findsOneWidget);
    await tester.tap(find.byKey(const Key('focus_extend_chip')));
    await tester.pumpAndSettle();
    expect(find.text('85:00'), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('segmen istirahat: lama dari pengaturan, tanpa kartu tugas', (
    tester,
  ) async {
    final _FakeFocusController controller = _FakeFocusController(
      const FocusIdle(),
    );
    await tester.pumpWidget(_app(controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppTexts.focusKindShort));
    await tester.pumpAndSettle();
    expect(find.text('05:00'), findsOneWidget);
    expect(find.text(AppTexts.focusTaskLabel), findsNothing);
    expect(find.byKey(const Key('focus_jeda_hint')), findsNothing);

    await tester.tap(find.text(AppTexts.focusKindLong));
    await tester.pumpAndSettle();
    expect(find.text('15:00'), findsOneWidget);

    await _tapVisible(tester, find.byKey(const Key('focus_start_button')));
    await tester.pumpAndSettle();
    expect(controller.startedKind, FocusKind.longBreak);
    expect(controller.startedTaskId, isNull);
    await _dispose(tester);
  });

  testWidgets('mengganti segmen mengembalikan tambahan menit ke nol', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_FakeFocusController(const FocusIdle())));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('focus_extend_chip')));
    await tester.pumpAndSettle();
    expect(find.text('30:00'), findsOneWidget);
    await tester.tap(find.text(AppTexts.focusKindShort));
    await tester.pumpAndSettle();
    // Judul AppBar juga bertulisan "Fokus"; ketuk yang ada di kontrol segmen.
    await tester.tap(
      find.descendant(
        of: find.byType(AppSegmentedControl<String>),
        matching: find.text(AppTexts.focusTitle),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('25:00'), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('"Mulai tanpa memilih tugas" memulai tanpa tugas terikat', (
    tester,
  ) async {
    final _FakeFocusController controller = _FakeFocusController(
      const FocusIdle(),
    );
    await tester.pumpWidget(_app(controller, taskId: 'task-1'));
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.focusStartNoTask), findsOneWidget);
    await _tapVisible(
      tester,
      find.byKey(const Key('focus_start_no_task_button')),
    );
    await tester.pumpAndSettle();

    expect(controller.starts, 1);
    expect(controller.startedTaskId, isNull);
    await _dispose(tester);
  });

  testWidgets('mulai meneruskan tugas dari rute lalu menampilkan timer', (
    tester,
  ) async {
    final _FakeFocusController controller = _FakeFocusController(
      const FocusIdle(),
    );
    await tester.pumpWidget(_app(controller, taskId: 'task-1'));
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.byKey(const Key('focus_start_button')));
    await tester.pumpAndSettle();

    expect(controller.starts, 1);
    expect(controller.startedTaskId, 'task-1');
    expect(find.text('25:00'), findsOneWidget);
    expect(find.text(AppTexts.focusRingCaption), findsOneWidget);
    expect(find.byKey(const Key('focus_close_button')), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('berjalan (mockup 23): cincin Fokus, judul tugas, Detail tugas', (
    tester,
  ) async {
    final _FakeFocusController controller = _FakeFocusController(
      FocusRunning(
        ActiveFocus(
          startedAt: _now,
          plannedSeconds: 1500,
          taskId: 'task-1',
          cycle: 2,
          cycles: 4,
        ),
      ),
    );
    await tester.pumpWidget(
      _app(
        controller,
        task: makeTask(id: 'task-1', title: 'Olah data'),
      ),
    );
    await tester.pump();

    expect(find.text(AppTexts.focusRingCaption), findsOneWidget);
    expect(find.text('Olah data'), findsOneWidget);
    expect(find.byKey(const Key('focus_detail_button')), findsOneWidget);
    expect(find.byKey(const Key('focus_close_button')), findsOneWidget);
    expect(find.byKey(const Key('focus_settings_button')), findsNothing);
    expect(find.text(AppTexts.focusTaskLabel), findsNothing);
    await _dispose(tester);
  });

  testWidgets(
    'berjalan tanpa tugas: judul tugas dan Detail tugas tersembunyi',
    (tester) async {
      await tester.pumpWidget(
        _app(_FakeFocusController(FocusRunning(_running()))),
      );
      await tester.pump();

      expect(find.byKey(const Key('focus_detail_button')), findsNothing);
      expect(find.byKey(const Key('focus_running_task_title')), findsNothing);
      expect(find.byKey(const Key('focus_close_button')), findsOneWidget);
      await _dispose(tester);
    },
  );

  testWidgets('istirahat (mockup 27): pil jenis, cincin, tanpa X dan gerigi', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        _FakeFocusController(
          FocusRunning(
            ActiveFocus(
              startedAt: _now,
              plannedSeconds: 300,
              kind: FocusKind.shortBreak,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text(AppTexts.focusBreakShortTitle), findsOneWidget);
    expect(find.byKey(const Key('focus_settings_button')), findsNothing);
    expect(find.byKey(const Key('focus_close_button')), findsNothing);
    expect(find.text(AppTexts.focusKindShort), findsOneWidget);
    expect(find.text(AppTexts.focusRemainingCaption), findsNothing);
    expect(find.textContaining('Sesi 1 dari'), findsNothing);
    expect(find.text(AppTexts.focusExtend), findsOneWidget);
    expect(find.text(AppTexts.focusBreakFree), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('timer berjalan: sisa waktu dari cap waktu mulai', (
    tester,
  ) async {
    final DateTime clockNow = _now.add(const Duration(minutes: 10));
    await tester.pumpWidget(
      _app(_FakeFocusController(FocusRunning(_running())), clockNow: clockNow),
    );
    await tester.pump();

    expect(find.text('15:00'), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('keluar dari sesi (mockup 25): dialog lalu stop dan ringkasan', (
    tester,
  ) async {
    final _FakeFocusController controller = _FakeFocusController(
      FocusRunning(_running()),
    );
    await tester.pumpWidget(_app(controller));
    await tester.pump();

    await tester.tap(find.byKey(const Key('focus_close_button')));
    await tester.pumpAndSettle();
    expect(find.text(AppTexts.focusExitTitle), findsOneWidget);
    expect(find.text(AppTexts.focusExitMessage), findsOneWidget);
    expect(controller.stops, 0);

    await tester.tap(find.byKey(const Key('focus_exit_confirm')));
    await tester.pumpAndSettle();

    expect(controller.stops, 1);
    expect(find.text(AppTexts.focusStoppedTitle), findsOneWidget);
    // Mockup 26: kalimat menyebut menit yang sudah terpakai, tanpa X/gerigi,
    // tanpa statistik, kartu tugas, atau tawaran istirahat.
    expect(find.text(AppTexts.focusStoppedBodyMinutes(10)), findsOneWidget);
    expect(find.text(AppTexts.focusAgain), findsOneWidget);
    expect(find.text(AppTexts.focusBackHome), findsOneWidget);
    expect(find.byKey(const Key('focus_close_button')), findsNothing);
    expect(find.byKey(const Key('focus_settings_button')), findsNothing);
    expect(find.byKey(const Key('focus_break_button')), findsNothing);
    expect(find.text(AppTexts.focusStatTime), findsNothing);
    await _dispose(tester);
  });

  testWidgets('sesi dihentikan (mockup 26): di bawah semenit, Mulai lagi', (
    tester,
  ) async {
    final _FakeFocusController controller = _FakeFocusController(
      const FocusSummary(
        FocusResult(plannedSeconds: 1500, actualSeconds: 20, completed: false),
      ),
    );
    await tester.pumpWidget(_app(controller));
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.focusStoppedTitle), findsOneWidget);
    expect(find.text(AppTexts.focusStoppedBody), findsOneWidget);

    await tester.tap(find.byKey(const Key('focus_again_button')));
    await tester.pump();
    expect(controller.continues, 1);
    await _dispose(tester);
  });

  testWidgets('sesi dihentikan: Kembali ke Beranda menutup ringkasan', (
    tester,
  ) async {
    final _FakeFocusController controller = _FakeFocusController(
      const FocusSummary(
        FocusResult(plannedSeconds: 1500, actualSeconds: 720, completed: false),
      ),
    );
    await tester.pumpWidget(_app(controller));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('focus_finish_button')));
    await tester.pumpAndSettle();

    expect(controller.dismisses, 1);
    expect(find.text('layar:home'), findsOneWidget);
  });

  testWidgets('waktu sudah habis: layar meminta pencatatan sesi', (
    tester,
  ) async {
    final _FakeFocusController controller = _FakeFocusController(
      FocusRunning(_running()),
    );
    await tester.pumpWidget(
      _app(controller, clockNow: _now.add(const Duration(minutes: 30))),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('00:00'), findsOneWidget);
    expect(controller.completes, greaterThanOrEqualTo(1));
    await _dispose(tester);
  });

  testWidgets('ringkasan selesai: ucapan hangat, Selesai menutup layar', (
    tester,
  ) async {
    final _FakeFocusController controller = _FakeFocusController(
      const FocusSummary(
        FocusResult(plannedSeconds: 1500, actualSeconds: 1500, completed: true),
      ),
    );
    await tester.pumpWidget(_app(controller));
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.focusDoneTitle), findsOneWidget);
    expect(find.text(AppTexts.focusDoneBody), findsOneWidget);
    expect(find.text('25 menit'), findsOneWidget);
    expect(find.text(AppTexts.focusStatSessions(1)), findsOneWidget);
    expect(find.text('1/4'), findsOneWidget);
    expect(find.text(AppTexts.focusBackHome), findsOneWidget);
    expect(find.byKey(const Key('focus_settings_button')), findsOneWidget);

    await _tapVisible(tester, find.byKey(const Key('focus_finish_button')));
    await tester.pumpAndSettle();

    expect(controller.dismisses, 1);
    expect(find.text('layar:home'), findsOneWidget);
  });

  testWidgets('ringkasan: Sesi berikutnya langsung memulai fokus berikutnya', (
    tester,
  ) async {
    final _FakeFocusController controller = _FakeFocusController(
      const FocusSummary(
        FocusResult(plannedSeconds: 1500, actualSeconds: 1500, completed: true),
      ),
    );
    await tester.pumpWidget(_app(controller));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('focus_again_button')));
    await tester.pump();

    expect(controller.continues, 1);
    expect(find.byKey(const Key('focus_close_button')), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('ringkasan fokus menawarkan istirahat, layar istirahat tampil', (
    tester,
  ) async {
    final _FakeFocusController controller = _FakeFocusController(
      const FocusSummary(
        FocusResult(plannedSeconds: 1500, actualSeconds: 1500, completed: true),
      ),
    );
    await tester.pumpWidget(_app(controller));
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.byKey(const Key('focus_break_button')));
    await tester.pump();

    expect(controller.breaks, 1);
    expect(find.text(AppTexts.focusBreakShortTitle), findsOneWidget);
    expect(find.text(AppTexts.focusBreakHint), findsOneWidget);
    expect(find.text(AppTexts.focusBreakHintBody), findsNothing);
    expect(find.text(AppTexts.focusBreakWaterTitle), findsOneWidget);
    expect(find.text(AppTexts.focusBreakStretchTitle), findsOneWidget);
    expect(find.text(AppTexts.focusBreakEyesTitle), findsOneWidget);
    expect(find.text(AppTexts.focusBreakFree), findsOneWidget);
    expect(find.text(AppTexts.lifestyleNote), findsNothing);
    expect(find.text('05:00'), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('istirahat: Lanjut fokus dan Perpanjang memanggil controller', (
    tester,
  ) async {
    final _FakeFocusController controller = _FakeFocusController(
      FocusRunning(
        ActiveFocus(
          startedAt: _now,
          plannedSeconds: 300,
          kind: FocusKind.longBreak,
        ),
      ),
    );
    await tester.pumpWidget(_app(controller));
    await tester.pump();
    expect(find.text(AppTexts.focusBreakLongTitle), findsOneWidget);
    expect(find.text(AppTexts.focusKindLong), findsOneWidget);

    await tester.tap(find.byKey(const Key('focus_extend_button')));
    await tester.pump();
    expect(controller.extensions, 1);

    await tester.tap(find.byKey(const Key('focus_continue_button')));
    await tester.pump();
    expect(controller.continues, 1);
    await _dispose(tester);
  });

  testWidgets('istirahat: kartu pengingat hanya penanda dan boleh diabaikan', (
    tester,
  ) async {
    final _FakeFocusController controller = _FakeFocusController(
      FocusRunning(
        ActiveFocus(
          startedAt: _now,
          plannedSeconds: 300,
          kind: FocusKind.shortBreak,
        ),
      ),
    );
    await tester.pumpWidget(_app(controller));
    await tester.pump();

    final Finder card = find.byKey(const Key('break_card_water'));
    await tester.ensureVisible(card);
    await tester.tap(
      find.descendant(of: card, matching: find.byType(InkResponse)),
    );
    await tester.pump();

    // Tidak ada efek samping selain tampilan: tidak ada pemanggilan controller.
    expect(controller.stops + controller.continues + controller.extensions, 0);
    await _dispose(tester);
  });

  testWidgets('ringkasan istirahat: Lanjut fokus dan catatan gaya hidup', (
    tester,
  ) async {
    final _FakeFocusController controller = _FakeFocusController(
      const FocusSummary(
        FocusResult(
          plannedSeconds: 300,
          actualSeconds: 300,
          completed: true,
          kind: FocusKind.shortBreak,
        ),
      ),
    );
    await tester.pumpWidget(_app(controller));
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.focusBreakDoneTitle), findsOneWidget);
    expect(find.text(AppTexts.lifestyleNote), findsOneWidget);
    expect(find.byKey(const Key('focus_break_button')), findsNothing);

    await tester.tap(find.byKey(const Key('focus_continue_button')));
    await tester.pump();
    expect(controller.continues, 1);
    await _dispose(tester);
  });

  testWidgets(
    'tombol tutup saat berjalan: "Lanjut fokus" menutup dialog, sesi tetap',
    (tester) async {
      final _FakeFocusController controller = _FakeFocusController(
        FocusRunning(_running()),
      );
      await tester.pumpWidget(_app(controller));
      await tester.pump();

      await tester.tap(find.byKey(const Key('focus_close_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('focus_exit_continue')));
      await tester.pumpAndSettle();

      expect(find.text(AppTexts.focusExitTitle), findsNothing);
      expect(find.text('layar:home'), findsNothing);
      expect(controller.stops, 0);
    },
  );

  testWidgets('aksesibilitas: target sentuh dan teks 200% (siap mulai)', (
    tester,
  ) async {
    useNarrowScreenWithLargeText(tester);
    await tester.pumpWidget(_app(_FakeFocusController(const FocusIdle())));
    await tester.pumpAndSettle();

    await expectAccessibleTargets(tester);
    await _dispose(tester);
  });

  testWidgets('aksesibilitas: target sentuh dan teks 200% (berjalan)', (
    tester,
  ) async {
    useNarrowScreenWithLargeText(tester);
    await tester.pumpWidget(
      _app(_FakeFocusController(FocusRunning(_running()))),
    );
    await tester.pump();

    await expectAccessibleTargets(tester);
    await _dispose(tester);
  });

  testWidgets('aksesibilitas: target sentuh dan teks 200% (berjalan, tugas)', (
    tester,
  ) async {
    useNarrowScreenWithLargeText(tester);
    await tester.pumpWidget(
      _app(
        _FakeFocusController(
          FocusRunning(
            ActiveFocus(
              startedAt: _now,
              plannedSeconds: 1500,
              taskId: 'task-1',
            ),
          ),
        ),
        task: makeTask(id: 'task-1', title: 'Olah data praktikum'),
      ),
    );
    await tester.pump();

    await expectAccessibleTargets(tester);
    await _dispose(tester);
  });

  testWidgets('aksesibilitas: target sentuh dan teks 200% (istirahat)', (
    tester,
  ) async {
    useNarrowScreenWithLargeText(tester);
    await tester.pumpWidget(
      _app(
        _FakeFocusController(
          FocusRunning(
            ActiveFocus(
              startedAt: _now,
              plannedSeconds: 300,
              kind: FocusKind.shortBreak,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    await expectAccessibleTargets(tester);
    await _dispose(tester);
  });
}
