import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/sync_state_store.dart';

const String _sleepLogsV9 =
    'CREATE TABLE sleep_logs ('
    'id TEXT NOT NULL, sleep_date TEXT NOT NULL, bedtime TEXT NOT NULL, '
    'wake_time TEXT NOT NULL, created_at TEXT NOT NULL, '
    'updated_at TEXT NOT NULL, '
    'is_deleted INTEGER NOT NULL DEFAULT 0 CHECK (is_deleted IN (0, 1)), '
    'PRIMARY KEY (id))';

void main() {
  test('migrasi 9 ke 10 menambah riwayat bentrok tanpa membuang data', () async {
    final AppDatabase db = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) {
          rawDb.execute(_sleepLogsV9);
          rawDb.execute(
            'INSERT INTO sleep_logs (id, sleep_date, bedtime, wake_time, '
            'created_at, updated_at) VALUES '
            "('s1', '2026-12-10', '22:30', '06:00', "
            "'2026-12-10T00:00:00.000Z', '2026-12-10T00:00:00.000Z')",
          );
          rawDb.execute(
            'CREATE TABLE sync_state (key TEXT NOT NULL, value TEXT NOT NULL, '
            'PRIMARY KEY (key))',
          );
          rawDb.execute(
            'INSERT INTO sync_state VALUES '
            "('${SyncStateStore.cursorKey}', 'kursor-lama')",
          );
          rawDb.execute('PRAGMA user_version = 9');
        },
      ),
    );
    addTearDown(db.close);

    final SleepLog old = await db.select(db.sleepLogs).getSingle();
    expect(old.bedtime, '22:30');
    expect(await db.select(db.sleepConflicts).get(), isEmpty);
    // Tabel lokal saja: kursor sinkron tidak dibuang.
    expect(await db.select(db.syncStateEntries).get(), hasLength(1));
  });
}
