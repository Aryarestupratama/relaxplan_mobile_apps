import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/sync_state_store.dart';

import 'legacy_settings_table.dart';
import 'legacy_tasks_table.dart';

void main() {
  test('migrasi 10 ke 11 menambah penilaian kosong dan membuang kursor', () async {
    final AppDatabase db = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) {
          rawDb.execute(settingsTableV11);
          rawDb.execute(tasksTableV10);
          rawDb.execute(
            'INSERT INTO tasks (id, title, priority, created_at, updated_at) '
            "VALUES ('t1', 'Tugas lama', 1, "
            "'2026-12-10T09:00:00.000Z', '2026-12-10T09:00:00.000Z')",
          );
          rawDb.execute(
            'CREATE TABLE sync_state (key TEXT NOT NULL, value TEXT NOT NULL, '
            'PRIMARY KEY (key))',
          );
          rawDb.execute(
            'INSERT INTO sync_state VALUES '
            "('${SyncStateStore.cursorKey}', 'kursor-lama')",
          );
          rawDb.execute('PRAGMA user_version = 10');
        },
      ),
    );
    addTearDown(db.close);

    final Task old = await db.select(db.tasks).getSingle();
    expect(old.title, 'Tugas lama');
    expect(old.priority, 1);
    expect(old.isImportant, isNull);
    expect(old.isUrgent, isNull);
    // Kursor dibuang agar pull berikutnya membawa kolom baru.
    expect(await db.select(db.syncStateEntries).get(), isEmpty);
  });
}
