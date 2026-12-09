import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/features/reminders/state/reminder_setup_controller.dart';
import 'package:relaxplan/features/reminders/state/reminder_setup_state.dart';
import 'package:relaxplan/features/reminders/state/setup_providers.dart';

import 'reminder_test_fakes.dart';

class _Harness {
  _Harness({
    FakeReminderPermissions? permissions,
    FakeSettingsLauncher? launcher,
    FakeSetupPreferences? prefs,
  }) : permissions = permissions ?? FakeReminderPermissions(),
       launcher = launcher ?? FakeSettingsLauncher(),
       prefs = prefs ?? FakeSetupPreferences() {
    container = ProviderContainer(
      overrides: [
        reminderPermissionsProvider.overrideWithValue(this.permissions),
        systemSettingsLauncherProvider.overrideWithValue(this.launcher),
        setupPreferencesProvider.overrideWithValue(this.prefs),
        reminderReplanRequestProvider.overrideWithValue(() => replans++),
      ],
    );
  }

  final FakeReminderPermissions permissions;
  final FakeSettingsLauncher launcher;
  final FakeSetupPreferences prefs;
  late final ProviderContainer container;
  int replans = 0;

  ReminderSetupController get controller =>
      container.read(reminderSetupControllerProvider.notifier);
  ReminderSetupState get state =>
      container.read(reminderSetupControllerProvider);
}

void main() {
  test('membaca izin saat dibuat dan tidak meminta apa pun', () async {
    final _Harness h = _Harness();
    addTearDown(h.container.dispose);
    expect(h.state.status, isNull);
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(h.state.status?.notificationsEnabled, isFalse);
    expect(h.state.notificationsOff, isTrue);
    expect(h.permissions.calls, <String>['read']);
  });

  test(
    'minta notifikasi: dicatat pernah diminta, dibaca ulang, replan',
    () async {
      final _Harness h = _Harness();
      addTearDown(h.container.dispose);
      await h.controller.requestNotifications();

      expect(h.permissions.calls, contains('requestNotifications'));
      expect(h.state.status?.notificationsEnabled, isTrue);
      expect(h.state.notificationAsked, isTrue);
      expect(h.prefs.notificationAsked, isTrue);
      expect(h.state.busy, isFalse);
      expect(h.replans, 1);
    },
  );

  test('ditolak: tetap mati, pernah diminta, bukan galat', () async {
    final _Harness h = _Harness(
      permissions: FakeReminderPermissions(grantOnRequest: false),
    );
    addTearDown(h.container.dispose);
    await h.controller.requestNotifications();

    expect(h.state.notificationsOff, isTrue);
    expect(h.state.notificationAsked, isTrue);
    expect(h.state.openFailed, isFalse);
  });

  test('penanda pernah diminta dibaca dari penyimpanan', () {
    final _Harness h = _Harness(
      prefs: FakeSetupPreferences(notificationAsked: true),
    );
    addTearDown(h.container.dispose);
    expect(h.state.notificationAsked, isTrue);
  });

  test('buka pengaturan notifikasi gagal menandai openFailed', () async {
    final _Harness h = _Harness(
      permissions: FakeReminderPermissions(settingsOpens: false),
    );
    addTearDown(h.container.dispose);
    await h.controller.openNotificationSettings();
    expect(h.state.openFailed, isTrue);
  });

  test('alarm tepat: dibaca ulang dan replan', () async {
    final _Harness h = _Harness();
    addTearDown(h.container.dispose);
    await h.controller.requestExactAlarms();

    expect(h.permissions.calls, contains('requestExactAlarms'));
    expect(h.state.status?.exactAlarmsAllowed, isTrue);
    expect(h.replans, 1);
  });

  test('baterai: jatuh ke info aplikasi bila layar baterai tak ada', () async {
    final _Harness h = _Harness(
      launcher: FakeSettingsLauncher(batteryOpens: false),
    );
    addTearDown(h.container.dispose);
    await h.controller.openBatterySettings();

    expect(h.launcher.calls, <String>['battery', 'appDetails']);
    expect(h.state.openFailed, isFalse);
  });

  test('baterai: keduanya gagal menandai openFailed', () async {
    final _Harness h = _Harness(
      launcher: FakeSettingsLauncher(
        batteryOpens: false,
        appDetailsOpens: false,
      ),
    );
    addTearDown(h.container.dispose);
    await h.controller.openBatterySettings();
    expect(h.state.openFailed, isTrue);
  });

  test(
    'kartu Beranda: tampil hanya bila mati, Penyiapan selesai, belum ditutup',
    () async {
      final _Harness h = _Harness(prefs: FakeSetupPreferences(setupDone: true));
      addTearDown(h.container.dispose);
      expect(h.container.read(reminderHintVisibleProvider), isFalse);
      await h.controller.refresh();
      expect(h.container.read(reminderHintVisibleProvider), isTrue);

      h.container.read(reminderHintDismissedProvider.notifier).dismiss();
      expect(h.container.read(reminderHintVisibleProvider), isFalse);
    },
  );

  test('kartu Beranda: tidak tampil selama Penyiapan belum selesai', () async {
    final _Harness h = _Harness();
    addTearDown(h.container.dispose);
    await h.controller.refresh();
    expect(h.container.read(reminderHintVisibleProvider), isFalse);

    await h.container.read(setupPendingProvider.notifier).complete();
    expect(h.prefs.setupDone, isTrue);
    expect(h.container.read(reminderHintVisibleProvider), isTrue);
  });
}
