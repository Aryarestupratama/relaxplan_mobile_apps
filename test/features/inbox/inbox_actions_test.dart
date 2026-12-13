import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/notifications/reminder_channel.dart';
import 'package:relaxplan/core/notifications/reminder_inbox.dart';
import 'package:relaxplan/core/notifications/reminder_platform.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/features/inbox/data/inbox_item.dart';
import 'package:relaxplan/features/inbox/data/inbox_repository.dart';
import 'package:relaxplan/features/inbox/data/snooze_option.dart';
import 'package:relaxplan/features/inbox/state/inbox_actions.dart';

class _Platform implements ReminderPlatform {
  bool scheduleResult = true;
  bool throwOnSchedule = false;
  final List<ReminderRequest> scheduled = <ReminderRequest>[];
  final List<int> cancelled = <int>[];

  @override
  Future<void> initialize() async {}
  @override
  Future<ReminderCapabilities> capabilities() async =>
      const ReminderCapabilities(
        exactAlarmsAllowed: true,
        timezoneId: 'Asia/Jakarta',
      );
  @override
  Future<bool> schedule(ReminderRequest request) async {
    if (throwOnSchedule) {
      throw Exception('boom');
    }
    scheduled.add(request);
    return scheduleResult;
  }

  @override
  Future<void> cancel(int notifId) async => cancelled.add(notifId);
  @override
  Future<void> cancelAll() async {}
  @override
  Stream<String> get taps => const Stream<String>.empty();
  @override
  Future<String?> takeLaunchPayload() async => null;
}

void main() {
  late AppDatabase db;
  late InboxRepository repo;
  late _Platform platform;
  late InboxActions actions;
  bool hide = false;
  final DateTime now = DateTime(2026, 12, 13, 12, 3, 30);

  setUp(() async {
    hide = false;
    db = AppDatabase(NativeDatabase.memory());
    repo = InboxRepository(db);
    platform = _Platform();
    actions = InboxActions(
      repository: repo,
      platform: platform,
      hideTitle: () async => hide,
      clock: () => now,
    );
    await repo.record(<InboxEntryDraft>[
      InboxEntryDraft(
        reminderKey: 'task:a:offset:60',
        fireAt: DateTime(2026, 12, 13, 9),
        channel: ReminderChannel.deadline,
        title: 'Laporan',
        body: 'Tenggat hari ini pukul 10.00.',
        payload: 'task:a',
      ),
    ], now: DateTime(2026, 12, 13, 8));
  });
  tearDown(() => db.close());

  Future<InboxItem> item() async => (await repo.watchAll().first).single;

  test('snooze menjadwalkan alarm lalu mencatat waktunya', () async {
    final DateTime? until = await actions.snooze(
      await item(),
      SnoozeOption.shortWhile,
    );
    expect(until, DateTime(2026, 12, 13, 12, 13));
    final ReminderRequest request = platform.scheduled.single;
    expect(request.fireAt, until);
    expect(request.title, 'Laporan');
    expect(request.payload, 'task:a');
    expect(request.exact, isTrue);
    final InboxItem after = await item();
    expect(after.snoozedUntil, until);
    expect(after.isRead, isFalse);
  });

  test('snooze dengan sembunyikan judul memakai teks netral', () async {
    hide = true;
    await actions.snooze(await item(), SnoozeOption.longWhile);
    expect(platform.scheduled.single.title, AppTexts.reminderTitleHidden);
    expect(platform.scheduled.single.hideOnLockscreen, isTrue);
  });

  test('snooze gagal: baris tidak berubah', () async {
    platform.scheduleResult = false;
    expect(await actions.snooze(await item(), SnoozeOption.shortWhile), isNull);
    expect((await item()).snoozedUntil, isNull);

    platform.throwOnSchedule = true;
    expect(await actions.snooze(await item(), SnoozeOption.shortWhile), isNull);
    expect((await item()).snoozedUntil, isNull);
  });

  test('delete membatalkan alarm penundaan dan menghapus baris', () async {
    await actions.snooze(await item(), SnoozeOption.longWhile);
    final InboxItem snoozed = await item();
    expect(await actions.delete(snoozed), isTrue);
    expect(platform.cancelled, <int>[platform.scheduled.single.notifId]);
    expect(await repo.watchAll().first, isEmpty);
  });

  test('delete tanpa penundaan tidak membatalkan alarm', () async {
    expect(await actions.delete(await item()), isTrue);
    expect(platform.cancelled, isEmpty);
  });

  test(
    'restore mengembalikan baris dan menjadwalkan ulang penundaan',
    () async {
      await actions.snooze(await item(), SnoozeOption.longWhile);
      final InboxItem snoozed = await item();
      await actions.delete(snoozed);
      platform.scheduled.clear();

      expect(await actions.restore(snoozed), isTrue);
      expect((await item()).snoozedUntil, snoozed.snoozedUntil);
      expect(platform.scheduled, hasLength(1));
    },
  );

  test('markRead dan markAllRead', () async {
    expect(await actions.markRead(await item()), isTrue);
    expect((await item()).isRead, isTrue);
    expect(await actions.markAllRead(), isTrue);
  });

  test('purge berjalan tanpa galat', () async {
    expect(await actions.purge(), isTrue);
    expect(await repo.watchAll().first, hasLength(1));
  });
}
