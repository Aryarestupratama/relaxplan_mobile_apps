import 'package:drift/drift.dart';

/// ENT-P12 lokal (Fase 3, TASK-P122): catatan tidur manual (FR-P035).
/// Data tidur tidak boleh masuk log (RULE-P040) dan tidak dikirim ke AI
/// (RULE-P082). Tanpa kunci asing.
///
/// Satu catatan per tanggal dijaga repository, bukan basis data: dua
/// perangkat offline bisa membuat dua baris untuk tanggal yang sama, dan
/// tampilan memakai yang `updatedAt`-nya terbaru (sama dengan server).
@DataClassName('SleepLog')
@TableIndex(name: 'idx_sleep_logs_sleep_date', columns: {#sleepDate})
class SleepLogs extends Table {
  TextColumn get id => text()();

  /// Tanggal bangun, mengambang `YYYY-MM-DD`.
  TextColumn get sleepDate => text()();

  /// Jam mengambang `HH:mm`. Bangun lebih awal dari tidur berarti lewat
  /// tengah malam.
  TextColumn get bedtime => text()();
  TextColumn get wakeTime => text()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
