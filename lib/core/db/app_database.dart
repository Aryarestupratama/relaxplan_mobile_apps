import 'package:drift/drift.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/tables/categories.dart';
import 'package:relaxplan/core/db/tables/outbox_entries.dart';
import 'package:relaxplan/core/db/tables/plans.dart';
import 'package:relaxplan/core/db/tables/subtasks.dart';
import 'package:relaxplan/core/db/tables/sync_state_entries.dart';
import 'package:relaxplan/core/db/tables/tasks.dart';
import 'package:relaxplan/core/db/tables/user_settings.dart';

part 'app_database.g.dart';

/// Basis data lokal (ADR-P01). UI membaca dari sini; tulis hanya lewat
/// repository dalam satu transaksi bersama antrean (RULE-P034).
@DriftDatabase(
  tables: <Type>[
    Categories,
    Plans,
    Tasks,
    Subtasks,
    UserSettings,
    OutboxEntries,
    SyncStateEntries,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Naikkan setiap perubahan skema dan tambah langkah di [migration]
  /// (RULE-P037). Berkas `app_database.g.dart` di-commit (TASK-P005).
  @override
  int get schemaVersion => 1;

  /// Menghapus seluruh data lokal akun lalu membuat ulang baris pengaturan
  /// bawaan, dalam satu transaksi. Hanya untuk keluar akun dan sesi yang
  /// berakhir (RULE-P037, Architecture 6.5). Semua tabel ikut terhapus,
  /// termasuk tabel yang ditambah kemudian.
  Future<void> clearAllData() {
    return transaction(() async {
      for (final table in allTables.toList().reversed) {
        await delete(table).go();
      }
      await into(userSettings).insert(
        UserSettingsCompanion(id: const Value(AppConstants.settingsLocalId)),
      );
    });
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator migrator) async {
      await migrator.createAll();
      await into(userSettings).insert(
        UserSettingsCompanion(id: const Value(AppConstants.settingsLocalId)),
      );
    },
  );
}
