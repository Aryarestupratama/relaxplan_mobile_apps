import 'package:drift/drift.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/notifications/reminder_store.dart';

/// Akses tabel `scheduled_reminders` (RULE-P022).
class ScheduledReminderRepository implements ReminderStore {
  ScheduledReminderRepository(this._db);

  final AppDatabase _db;

  @override
  Future<Map<String, StoredReminder>> readAll() async {
    final List<ScheduledReminderRow> rows = await _db
        .select(_db.scheduledReminders)
        .get();
    return <String, StoredReminder>{
      for (final ScheduledReminderRow row in rows)
        row.reminderKey: StoredReminder(
          key: row.reminderKey,
          notifId: row.notifId,
          fireAt: row.fireAt,
          channel: row.channel,
          signature: row.signature,
          taskId: row.taskId,
        ),
    };
  }

  @override
  Future<void> apply({
    required List<StoredReminder> upserts,
    required List<String> deleteKeys,
  }) {
    return _db.transaction(() async {
      if (deleteKeys.isNotEmpty) {
        await (_db.delete(
          _db.scheduledReminders,
        )..where((t) => t.reminderKey.isIn(deleteKeys))).go();
      }
      for (final StoredReminder item in upserts) {
        await _db
            .into(_db.scheduledReminders)
            .insertOnConflictUpdate(
              ScheduledRemindersCompanion.insert(
                reminderKey: item.key,
                notifId: item.notifId,
                fireAt: item.fireAt,
                channel: item.channel,
                signature: item.signature,
                taskId: Value(item.taskId),
              ),
            );
      }
    });
  }

  @override
  Future<void> clear() => _db.delete(_db.scheduledReminders).go();
}
