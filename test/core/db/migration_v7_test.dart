import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/sync_state_store.dart';

import 'legacy_settings_table.dart';

/// Skema versi 6 untuk tabel tugas (RULE-P037).
const String _tasksV6 =
    'CREATE TABLE tasks ('
    'id TEXT NOT NULL, category_id TEXT NULL, plan_id TEXT NULL, '
    'plan_part INTEGER NULL, portion_percent INTEGER NULL, '
    "source TEXT NOT NULL DEFAULT 'manual', title TEXT NOT NULL, "
    'description TEXT NULL, priority INTEGER NOT NULL DEFAULT 2, '
    'status INTEGER NOT NULL DEFAULT 0, due_date TEXT NULL, '
    'due_time TEXT NULL, start_time TEXT NULL, end_time TEXT NULL, '
    'estimate_minutes INTEGER NULL, completed_at TEXT NULL, '
    'created_at TEXT NOT NULL, updated_at TEXT NOT NULL, '
    'is_deleted INTEGER NOT NULL DEFAULT 0 CHECK (is_deleted IN (0, 1)), '
    'PRIMARY KEY (id))';

void main() {
  test('migrasi 6 ke 7 menambah pengingat per tugas tanpa membuang data', () async {
    final AppDatabase db = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) {
          rawDb.execute(settingsTableV11);
          rawDb.execute(_tasksV6);
          rawDb.execute(
            'INSERT INTO tasks (id, title, due_date, due_time, created_at, '
            "updated_at) VALUES ('t1', 'Tugas lama', '2026-12-09', '16:00', "
            "'2026-12-06T09:00:00.000Z', '2026-12-06T09:00:00.000Z')",
          );
          rawDb.execute(
            'CREATE TABLE sync_state (key TEXT NOT NULL, value TEXT NOT NULL, '
            'PRIMARY KEY (key))',
          );
          rawDb.execute(
            'INSERT INTO sync_state VALUES '
            "('${SyncStateStore.cursorKey}', 'kursor-lama')",
          );
          rawDb.execute('PRAGMA user_version = 6');
        },
      ),
    );
    addTearDown(db.close);

    final Task old = await db.select(db.tasks).getSingle();
    expect(old.title, 'Tugas lama');
    expect(old.dueTime, '16:00');
    // Kosong berarti mengikuti pengaturan global.
    expect(old.reminderOffsets, isNull);
    // Kursor dibuang agar pull berikutnya membawa kolom baru.
    expect(await db.select(db.syncStateEntries).get(), isEmpty);
  });
}
