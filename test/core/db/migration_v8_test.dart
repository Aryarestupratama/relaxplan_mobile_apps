import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/sync_state_store.dart';

import 'legacy_settings_table.dart';
import 'legacy_tasks_table.dart';

/// Skema versi 7 untuk tabel catatan (RULE-P037).
const String _notesV7 =
    'CREATE TABLE notes ('
    'id TEXT NOT NULL, task_id TEXT NULL, category_id TEXT NULL, '
    'note_date TEXT NOT NULL, topic TEXT NOT NULL, body TEXT NULL, '
    'understanding INTEGER NULL, '
    'is_pinned INTEGER NOT NULL DEFAULT 0 CHECK (is_pinned IN (0, 1)), '
    'created_at TEXT NOT NULL, updated_at TEXT NOT NULL, '
    'is_deleted INTEGER NOT NULL DEFAULT 0 CHECK (is_deleted IN (0, 1)), '
    'PRIMARY KEY (id))';

void main() {
  test('migrasi 7 ke 8 menambah lampiran dan tautan tanpa membuang data', () async {
    final AppDatabase db = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) {
          rawDb.execute(settingsTableV11);
          rawDb.execute(tasksTableV10);
          rawDb.execute(_notesV7);
          rawDb.execute(
            'INSERT INTO notes (id, note_date, topic, created_at, updated_at) '
            "VALUES ('n1', '2026-12-10', 'Catatan lama', "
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
          rawDb.execute('PRAGMA user_version = 7');
        },
      ),
    );
    addTearDown(db.close);

    final Note old = await db.select(db.notes).getSingle();
    expect(old.topic, 'Catatan lama');
    // Tabel baru ada dan kosong.
    expect(await db.select(db.attachments).get(), isEmpty);
    expect(await db.select(db.attachmentLinks).get(), isEmpty);
    // Kursor dibuang agar pull berikutnya membawa entitas baru.
    expect(await db.select(db.syncStateEntries).get(), isEmpty);
  });
}
