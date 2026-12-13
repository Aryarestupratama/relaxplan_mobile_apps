import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/notifications/reminder_channel.dart';
import 'package:relaxplan/core/notifications/reminder_inbox.dart';
import 'package:relaxplan/features/inbox/data/inbox_item.dart';
import 'package:relaxplan/features/inbox/data/inbox_repository.dart';

InboxEntryDraft _draft(
  String key,
  DateTime fireAt, {
  String title = 'Laporan',
  ReminderChannel channel = ReminderChannel.deadline,
  String payload = 'task:a',
}) {
  return InboxEntryDraft(
    reminderKey: key,
    fireAt: fireAt,
    channel: channel,
    title: title,
    body: 'Tenggat hari ini.',
    payload: payload,
  );
}

void main() {
  late AppDatabase db;
  late InboxRepository repo;
  final DateTime now = DateTime(2026, 12, 13, 12);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = InboxRepository(db);
  });
  tearDown(() => db.close());

  Future<List<InboxNotificationRow>> rows() =>
      db.select(db.inboxNotifications).get();

  test('record menulis baris dengan ID kunci dan waktu tembak', () async {
    await repo.record(<InboxEntryDraft>[
      _draft('task:a:offset:60', DateTime(2026, 12, 13, 9)),
    ], now: now);
    final InboxNotificationRow row = (await rows()).single;
    expect(row.id, 'task:a:offset:60@2026-12-13T09:00:00');
    expect(row.reminderKey, 'task:a:offset:60');
    expect(row.kind, 'deadline');
    expect(row.payload, 'task:a');
    expect(row.firedAt, '2026-12-13T09:00:00');
    expect(row.isRead, isFalse);
    expect(row.snoozedUntil, isNull);
  });

  test('record ulang memperbarui isi tanpa mengubah status baca', () async {
    final DateTime at = DateTime(2026, 12, 13, 9);
    await repo.record(<InboxEntryDraft>[_draft('k', at)], now: now);
    await repo.markRead('k@2026-12-13T09:00:00');
    await repo.record(<InboxEntryDraft>[
      _draft('k', at, title: 'Judul baru'),
    ], now: now);
    final InboxNotificationRow row = (await rows()).single;
    expect(row.title, 'Judul baru');
    expect(row.isRead, isTrue);
  });

  test('jadwal bergeser: baris lama yang belum berbunyi diganti', () async {
    await repo.record(<InboxEntryDraft>[
      _draft('k', DateTime(2026, 12, 14, 9)),
    ], now: now);
    await repo.record(<InboxEntryDraft>[
      _draft('k', DateTime(2026, 12, 15, 9)),
    ], now: now);
    expect((await rows()).map((r) => r.firedAt), <String>[
      '2026-12-15T09:00:00',
    ]);
  });

  test(
    'jadwal bergeser: baris yang sudah berbunyi tetap sebagai riwayat',
    () async {
      await repo.record(<InboxEntryDraft>[
        _draft('k', DateTime(2026, 12, 13, 9)),
      ], now: DateTime(2026, 12, 13, 8));
      await repo.record(<InboxEntryDraft>[
        _draft('k', DateTime(2026, 12, 15, 9)),
      ], now: now);
      expect(await rows(), hasLength(2));
    },
  );

  test('discardPending hanya membuang yang belum berbunyi', () async {
    await repo.record(<InboxEntryDraft>[
      _draft('k', DateTime(2026, 12, 13, 9)),
      _draft('k2', DateTime(2026, 12, 14, 9)),
      _draft('lain', DateTime(2026, 12, 14, 10)),
    ], now: DateTime(2026, 12, 13, 8));
    await repo.discardPending(<String>['k', 'k2'], now: now);
    expect((await rows()).map((r) => r.reminderKey).toSet(), <String>{
      'k',
      'lain',
    });
  });

  test('purge membuang riwayat lebih dari 30 hari', () async {
    await repo.record(<InboxEntryDraft>[
      _draft('lama', DateTime(2026, 11, 10, 9)),
      _draft('batas', DateTime(2026, 11, 14, 9)),
    ], now: DateTime(2026, 11, 1));
    await repo.purge(now: now);
    expect((await rows()).map((r) => r.reminderKey), <String>['batas']);
  });

  test('purge menyisakan yang masih ditunda ke masa depan', () async {
    await repo.record(<InboxEntryDraft>[
      _draft('lama', DateTime(2026, 11, 10, 9)),
    ], now: DateTime(2026, 11, 1));
    await repo.setSnooze('lama@2026-11-10T09:00:00', DateTime(2026, 12, 14, 9));
    await repo.purge(now: now);
    expect(await rows(), hasLength(1));
  });

  test('setSnooze, pendingSnoozes, dan clearSnoozes', () async {
    const String id = 'k@2026-12-13T09:00:00';
    await repo.record(<InboxEntryDraft>[
      _draft('k', DateTime(2026, 12, 13, 9)),
    ], now: DateTime(2026, 12, 13, 8));
    await repo.markRead(id);
    await repo.setSnooze(id, DateTime(2026, 12, 13, 13));

    InboxNotificationRow row = (await rows()).single;
    expect(row.snoozedUntil, '2026-12-13T13:00:00');
    expect(row.isRead, isFalse);

    final List<PendingSnooze> pending = await repo.pendingSnoozes(now: now);
    expect(pending.single.id, id);
    expect(pending.single.until, DateTime(2026, 12, 13, 13));
    expect(pending.single.channel, ReminderChannel.deadline);
    expect(pending.single.payload, 'task:a');
    expect(await repo.pendingSnoozes(now: DateTime(2026, 12, 13, 13)), isEmpty);

    await repo.clearSnoozes(<String>[id]);
    row = (await rows()).single;
    expect(row.snoozedUntil, isNull);
    expect(await repo.pendingSnoozes(now: now), isEmpty);
  });

  test('markAllRead hanya yang sudah waktunya', () async {
    await repo.record(<InboxEntryDraft>[
      _draft('a', DateTime(2026, 12, 13, 9)),
      _draft('b', DateTime(2026, 12, 13, 15)),
    ], now: DateTime(2026, 12, 13, 8));
    await repo.markAllRead(now: now);
    final Map<String, bool> read = <String, bool>{
      for (final InboxNotificationRow r in await rows())
        r.reminderKey: r.isRead,
    };
    expect(read, <String, bool>{'a': true, 'b': false});
  });

  test('delete lalu restore mengembalikan baris apa adanya', () async {
    await repo.record(<InboxEntryDraft>[
      _draft('k', DateTime(2026, 12, 13, 9)),
    ], now: DateTime(2026, 12, 13, 8));
    await repo.setSnooze('k@2026-12-13T09:00:00', DateTime(2026, 12, 13, 13));
    final InboxItem item = (await repo.watchAll().first).single;

    await repo.delete(item.id);
    expect(await rows(), isEmpty);

    await repo.restore(item);
    final InboxNotificationRow row = (await rows()).single;
    expect(row.id, item.id);
    expect(row.title, 'Laporan');
    expect(row.snoozedUntil, '2026-12-13T13:00:00');
    expect(row.isRead, isFalse);
  });

  test('watchAll memetakan baris ke InboxItem', () async {
    await repo.record(<InboxEntryDraft>[
      _draft('k', DateTime(2026, 12, 13, 9)),
    ], now: DateTime(2026, 12, 13, 8));
    final InboxItem item = (await repo.watchAll().first).single;
    expect(item.firedAt, DateTime(2026, 12, 13, 9));
    expect(item.taskId, 'a');
    expect(item.isRead, isFalse);
    expect(item.snoozedUntil, isNull);
  });

  test('clearAllData ikut mengosongkan Kotak Notifikasi', () async {
    await repo.record(<InboxEntryDraft>[
      _draft('k', DateTime(2026, 12, 13, 9)),
    ], now: DateTime(2026, 12, 13, 8));
    await db.clearAllData();
    expect(await rows(), isEmpty);
  });
}
