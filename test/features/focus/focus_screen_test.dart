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
import 'package:relaxplan/features/focus/state/focus_state.dart';
import 'package:relaxplan/features/focus/ui/focus_screen.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';

import '../../a11y/a11y_helpers.dart';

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

  @override
  FocusState build() => initial;

  @override
  Future<bool> start({String? taskId}) async {
    starts++;
    startedTaskId = taskId;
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

final DateTime _now = DateTime.utc(2026, 12, 12, 10);

Widget _app(
  _FakeFocusController controller, {
  String? taskId,
  DateTime? clockNow,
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
      focusPlannedMinutesProvider.overrideWithValue(25),
      clockProvider.overrideWithValue(() => clockNow ?? _now),
      taskByIdProvider.overrideWith((ref, id) => Stream<Task?>.value(null)),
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

ActiveFocus _running({DateTime? startedAt}) =>
    ActiveFocus(startedAt: startedAt ?? _now, plannedSeconds: 1500);

/// Membuang layar sebelum tes selesai supaya timer hitung mundur berhenti.
Future<void> _dispose(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
}

void main() {
  testWidgets('siap mulai: lama sesi dari pengaturan dan tombol mulai', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_FakeFocusController(const FocusIdle())));
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.focusTitle), findsOneWidget);
    expect(find.text(AppTexts.focusPlanned(25)), findsOneWidget);
    expect(find.text(AppTexts.focusReadyHint), findsOneWidget);
    expect(find.text(AppTexts.focusNoTask), findsOneWidget);
    expect(find.byKey(const Key('focus_pick_task_button')), findsOneWidget);
    expect(find.byKey(const Key('focus_start_button')), findsOneWidget);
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

    await tester.tap(find.byKey(const Key('focus_start_button')));
    await tester.pumpAndSettle();

    expect(controller.starts, 1);
    expect(controller.startedTaskId, 'task-1');
    expect(find.text('25:00'), findsOneWidget);
    expect(find.text(AppTexts.focusRunningHint), findsOneWidget);
    expect(find.byKey(const Key('focus_stop_button')), findsOneWidget);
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

  testWidgets('hentikan sesi: memanggil stop lalu menampilkan ringkasan', (
    tester,
  ) async {
    final _FakeFocusController controller = _FakeFocusController(
      FocusRunning(_running()),
    );
    await tester.pumpWidget(_app(controller));
    await tester.pump();

    await tester.tap(find.byKey(const Key('focus_stop_button')));
    await tester.pumpAndSettle();

    expect(controller.stops, 1);
    expect(find.text(AppTexts.focusStoppedTitle), findsOneWidget);
    expect(find.text(AppTexts.focusStoppedBody), findsOneWidget);
    expect(find.text('Fokus selama 10 menit'), findsOneWidget);
    await _dispose(tester);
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
    expect(find.text('Fokus selama 25 menit'), findsOneWidget);

    await tester.tap(find.byKey(const Key('focus_finish_button')));
    await tester.pumpAndSettle();

    expect(controller.dismisses, 1);
    expect(find.text('layar:home'), findsOneWidget);
  });

  testWidgets('ringkasan: Mulai sesi lagi langsung memulai fokus berikutnya', (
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
    expect(find.byKey(const Key('focus_stop_button')), findsOneWidget);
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

    await tester.tap(find.byKey(const Key('focus_break_button')));
    await tester.pump();

    expect(controller.breaks, 1);
    expect(find.text(AppTexts.focusBreakShortTitle), findsOneWidget);
    expect(find.text(AppTexts.focusBreakHint), findsOneWidget);
    expect(find.text(AppTexts.focusBreakHintBody), findsOneWidget);
    expect(find.text(AppTexts.focusBreakWaterTitle), findsOneWidget);
    expect(find.text(AppTexts.focusBreakStretchTitle), findsOneWidget);
    expect(find.text(AppTexts.focusBreakEyesTitle), findsOneWidget);
    expect(find.text(AppTexts.focusBreakFree), findsOneWidget);
    expect(find.text(AppTexts.lifestyleNote), findsOneWidget);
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

    await tester.tap(find.byKey(const Key('focus_extend_button')));
    await tester.pump();
    expect(controller.extensions, 1);

    await tester.tap(find.byKey(const Key('focus_continue_button')));
    await tester.pump();
    expect(controller.continues, 1);
    expect(find.byKey(const Key('focus_stop_button')), findsOneWidget);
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
    'tombol tutup membawa kembali ke Beranda tanpa menghentikan sesi',
    (tester) async {
      final _FakeFocusController controller = _FakeFocusController(
        FocusRunning(_running()),
      );
      await tester.pumpWidget(_app(controller));
      await tester.pump();

      await tester.tap(find.byKey(const Key('focus_close_button')));
      await tester.pumpAndSettle();

      expect(find.text('layar:home'), findsOneWidget);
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
