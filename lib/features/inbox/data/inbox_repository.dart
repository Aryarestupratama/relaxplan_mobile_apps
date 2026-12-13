import 'package:drift/drift.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/notifications/reminder_channel.dart';
import 'package:relaxplan/core/notifications/reminder_inbox.dart';
import 'package:relaxplan/features/inbox/data/inbox_item.dart';

/// Akses tabel `inbox_notifications` (Schema ENT-L04; RULE-P022). Tidak
/// disinkron dan tidak memakai antrean (data lokal saja, tanpa server).
///
/// Sebagai [ReminderInbox] ia dipakai `ReminderScheduler` untuk mencatat
/// pengingat; sisanya dipakai layar Notifikasi lewat `InboxActions`.
class InboxRepository implements ReminderInbox {
  InboxRepository(this._db);

  final AppDatabase _db;

  /// Semua baris sebagai aliran, termasuk yang belum waktunya; penyaringan
  /// menurut jam dilakukan [InboxItem.visible] agar tidak bergantung pada
  /// perubahan data.
  Stream<List<InboxItem>> watchAll() {
    return _db
        .select(_db.inboxNotifications)
        .watch()
        .map(
          (List<InboxNotificationRow> rows) => <InboxItem>[
            for (final InboxNotificationRow row in rows)
              if (_toItem(row) case final InboxItem item) item,
          ],
        );
  }

  @override
  Future<void> record(List<InboxEntryDraft> entries, {required DateTime now}) {
    if (entries.isEmpty) {
      return Future<void>.value();
    }
    return _db.transaction(() async {
      final String nowStamp = InboxStamp.format(now);
      for (final InboxEntryDraft entry in entries) {
        // Jadwal bergeser: baris lama yang belum berbunyi diganti.
        await (_db.delete(_db.inboxNotifications)..where(
              (t) =>
                  t.reminderKey.equals(entry.reminderKey) &
                  t.id.equals(entry.id).not() &
                  t.firedAt.isBiggerThanValue(nowStamp),
            ))
            .go();
        await _db
            .into(_db.inboxNotifications)
            .insertOnConflictUpdate(
              InboxNotificationsCompanion.insert(
                id: entry.id,
                reminderKey: entry.reminderKey,
                kind: entry.channel.id,
                title: entry.title,
                body: entry.body,
                payload: entry.payload,
                firedAt: InboxStamp.format(entry.fireAt),
              ),
            );
      }
    });
  }

  @override
  Future<void> discardPending(
    Iterable<String> reminderKeys, {
    required DateTime now,
  }) async {
    final List<String> keys = reminderKeys.toList();
    if (keys.isEmpty) {
      return;
    }
    final String nowStamp = InboxStamp.format(now);
    await (_db.delete(_db.inboxNotifications)..where(
          (t) =>
              t.reminderKey.isIn(keys) & t.firedAt.isBiggerThanValue(nowStamp),
        ))
        .go();
  }

  @override
  Future<void> purge({required DateTime now}) async {
    final String cutoff = InboxStamp.format(
      now.subtract(const Duration(days: AppConstants.inboxRetentionDays)),
    );
    await (_db.delete(_db.inboxNotifications)..where(
          (t) =>
              t.firedAt.isSmallerThanValue(cutoff) &
              (t.snoozedUntil.isNull() |
                  t.snoozedUntil.isSmallerThanValue(cutoff)),
        ))
        .go();
  }

  @override
  Future<List<PendingSnooze>> pendingSnoozes({required DateTime now}) async {
    final List<InboxNotificationRow> rows =
        await (_db.select(_db.inboxNotifications)..where(
              (t) =>
                  t.snoozedUntil.isNotNull() &
                  t.snoozedUntil.isBiggerThanValue(InboxStamp.format(now)),
            ))
            .get();
    final List<PendingSnooze> result = <PendingSnooze>[];
    for (final InboxNotificationRow row in rows) {
      final DateTime? until = InboxStamp.parse(row.snoozedUntil);
      final ReminderChannel? channel = ReminderChannel.fromId(row.kind);
      if (until == null || channel == null) {
        continue;
      }
      result.add(
        PendingSnooze(
          id: row.id,
          until: until,
          channel: channel,
          title: row.title,
          body: row.body,
          payload: row.payload,
        ),
      );
    }
    return result;
  }

  @override
  Future<void> clearSnoozes(Iterable<String> ids) async {
    final List<String> list = ids.toList();
    if (list.isEmpty) {
      return;
    }
    await (_db.update(_db.inboxNotifications)..where((t) => t.id.isIn(list)))
        .write(const InboxNotificationsCompanion(snoozedUntil: Value(null)));
  }

  /// Menandai satu notifikasi sudah dibaca.
  Future<void> markRead(String id) async {
    await (_db.update(_db.inboxNotifications)..where((t) => t.id.equals(id)))
        .write(const InboxNotificationsCompanion(isRead: Value(true)));
  }

  /// Menandai semua yang sudah waktunya sebagai dibaca.
  Future<void> markAllRead({required DateTime now}) async {
    await (_db.update(_db.inboxNotifications)..where(
          (t) => t.firedAt.isSmallerOrEqualValue(InboxStamp.format(now)),
        ))
        .write(const InboxNotificationsCompanion(isRead: Value(true)));
  }

  /// Menunda [id] sampai [until]; penundaan membuatnya tampil belum dibaca
  /// lagi saat berbunyi.
  Future<void> setSnooze(String id, DateTime until) async {
    await (_db.update(
      _db.inboxNotifications,
    )..where((t) => t.id.equals(id))).write(
      InboxNotificationsCompanion(
        snoozedUntil: Value(InboxStamp.format(until)),
        isRead: const Value(false),
      ),
    );
  }

  Future<void> delete(String id) async {
    await (_db.delete(
      _db.inboxNotifications,
    )..where((t) => t.id.equals(id))).go();
  }

  /// Mengembalikan [item] yang baru dihapus apa adanya ("Batalkan").
  Future<void> restore(InboxItem item) async {
    final DateTime? until = item.snoozedUntil;
    await _db
        .into(_db.inboxNotifications)
        .insertOnConflictUpdate(
          InboxNotificationsCompanion.insert(
            id: item.id,
            reminderKey: item.reminderKey,
            kind: item.kind,
            title: item.title,
            body: item.body,
            payload: item.payload,
            firedAt: InboxStamp.format(item.firedAt),
            isRead: Value(item.isRead),
            snoozedUntil: Value(
              until == null ? null : InboxStamp.format(until),
            ),
          ),
        );
  }

  InboxItem? _toItem(InboxNotificationRow row) {
    final DateTime? firedAt = InboxStamp.parse(row.firedAt);
    if (firedAt == null) {
      return null;
    }
    return InboxItem(
      id: row.id,
      reminderKey: row.reminderKey,
      kind: row.kind,
      title: row.title,
      body: row.body,
      payload: row.payload,
      firedAt: firedAt,
      isRead: row.isRead,
      snoozedUntil: InboxStamp.parse(row.snoozedUntil),
    );
  }
}
