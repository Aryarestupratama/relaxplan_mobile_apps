import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/notifications/reminder_platform.dart';
import 'package:relaxplan/features/auth/data/session_profile.dart';
import 'package:relaxplan/features/auth/state/session_controller.dart';
import 'package:relaxplan/features/auth/state/session_state.dart';
import 'package:relaxplan/features/reminders/state/reminder_navigation.dart';
import 'package:relaxplan/features/reminders/state/reminder_providers.dart';

const SessionProfile _verified = SessionProfile(
  name: 'Dewi',
  email: 'dewi@example.test',
  emailVerified: true,
);
const SessionProfile _unverified = SessionProfile(
  name: 'Dewi',
  email: 'dewi@example.test',
  emailVerified: false,
);

class _Session extends SessionController {
  _Session(this.initial);

  final SessionState initial;

  @override
  SessionState build() => initial;

  void set(SessionState next) => state = next;
}

class _Platform implements ReminderPlatform {
  final StreamController<String> controller = StreamController<String>();
  String? launchPayload;

  @override
  Stream<String> get taps => controller.stream;

  @override
  Future<String?> takeLaunchPayload() async => launchPayload;

  @override
  Future<void> initialize() async {}

  @override
  Future<ReminderCapabilities> capabilities() async =>
      const ReminderCapabilities(exactAlarmsAllowed: false, timezoneId: 'x');

  @override
  Future<bool> schedule(ReminderRequest request) async => true;

  @override
  Future<void> cancel(int notifId) async {}

  @override
  Future<void> cancelAll() async {}
}

class _Setup {
  _Setup(SessionState session, {String? launch}) {
    platform.launchPayload = launch;
    sessionNotifier = _Session(session);
    container = ProviderContainer(
      overrides: [
        reminderPlatformProvider.overrideWithValue(platform),
        sessionControllerProvider.overrideWith(() => sessionNotifier),
        reminderTaskOpenerProvider.overrideWithValue(opened.add),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await platform.controller.close();
    });
    container.read(reminderNavigationProvider);
  }

  final _Platform platform = _Platform();
  final List<String> opened = <String>[];
  late final _Session sessionNotifier;
  late final ProviderContainer container;

  Future<void> tap(String payload) async {
    platform.controller.add(payload);
    await pumpEventQueue();
  }
}

void main() {
  test('ketuk saat sudah masuk membuka detail tugas', () async {
    final _Setup s = _Setup(const SignedIn(_verified));
    await s.tap('task:abc');
    expect(s.opened, <String>['abc']);
    expect(s.container.read(pendingReminderTargetProvider), isNull);
  });

  test('payload bukan tugas diabaikan', () async {
    final _Setup s = _Setup(const SignedIn(_verified));
    await s.tap('lain:abc');
    await s.tap('task:');
    expect(s.opened, isEmpty);
  });

  test('sesi masih dibaca: menunggu lalu membuka setelah masuk', () async {
    final _Setup s = _Setup(const SessionLoading());
    await s.tap('task:abc');
    expect(s.opened, isEmpty);
    expect(s.container.read(pendingReminderTargetProvider), 'abc');

    s.sessionNotifier.set(const SignedIn(_verified));
    await pumpEventQueue();
    expect(s.opened, <String>['abc']);
  });

  test('belum terverifikasi: menunggu, tidak membuka', () async {
    final _Setup s = _Setup(const SignedIn(_unverified));
    await s.tap('task:abc');
    expect(s.opened, isEmpty);
    expect(s.container.read(pendingReminderTargetProvider), 'abc');
  });

  test('belum masuk: tujuan dibuang', () async {
    final _Setup s = _Setup(const SignedOut());
    await s.tap('task:abc');
    expect(s.opened, isEmpty);
    expect(s.container.read(pendingReminderTargetProvider), isNull);
  });

  test(
    'aplikasi dibuka dari notifikasi (proses mati): detail dibuka',
    () async {
      final _Setup s = _Setup(const SignedIn(_verified), launch: 'task:xyz');
      await pumpEventQueue();
      expect(s.opened, <String>['xyz']);
    },
  );
}
