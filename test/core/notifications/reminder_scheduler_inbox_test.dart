import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/notifications/planned_reminder.dart';
import 'package:relaxplan/core/notifications/reminder_channel.dart';
import 'package:relaxplan/core/notifications/reminder_inbox.dart';
import 'package:relaxplan/core/notifications/reminder_plan_input.dart';
import 'package:relaxplan/core/notifications/reminder_platform.dart';
import 'package:relaxplan/core/notifications/reminder_scheduler.dart';
import 'package:relaxplan/core/notifications/reminder_store.dart';
import 'package:relaxplan/core/texts/app_texts.dart';

class _Platform implements ReminderPlatform {
  bool returnFalse = false;
  final List<ReminderRequest> scheduled = <ReminderRequest>[];
  final List<int> cancelled = <int>[];

  @override
  Future<void> initialize() async {}
  @override
  Future<ReminderCapabilities> capabilities() async =>
      const ReminderCapabilities(
        exactAlarmsAllowed: false,
        timezoneId: 'Asia/Jakarta',
      );
  @override
  Future<bool> schedule(ReminderRequest request) async {
    if (returnFalse) {
      return false;
    }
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
  Future<Map<String, StoredReminder>> readAll() async =>
      Map<String, StoredReminder>.of(rows);
  @override
  Future<void> apply({
    required List<StoredReminder> upserts,
    required List<String> deleteKeys,
  }) async {
    deleteKeys.forEach(rows.remove);
    for (final StoredReminder u in upserts) {
      rows[u.key] = u;
    }
  }

  @override
  Future<void> clear() async => rows.clear();
}

class _Inbox implements ReminderInbox {
  bool fail = false;
  int recordCalls = 0;
  int purgeCalls = 0;
  final List<InboxEntryDraft> recorded = <InboxEntryDraft>[];
  final List<String> discarded = <String>[];
  final List<String> cleared = <String>[];
  List<PendingSnooze> snoozes = <PendingSnooze>[];

  void _maybeFail() {
    if (fail) {
      throw Exception('boom');
    }
  }

  @override
  Future<void> record(
    List<InboxEntryDraft> entries, {
    required DateTime now,
  }) async {
    _maybeFail();
    recordCalls++;
    recorded.addAll(entries);
  }

  @override
  Future<void> discardPending(
    Iterable<String> reminderKeys, {
    required DateTime now,
  }) async {
    _maybeFail();
    discarded.addAll(reminderKeys);
  }

  @override
  Future<void> purge({required DateTime now}) async {
    _maybeFail();
    purgeCalls++;
  }

  @override
  Future<List<PendingSnooze>> pendingSnoozes({required DateTime now}) async {
    _maybeFail();
    return snoozes;
  }

  @override
  Future<void> clearSnoozes(Iterable<String> ids) async {
    _maybeFail();
    cleared.addAll(ids);
  }
}

PendingSnooze _snooze(String taskPayload, {String id = 's1'}) {
  return PendingSnooze(
    id: id,
    until: DateTime(2026, 12, 9, 12),
    channel: ReminderChannel.deadline,
    title: 'Judul',
    body: 'Isi',
    payload: taskPayload,
  );
}

class _Env {
  _Env() {
    scheduler = ReminderScheduler(
      platform: platform,
      store: store,
      inbox: inbox,
      loadInput: () async => ReminderPlanInput(
        tasks: List<ReminderTask>.of(tasks),
        reminderOffsets: '60,0',
        hideTitleOnLockscreen: hide,
      ),
      clock: () => now,
    );
  }

  final DateTime now = DateTime(2026, 12, 9, 10);
  final _Platform platform = _Platform();
  final _Store store = _Store();
  final _Inbox inbox = _Inbox();
  bool hide = false;
  List<ReminderTask> tasks = <ReminderTask>[
    const ReminderTask(
      id: 'a',
      title: 'Laporan',
      dueDate: '2026-12-11',
      dueTime: '16:00',
    ),
  ];
  late final ReminderScheduler scheduler;
}

void main() {
  test('mencatat setiap pengingat yang berhasil dijadwalkan', () async {
    final _Env e = _Env();
    await e.scheduler.replan();
    expect(e.inbox.recorded, hasLength(2));
    final InboxEntryDraft first = e.inbox.recorded.first;
    expect(first.reminderKey, 'task:a:offset:60');
    expect(first.fireAt, DateTime(2026, 12, 11, 15));
    expect(first.channel, ReminderChannel.deadline);
    expect(first.title, 'Laporan');
    expect(first.payload, 'task:a');
    expect(e.inbox.purgeCalls, 1);
  });

  test('judul tersembunyi ikut tersalin ke Kotak Notifikasi', () async {
    final _Env e = _Env()..hide = true;
    await e.scheduler.replan();
    expect(
      e.inbox.recorded.every((d) => d.title == AppTexts.reminderTitleHidden),
      isTrue,
    );
    expect(e.inbox.recorded.any((d) => d.title.contains('Laporan')), isFalse);
  });

  test('pengingat yang gagal dijadwalkan tidak dicatat', () async {
    final _Env e = _Env();
    e.platform.returnFalse = true;
    await e.scheduler.replan();
    expect(e.inbox.recorded, isEmpty);
  });

  test('tanpa perubahan: tidak mencatat ulang', () async {
    final _Env e = _Env();
    await e.scheduler.replan();
    await e.scheduler.replan();
    expect(e.inbox.recordCalls, 1);
    expect(e.inbox.purgeCalls, 2);
  });

  test('pengingat yang tidak lagi diperlukan dibuang dari inbox', () async {
    final _Env e = _Env();
    await e.scheduler.replan();
    e.tasks = <ReminderTask>[];
    await e.scheduler.replan();
    expect(e.inbox.discarded.toSet(), <String>{
      'task:a:offset:60',
      'task:a:offset:0',
    });
  });

  test('galat inbox tidak menghentikan penjadwalan', () async {
    final _Env e = _Env();
    e.inbox.fail = true;
    await e.scheduler.replan();
    expect(e.platform.scheduled, hasLength(2));
    expect(e.store.rows, hasLength(2));
  });

  test('penundaan untuk tugas yang sudah tidak ada dibatalkan', () async {
    final _Env e = _Env();
    final PendingSnooze gone = _snooze('task:hilang');
    e.inbox.snoozes = <PendingSnooze>[gone];
    await e.scheduler.replan();
    expect(e.platform.cancelled, contains(gone.notifId));
    expect(e.inbox.cleared, <String>['s1']);
    expect(e.platform.scheduled.any((r) => r.notifId == gone.notifId), isFalse);
  });

  test(
    'putaran penuh menjadwalkan ulang penundaan; berikutnya tidak',
    () async {
      final _Env e = _Env();
      final PendingSnooze live = _snooze('task:a');
      e.inbox.snoozes = <PendingSnooze>[live];
      await e.scheduler.replan();
      expect(
        e.platform.scheduled.where((r) => r.notifId == live.notifId),
        hasLength(1),
      );
      expect(e.inbox.cleared, isEmpty);
      await e.scheduler.replan();
      expect(
        e.platform.scheduled.where((r) => r.notifId == live.notifId),
        hasLength(1),
      );
    },
  );

  test('penundaan pengingat tidur tidak dianggap usang', () async {
    final _Env e = _Env();
    final PendingSnooze sleep = _snooze('sleep', id: 's2');
    e.inbox.snoozes = <PendingSnooze>[sleep];
    await e.scheduler.replan();
    expect(e.inbox.cleared, isEmpty);
    expect(e.platform.cancelled, isNot(contains(sleep.notifId)));
    expect(e.platform.scheduled.any((r) => r.notifId == sleep.notifId), isTrue);
  });
}
