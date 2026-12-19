import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';

import 'legacy_settings_table.dart';

void main() {
  test('migrasi 4 ke 5 menambah tabel Kotak Notifikasi tanpa menyentuh data', () async {
    // Meniru perangkat dengan skema versi 4: hanya satu tabel lama yang
    // diperiksa; migrasi 4 ke 5 hanya boleh membuat tabel baru.
    final AppDatabase db = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) {
          rawDb.execute(settingsTableV11);
          rawDb.execute(
            'CREATE TABLE scheduled_reminders ('
            'reminder_key TEXT NOT NULL, notif_id INTEGER NOT NULL UNIQUE, '
            'fire_at TEXT NOT NULL, channel TEXT NOT NULL, '
            'task_id TEXT NULL, signature TEXT NOT NULL, '
            'PRIMARY KEY (reminder_key))',
          );
          rawDb.execute(
            'INSERT INTO scheduled_reminders VALUES '
            "('task:a:offset:60', 11, '2026-12-09T15:00:00', 'deadline', "
            "'a', 'sig')",
          );
          rawDb.execute(
            'CREATE TABLE sync_state (key TEXT NOT NULL, value TEXT NOT NULL, '
            'PRIMARY KEY (key))',
          );
          // Migrasi 6 ke 7 menambah kolom pada tabel ini; sebelumnya sudah ada
          // di perangkat nyata.
          rawDb.execute(
            'CREATE TABLE tasks (id TEXT NOT NULL, PRIMARY KEY (id))',
          );
          rawDb.execute('PRAGMA user_version = 4');
        },
      ),
    );
    addTearDown(db.close);

    final ScheduledReminderRow old = await db
        .select(db.scheduledReminders)
        .getSingle();
    expect(old.reminderKey, 'task:a:offset:60');
    expect(old.signature, 'sig');

    expect(await db.select(db.inboxNotifications).get(), isEmpty);
    await db
        .into(db.inboxNotifications)
        .insert(
          InboxNotificationsCompanion.insert(
            id: 'k@2026-12-13T09:00:00',
            reminderKey: 'k',
            kind: 'deadline',
            title: 'Judul',
            body: 'Isi',
            payload: 'task:a',
            firedAt: '2026-12-13T09:00:00',
          ),
        );
    final InboxNotificationRow row = await db
        .select(db.inboxNotifications)
        .getSingle();
    expect(row.isRead, isFalse);
    expect(row.snoozedUntil, isNull);
  });
}
