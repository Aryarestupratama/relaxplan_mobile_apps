import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/notifications/planned_reminder.dart';
import 'package:relaxplan/core/notifications/reminder_channel.dart';
import 'package:relaxplan/core/notifications/reminder_inbox.dart';
import 'package:relaxplan/core/notifications/reminder_plan_input.dart';
import 'package:relaxplan/core/notifications/reminder_planner.dart';
import 'package:relaxplan/core/notifications/reminder_platform.dart';
import 'package:relaxplan/core/notifications/reminder_scheduler.dart';
import 'package:relaxplan/core/notifications/reminder_store.dart';
import 'package:relaxplan/core/notifications/repeat_rule.dart';

/// Rabu, 23 Desember 2026, 08.00.
final DateTime _now = DateTime(2026, 12, 23, 8);

ReminderEvent _event(
  String? rule, {
  String startsOn = '2026-12-23',
  String? startsAt = '10:00',
  String offsets = '0',
}) => ReminderEvent(
  id: 'a',
  title: 'Kuliah',
  startsOn: startsOn,
  startsAt: startsAt,
  reminderOffsets: offsets,
  repeatRule: rule,
);

List<PlannedReminder> _plan(ReminderEvent event) => ReminderPlanner.build(
  tasks: const <ReminderTask>[],
  events: <ReminderEvent>[event],
  reminderOffsets: '',
  now: _now,
);

class _Platform implements ReminderPlatform {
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
    scheduled.add(request);
    return true;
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

class _Store implements ReminderStore {
  final Map<String, StoredReminder> rows = <String, StoredReminder>{};
  @override
  Future<Map<String, StoredReminder>> readAll() async => Map.of(rows);
  @override
  Future<void> apply({
    required List<StoredReminder> upserts,
    required List<String> deleteKeys,
  }) async {
    deleteKeys.forEach(rows.remove);
    for (final StoredReminder row in upserts) {
      rows[row.key] = row;
    }
  }

  @override
  Future<void> clear() async => rows.clear();
}

class _Inbox implements ReminderInbox {
  final List<InboxEntryDraft> recorded = <InboxEntryDraft>[];
  @override
  Future<void> record(
    List<InboxEntryDraft> entries, {
    required DateTime now,
  }) async => recorded.addAll(entries);
  @override
  Future<void> discardPending(
    Iterable<String> reminderKeys, {
    required DateTime now,
  }) async {}
  @override
  Future<void> purge({required DateTime now}) async {}
  @override
  Future<List<PendingSnooze>> pendingSnoozes({required DateTime now}) async =>
      const <PendingSnooze>[];
  @override
  Future<void> clearSnoozes(Iterable<String> ids) async {}
}

void main() {
  test('harian mulai hari ini: satu alarm berulang per selisih', () {
    final List<PlannedReminder> list = _plan(
      _event('{"freq":"daily"}', offsets: '30,0'),
    );
    expect(list.map((r) => r.key), <String>[
      'event:a:rep:0:offset:30',
      'event:a:rep:0:offset:0',
    ]);
    expect(list.every((r) => r.repeat == RepeatFreq.daily), isTrue);
    expect(list.first.fireAt, DateTime(2026, 12, 23, 9, 30));
  });

  test('mingguan dua hari: satu alarm per hari', () {
    final List<PlannedReminder> list = _plan(
      _event('{"freq":"weekly","weekdays":[1,3]}'),
    );
    expect(list.map((r) => r.fireAt), <DateTime>[
      DateTime(2026, 12, 23, 10),
      DateTime(2026, 12, 28, 10),
    ]);
    expect(list.every((r) => r.repeat == RepeatFreq.weekly), isTrue);
  });

  test('tidak memenuhi syarat: tetap diperluas', () {
    final List<ReminderEvent> events = <ReminderEvent>[
      // Ada waktu cocok sebelum tanggal mulai.
      _event('{"freq":"daily"}', startsOn: '2026-12-25'),
      // Berakhir.
      _event('{"freq":"daily","count":3}'),
      // Bulan pendek.
      _event('{"freq":"monthly"}', startsOn: '2026-12-31'),
      // H-1 dari tanggal 1 menyeberang bulan.
      _event(
        '{"freq":"monthly"}',
        startsOn: '2027-01-01',
        startsAt: null,
        offsets: '1440',
      ),
    ];
    for (final ReminderEvent event in events) {
      final List<PlannedReminder> list = _plan(event);
      expect(list, isNotEmpty);
      expect(list.every((r) => r.repeat == null), isTrue);
    }
  });

  test('bunyi terlewat masuk Kotak Notifikasi; hapus membatalkan', () async {
    DateTime now = _now;
    List<ReminderEvent> events = <ReminderEvent>[_event('{"freq":"daily"}')];
    final _Platform platform = _Platform();
    final _Inbox inbox = _Inbox();
    final _Store store = _Store();
    final ReminderScheduler scheduler = ReminderScheduler(
      platform: platform,
      store: store,
      inbox: inbox,
      clock: () => now,
      loadInput: () async => ReminderPlanInput(
        tasks: const <ReminderTask>[],
        reminderOffsets: '',
        hideTitleOnLockscreen: false,
        events: events,
      ),
    );
    await scheduler.replan();
    expect(platform.scheduled.single.repeat, RepeatFreq.daily);
    expect(platform.scheduled.single.channel, ReminderChannel.event);

    inbox.recorded.clear();
    now = DateTime(2026, 12, 26, 8);
    await scheduler.replan();
    expect(inbox.recorded.map((e) => e.fireAt), <DateTime>[
      DateTime(2026, 12, 24, 10),
      DateTime(2026, 12, 25, 10),
      DateTime(2026, 12, 26, 10),
    ]);

    // Waktu tercatat sudah lewat, alarm berulang tetap dibatalkan.
    now = DateTime(2026, 12, 27, 8);
    events = <ReminderEvent>[];
    await scheduler.replan();
    expect(platform.cancelled, <int>[platform.scheduled.first.notifId]);
    expect(store.rows, isEmpty);
  });
}
