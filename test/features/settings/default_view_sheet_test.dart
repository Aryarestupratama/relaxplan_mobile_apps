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
import 'package:relaxplan/features/settings/data/settings_repository.dart';
import 'package:relaxplan/features/settings/state/settings_actions.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/settings/ui/default_view_sheet.dart';

class _Actions extends Fake implements SettingsActions {
  _Actions({this.ok = true});

  final bool ok;
  final List<String> calls = <String>[];

  @override
  Future<bool> setDefaultView(String view) async {
    calls.add(view);
    return ok;
  }
}

class _Repo extends Fake implements SettingsRepository {
  _Repo(this.row);

  SettingsRow row;

  @override
  Future<SettingsRow> read() async => row;
}

SettingsRow _row({String view = 'schedule', String method = 'level'}) {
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
    defaultView: view,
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
    _Actions actions,
    _Repo repo,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final GoRouter router = GoRouter(
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: Center(
              child: TextButton(
                key: const Key('open_sheet'),
                onPressed: () => unawaited(showDefaultViewSheet(context)),
                child: const Text('buka'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.priorityMethod,
          builder: (context, state) => Scaffold(
            body: Column(
              children: <Widget>[
                const Text('layar:cara'),
                TextButton(
                  key: const Key('stub_save'),
                  onPressed: () {
                    repo.row = repo.row.copyWith(priorityMethod: 'matrix');
                    Navigator.of(context).pop();
                  },
                  child: const Text('simpan'),
                ),
                TextButton(
                  key: const Key('stub_back'),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('kembali'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith((ref) => Stream.value(repo.row)),
          settingsActionsProvider.overrideWithValue(actions),
          settingsRepositoryProvider.overrideWithValue(repo),
        ],
        child: MaterialApp.router(theme: RbTheme.light(), routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open_sheet')));
    await tester.pumpAndSettle();
  }

  testWidgets('sheet memuat tiga pilihan, chip Bawaan, info, dan Simpan', (
    tester,
  ) async {
    await pump(tester, _Actions(), _Repo(_row()));

    expect(find.text(AppTexts.settingsScheduleViewTitle), findsOneWidget);
    expect(find.text(AppTexts.settingsScheduleViewIntro), findsOneWidget);
    expect(find.text(AppTexts.settingsScheduleViewBadge), findsOneWidget);
    expect(find.byKey(const Key('default_view_schedule')), findsOneWidget);
    expect(find.byKey(const Key('default_view_eisenhower')), findsOneWidget);
    expect(find.byKey(const Key('default_view_kanban')), findsOneWidget);
    expect(find.text(AppTexts.viewListLabel), findsNothing);
    expect(find.text(AppTexts.settingsScheduleViewInfo), findsOneWidget);
    expect(find.byKey(const Key('default_view_save')), findsOneWidget);
  });

  testWidgets('Simpan tanpa mengubah pilihan tidak menyimpan', (tester) async {
    final _Actions actions = _Actions();
    // Nilai lama `list` disorot sebagai Jadwal.
    await pump(tester, actions, _Repo(_row(view: 'list')));

    await tester.tap(find.byKey(const Key('default_view_save')));
    await tester.pumpAndSettle();

    expect(actions.calls, isEmpty);
    expect(find.byKey(const Key('default_view_save')), findsNothing);
  });

  testWidgets('memilih Kanban lalu Simpan menyimpan kanban', (tester) async {
    final _Actions actions = _Actions();
    await pump(tester, actions, _Repo(_row()));

    await tester.tap(find.byKey(const Key('default_view_kanban')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('default_view_save')));
    await tester.pumpAndSettle();

    expect(actions.calls, <String>['kanban']);
  });

  testWidgets('Eisenhower dengan cara level membuka Cara menilai prioritas', (
    tester,
  ) async {
    final _Actions actions = _Actions();
    await pump(tester, actions, _Repo(_row()));

    await tester.tap(find.byKey(const Key('default_view_eisenhower')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('default_view_save')));
    await tester.pumpAndSettle();
    expect(find.text('layar:cara'), findsOneWidget);
    expect(actions.calls, isEmpty);

    await tester.tap(find.byKey(const Key('stub_save')));
    await tester.pumpAndSettle();

    expect(actions.calls, <String>['matrix']);
  });

  testWidgets('kembali dari Cara menilai tanpa menyimpan tidak mengubah', (
    tester,
  ) async {
    final _Actions actions = _Actions();
    await pump(tester, actions, _Repo(_row()));

    await tester.tap(find.byKey(const Key('default_view_eisenhower')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('default_view_save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('stub_back')));
    await tester.pumpAndSettle();

    expect(actions.calls, isEmpty);
  });

  testWidgets('Eisenhower dengan cara matrix langsung tersimpan', (
    tester,
  ) async {
    final _Actions actions = _Actions();
    await pump(tester, actions, _Repo(_row(method: 'matrix')));

    await tester.tap(find.byKey(const Key('default_view_eisenhower')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('default_view_save')));
    await tester.pumpAndSettle();

    expect(find.text('layar:cara'), findsNothing);
    expect(actions.calls, <String>['matrix']);
  });

  testWidgets('gagal menyimpan menampilkan pesan', (tester) async {
    final _Actions actions = _Actions(ok: false);
    await pump(tester, actions, _Repo(_row()));

    await tester.tap(find.byKey(const Key('default_view_kanban')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('default_view_save')));
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.settingsSaveFailed), findsOneWidget);
  });
}
