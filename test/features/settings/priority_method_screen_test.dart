import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/settings/state/settings_actions.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/settings/ui/priority_method_screen.dart';

class _Actions extends Fake implements SettingsActions {
  _Actions({this.ok = true});

  final bool ok;
  final List<String> calls = <String>[];

  @override
  Future<bool> setPriorityMethod(String method) async {
    calls.add(method);
    return ok;
  }
}

SettingsRow _row(String method) {
  return SettingsRow(
    id: 'me',
    bedtime: '21:00',
    sleepTargetMinutes: 480,
    sleepReminderEnabled: true,
    midsleepAffirmationEnabled: true,
    sleepConflictHintEnabled: true,
    reminderOffsets: '1440,60,0',
    hideTitleOnLockscreen: false,
    dayStartHour: 4,
    defaultView: 'list',
    priorityMethod: method,
    pomodoroFocusMinutes: AppConstants.defaultPomodoroFocusMinutes,
    pomodoroShortBreakMinutes: AppConstants.defaultPomodoroShortBreakMinutes,
    pomodoroLongBreakMinutes: AppConstants.defaultPomodoroLongBreakMinutes,
    pomodoroCycles: AppConstants.defaultPomodoroCycles,
    theme: AppConstants.defaultTheme,
  );
}

void main() {
  Future<void> pump(
    WidgetTester tester,
    _Actions actions, {
    String method = 'level',
  }) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final GoRouter router = GoRouter(
      initialLocation: '/start',
      routes: <RouteBase>[
        GoRoute(
          path: '/start',
          builder: (_, _) => const Scaffold(body: Text('layar:awal')),
          routes: <RouteBase>[
            GoRoute(
              path: 'priority',
              builder: (_, _) => const PriorityMethodScreen(),
            ),
          ],
        ),
        GoRoute(
          path: AppRoutes.eisenhower,
          builder: (_, _) => const Scaffold(body: Text('layar:eisenhower')),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith((ref) => Stream.value(_row(method))),
          settingsActionsProvider.overrideWithValue(actions),
        ],
        child: MaterialApp.router(theme: RbTheme.light(), routerConfig: router),
      ),
    );
    unawaited(router.push('/start/priority'));
    await tester.pumpAndSettle();
  }

  testWidgets('Simpan Penting & mendesak menyimpan lalu kembali ke pemanggil', (
    tester,
  ) async {
    final _Actions actions = _Actions();
    await pump(tester, actions);

    expect(find.text(AppTexts.priorityMethodTitle), findsOneWidget);
    await tester.tap(find.byKey(const Key('priority_method_matrix')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('priority_method_save')));
    await tester.pumpAndSettle();

    expect(actions.calls, <String>['matrix']);
    // Eisenhower dibuka pemanggil (ensureMatrixMethod), bukan layar ini.
    expect(find.text('layar:awal'), findsOneWidget);
    expect(find.text('layar:eisenhower'), findsNothing);
  });

  testWidgets('pilihan awal mengikuti pengaturan; Simpan Biasa kembali', (
    tester,
  ) async {
    final _Actions actions = _Actions();
    await pump(tester, actions, method: 'matrix');

    // Cara tersimpan = matrix: berpindah ke Biasa lalu simpan.
    await tester.tap(find.byKey(const Key('priority_method_level')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('priority_method_save')));
    await tester.pumpAndSettle();

    expect(actions.calls, <String>['level']);
    expect(find.text('layar:awal'), findsOneWidget);
  });

  testWidgets('Simpan tanpa mengubah pilihan menyimpan cara tersimpan', (
    tester,
  ) async {
    final _Actions actions = _Actions();
    await pump(tester, actions, method: 'matrix');

    await tester.tap(find.byKey(const Key('priority_method_save')));
    await tester.pumpAndSettle();

    expect(actions.calls, <String>['matrix']);
  });

  testWidgets('gagal menyimpan menampilkan pesan dan tetap di layar', (
    tester,
  ) async {
    final _Actions actions = _Actions(ok: false);
    await pump(tester, actions);

    await tester.tap(find.byKey(const Key('priority_method_save')));
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.settingsSaveFailed), findsOneWidget);
    expect(find.text(AppTexts.priorityMethodTitle), findsOneWidget);
  });
}
