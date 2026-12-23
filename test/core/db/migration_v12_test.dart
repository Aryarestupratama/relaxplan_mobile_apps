import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/sync_state_store.dart';

import 'legacy_settings_table.dart';

void main() {
  test('migrasi 11 ke 12 menambah tema lavender dan membuang kursor', () async {
    final AppDatabase db = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) {
          rawDb.execute(settingsTableV11);
          rawDb.execute(
            'INSERT INTO user_settings (id, bedtime, priority_method, '
            "updated_at) VALUES ('me', '22:15', 'matrix', "
            "'2026-12-18T09:00:00.000Z')",
          );
          rawDb.execute(
            'CREATE TABLE sync_state (key TEXT NOT NULL, value TEXT NOT NULL, '
            'PRIMARY KEY (key))',
          );
          rawDb.execute(
            'INSERT INTO sync_state VALUES '
            "('${SyncStateStore.cursorKey}', 'kursor-lama')",
          );
          rawDb.execute('CREATE TABLE tasks (id TEXT NOT NULL PRIMARY KEY)');
          rawDb.execute('PRAGMA user_version = 11');
        },
      ),
    );
    addTearDown(db.close);

    final SettingsRow row = await db.select(db.userSettings).getSingle();
    expect(row.theme, 'lavender');
    // Pengaturan lama utuh, termasuk cap waktu.
    expect(row.bedtime, '22:15');
    expect(row.priorityMethod, 'matrix');
    expect(row.updatedAt, '2026-12-18T09:00:00.000Z');
    // Kursor dibuang agar pull berikutnya membawa tema dari server.
    expect(await db.select(db.syncStateEntries).get(), isEmpty);
  });
}
