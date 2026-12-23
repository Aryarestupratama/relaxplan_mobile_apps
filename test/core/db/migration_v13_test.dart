import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/sync_state_store.dart';

void main() {
  test('migrasi 12 ke 13 menambah tabel acara dan membuang kursor', () async {
    final AppDatabase db = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) {
          rawDb.execute(
            'CREATE TABLE sync_state (key TEXT NOT NULL, value TEXT NOT NULL, '
            'PRIMARY KEY (key))',
          );
          rawDb.execute(
            'INSERT INTO sync_state VALUES '
            "('${SyncStateStore.cursorKey}', 'kursor-lama')",
          );
          rawDb.execute('CREATE TABLE tasks (id TEXT NOT NULL PRIMARY KEY)');
          rawDb.execute('PRAGMA user_version = 12');
        },
      ),
    );
    addTearDown(db.close);

    expect(await db.select(db.eventReminders).get(), isEmpty);
    expect(await db.select(db.syncStateEntries).get(), isEmpty);
  });
}
