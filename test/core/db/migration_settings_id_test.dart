import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';

void main() {
  test(
    'migrasi 1 ke 2 mengganti ID pengaturan dan antrean menjadi me',
    () async {
      final AppDatabase db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      // Meniru keadaan skema versi 1.
      await db.customStatement("UPDATE user_settings SET id = 'settings'");
      await db.customStatement(
        'INSERT INTO outbox (mutation_id, seq, entity, op, entity_id, '
        "payload_json, created_at) VALUES ('m1', 1, 'settings', 'upsert', "
        "'settings', '{}', '2026-12-06T09:00:00.000Z')",
      );
      await db.customStatement(
        'INSERT INTO outbox (mutation_id, seq, entity, op, entity_id, '
        "payload_json, created_at) VALUES ('m2', 2, 'task', 'upsert', "
        "'settings', '{}', '2026-12-06T09:00:00.000Z')",
      );

      await db.renameSettingsIdToMe();

      final SettingsRow row = await db.select(db.userSettings).getSingle();
      expect(row.id, 'me');
      final List<OutboxEntry> entries = await db.select(db.outboxEntries).get();
      expect(entries.firstWhere((e) => e.mutationId == 'm1').entityId, 'me');
      // Entitas lain tidak disentuh walau ID-nya kebetulan sama.
      expect(
        entries.firstWhere((e) => e.mutationId == 'm2').entityId,
        'settings',
      );
    },
  );
}
