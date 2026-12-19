import 'package:drift/drift.dart';

/// Riwayat bentrok jam tidur (TASK-P125, OQ-P117): satu baris tiap kali
/// pengguna memilih menggeser atau tetap pada dialog SCR-P32. Hanya lokal,
/// tanpa sinkron dan tanpa antrean. Sengaja tanpa ID atau judul tugas
/// (RULE-P040): hanya tanggal dan pilihannya.
@DataClassName('SleepConflictRecord')
@TableIndex(name: 'idx_sleep_conflicts_date', columns: {#conflictDate})
class SleepConflicts extends Table {
  TextColumn get id => text()();

  /// Tanggal lokal saat pengguna memilih, `YYYY-MM-DD`.
  TextColumn get conflictDate => text()();

  /// `shifted` atau `kept`.
  TextColumn get action => text()();
  TextColumn get createdAt => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
