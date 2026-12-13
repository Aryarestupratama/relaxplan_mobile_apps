import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/reminders/state/setup_providers.dart';
import 'package:relaxplan/features/reminders/ui/reminder_setup_screen.dart';
import 'package:relaxplan/features/settings/state/settings_actions.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';

import 'reminder_test_fakes.dart';

/// Pengganti [SettingsActions] yang mencatat panggilan tanpa basis data.
class _SleepActions extends Fake implements SettingsActions {
  final List<String> calls = <String>[];

  @override
  Future<bool> setBedtime(String bedtime) async {
    calls.add('bedtime:$bedtime');
    return true;
  }

  @override
  Future<bool> setSleepTargetMinutes(int minutes) async {
    calls.add('target:$minutes');
    return true;
  }
}

SettingsRow _settingsRow() {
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
    priorityMethod: 'level',
    pomodoroFocusMinutes: AppConstants.defaultPomodoroFocusMinutes,
    pomodoroShortBreakMinutes: AppConstants.defaultPomodoroShortBreakMinutes,
    pomodoroLongBreakMinutes: AppConstants.defaultPomodoroLongBreakMinutes,
    pomodoroCycles: AppConstants.defaultPomodoroCycles,
  );
}

Widget _app({
  required FakeReminderPermissions permissions,
  required FakeSettingsLauncher launcher,
  required FakeSetupPreferences prefs,
  required bool firstRun,
  _SleepActions? sleepActions,
  Stream<SettingsRow>? settings,
}) {
  final GoRouter router = GoRouter(
    initialLocation: '/setup',
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (context, state) => const Scaffold(body: Text('beranda')),
      ),
      GoRoute(
        path: '/setup',
        builder: (context, state) => ReminderSetupScreen(firstRun: firstRun),
      ),
    ],
  );
  return ProviderScope(
    overrides: [
      reminderPermissionsProvider.overrideWithValue(permissions),
      systemSettingsLauncherProvider.overrideWithValue(launcher),
      setupPreferencesProvider.overrideWithValue(prefs),
      reminderReplanRequestProvider.overrideWithValue(() {}),
      // Tanpa ini layar membuka basis data asli (kartu jam tidur membaca
      // pengaturan).
      settingsProvider.overrideWith(
        (ref) => settings ?? Stream<SettingsRow>.value(_settingsRow()),
      ),
      settingsActionsProvider.overrideWithValue(
        sleepActions ?? _SleepActions(),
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
  tester.view.physicalSize = const Size(800, 3200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('penjelasan tampil lebih dulu; izin tidak diminta otomatis', (
    tester,
  ) async {
    _tall(tester);
    final FakeReminderPermissions perms = FakeReminderPermissions();
    await tester.pumpWidget(
      _app(
        permissions: perms,
        launcher: FakeSettingsLauncher(),
        prefs: FakeSetupPreferences(),
        firstRun: true,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.setupTitle), findsOneWidget);
    expect(find.text(AppTexts.notifCardWhy), findsOneWidget);
    expect(find.text(AppTexts.notifCardAllow), findsOneWidget);
    expect(find.text(AppTexts.exactCardWhy), findsOneWidget);
    expect(perms.calls, isNot(contains('requestNotifications')));
    expect(perms.calls, isNot(contains('requestExactAlarms')));
  });

  testWidgets('kartu jam tidur: nilai, catatan gaya hidup, dan ubah target', (
    tester,
  ) async {
    _tall(tester);
    final _SleepActions actions = _SleepActions();
    await tester.pumpWidget(
      _app(
        permissions: FakeReminderPermissions(),
        launcher: FakeSettingsLauncher(),
        prefs: FakeSetupPreferences(),
        firstRun: true,
        sleepActions: actions,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.setupSleepTitle), findsOneWidget);
    expect(find.text('21.00'), findsOneWidget);
    expect(find.text('8 jam'), findsOneWidget);
    expect(find.text(AppTexts.lifestyleNote), findsOneWidget);

    await tester.tap(find.byKey(const Key('sleep_target_increase')));
    await tester.pumpAndSettle();
    expect(actions.calls, <String>['target:510']);
  });

  testWidgets('pengaturan gagal dibaca: kartu jam tidur tidak tampil', (
    tester,
  ) async {
    _tall(tester);
    await tester.pumpWidget(
      _app(
        permissions: FakeReminderPermissions(),
        launcher: FakeSettingsLauncher(),
        prefs: FakeSetupPreferences(),
        firstRun: true,
        settings: Stream<SettingsRow>.error(StateError('gagal')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.setupSleepTitle), findsNothing);
    // Izin notifikasi tetap bisa disiapkan.
    expect(find.text(AppTexts.notifCardWhy), findsOneWidget);
  });

  testWidgets('izinkan notifikasi: berubah menjadi Aktif', (tester) async {
    _tall(tester);
    final FakeReminderPermissions perms = FakeReminderPermissions();
    await tester.pumpWidget(
      _app(
        permissions: perms,
        launcher: FakeSettingsLauncher(),
        prefs: FakeSetupPreferences(),
        firstRun: true,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('notif_card_action')));
    await tester.pumpAndSettle();

    expect(perms.calls, contains('requestNotifications'));
    expect(find.text(AppTexts.notifCardOn), findsOneWidget);
    expect(find.byKey(const Key('notif_card_action')), findsNothing);
  });

  testWidgets('ditolak: kartu penjelasan dan tombol ke pengaturan', (
    tester,
  ) async {
    _tall(tester);
    final FakeReminderPermissions perms = FakeReminderPermissions(
      grantOnRequest: false,
    );
    await tester.pumpWidget(
      _app(
        permissions: perms,
        launcher: FakeSettingsLauncher(),
        prefs: FakeSetupPreferences(),
        firstRun: true,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('notif_card_action')));
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.notifCardDenied), findsOneWidget);
    expect(find.text(AppTexts.notifCardOpenSettings), findsOneWidget);

    await tester.tap(find.byKey(const Key('notif_card_action')));
    await tester.pumpAndSettle();
    expect(perms.calls, contains('openNotificationSettings'));
    expect(perms.calls.where((c) => c == 'requestNotifications').length, 1);
  });

  testWidgets('alarm tepat opsional dan panduan baterai', (tester) async {
    _tall(tester);
    final FakeReminderPermissions perms = FakeReminderPermissions();
    final FakeSettingsLauncher launcher = FakeSettingsLauncher();
    await tester.pumpWidget(
      _app(
        permissions: perms,
        launcher: launcher,
        prefs: FakeSetupPreferences(),
        firstRun: true,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('exact_card_action')));
    await tester.pumpAndSettle();
    expect(find.text(AppTexts.exactCardOn), findsOneWidget);

    await tester.tap(find.byKey(const Key('battery_open_settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('battery_open_app_info')));
    await tester.pumpAndSettle();
    expect(launcher.calls, <String>['battery', 'appDetails']);

    expect(find.text(AppTexts.batteryXiaomiTitle), findsNothing);
    await tester.tap(find.byKey(const Key('battery_brand_tips_toggle')));
    await tester.pumpAndSettle();
    expect(find.text(AppTexts.batteryXiaomiTitle), findsOneWidget);
    expect(find.text(AppTexts.batteryOppoTitle), findsOneWidget);
  });

  testWidgets('pengaturan gagal dibuka: petunjuk manual', (tester) async {
    _tall(tester);
    await tester.pumpWidget(
      _app(
        permissions: FakeReminderPermissions(),
        launcher: FakeSettingsLauncher(
          batteryOpens: false,
          appDetailsOpens: false,
        ),
        prefs: FakeSetupPreferences(),
        firstRun: true,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('battery_open_settings')));
    await tester.pumpAndSettle();
    expect(find.text(AppTexts.settingsOpenFailed), findsOneWidget);
  });

  testWidgets('Nanti saja menandai selesai dan menuju Beranda', (tester) async {
    _tall(tester);
    final FakeSetupPreferences prefs = FakeSetupPreferences();
    await tester.pumpWidget(
      _app(
        permissions: FakeReminderPermissions(),
        launcher: FakeSettingsLauncher(),
        prefs: prefs,
        firstRun: true,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('setup_later')));
    await tester.pumpAndSettle();

    expect(prefs.setupDone, isTrue);
    expect(find.text('beranda'), findsOneWidget);
  });

  testWidgets('dibuka lagi dari menu: tanpa tombol Mulai, ada Selesai', (
    tester,
  ) async {
    _tall(tester);
    final FakeSetupPreferences prefs = FakeSetupPreferences(setupDone: true);
    await tester.pumpWidget(
      _app(
        permissions: FakeReminderPermissions(notifications: true),
        launcher: FakeSettingsLauncher(),
        prefs: prefs,
        firstRun: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('setup_start')), findsNothing);
    expect(find.byKey(const Key('setup_finish')), findsOneWidget);
    expect(find.text(AppTexts.notifCardOn), findsOneWidget);
  });
}
