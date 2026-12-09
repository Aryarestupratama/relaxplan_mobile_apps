import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/notifications/reminder_store.dart';
import 'package:relaxplan/core/notifications/scheduled_reminder_repository.dart';

StoredReminder _row(String key, int id, {String signature = 's'}) {
  return StoredReminder(
    key: key,
    notifId: id,
    fireAt: '2026-12-10T16:00:00.000',
    channel: 'deadline',
    signature: signature,
    taskId: 'a',
  );
}

void main() {
  late AppDatabase db;
  late ScheduledReminderRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = ScheduledReminderRepository(db);
  });
  tearDown(() => db.close());

  test('simpan, baca, perbarui kunci yang sama, dan hapus', () async {
    await repo.apply(
      upserts: <StoredReminder>[_row('k1', 1), _row('k2', 2)],
      deleteKeys: const <String>[],
    );
    expect((await repo.readAll()).keys, containsAll(<String>['k1', 'k2']));

    await repo.apply(
      upserts: <StoredReminder>[_row('k1', 1, signature: 'baru')],
      deleteKeys: <String>['k2'],
    );
    final Map<String, StoredReminder> all = await repo.readAll();
    expect(all.keys, <String>['k1']);
    expect(all['k1']!.signature, 'baru');
    expect(all['k1']!.taskId, 'a');
  });

  test(
    'ID notifikasi harus unik: tabrakan menggagalkan seluruh transaksi',
    () async {
      await repo.apply(
        upserts: <StoredReminder>[_row('k1', 1)],
        deleteKeys: const <String>[],
      );
      await expectLater(
        repo.apply(
          upserts: <StoredReminder>[_row('k3', 3), _row('k4', 1)],
          deleteKeys: const <String>[],
        ),
        throwsA(isA<Exception>()),
      );
      expect((await repo.readAll()).keys, <String>['k1']);
    },
  );

  test('clear dan clearAllData mengosongkan tabel', () async {
    await repo.apply(
      upserts: <StoredReminder>[_row('k1', 1)],
      deleteKeys: const <String>[],
    );
    await repo.clear();
    expect(await repo.readAll(), isEmpty);

    await repo.apply(
      upserts: <StoredReminder>[_row('k1', 1)],
      deleteKeys: const <String>[],
    );
    await db.clearAllData();
    expect(await repo.readAll(), isEmpty);
  });

  test('migrasi 2 ke 3 membuat tabel tanpa menyentuh data lain', () async {
    // Meniru skema versi 2: tabel belum ada.
    await db.customStatement('DROP TABLE scheduled_reminders');
    await db.customStatement("UPDATE user_settings SET bedtime = '22:30'");

    await db.createMigrator().createTable(db.scheduledReminders);

    expect(await db.select(db.scheduledReminders).get(), isEmpty);
    final SettingsRow row = await db.select(db.userSettings).getSingle();
    expect(row.bedtime, '22:30');
  });
}
