import 'package:drift/drift.dart';

/// ENT-P07 lokal (Fase 2, TASK-P071): satu sesi fokus atau jeda Pomodoro yang
/// sudah berakhir atau dihentikan. Hanya angka dan cap waktu, tanpa judul atau
/// isi tugas (RULE-P040). Timer yang sedang berjalan tidak disimpan di sini;
/// sesi baru ditulis setelah berakhir (OQ-P36).
///
/// `task_id` opsional dan tidak memakai kunci asing: sesi tetap menjadi
/// riwayat walau tugasnya dihapus, sama dengan server.
@DataClassName('FocusSession')
@TableIndex(name: 'idx_focus_sessions_started_at', columns: {#startedAt})
@TableIndex(name: 'idx_focus_sessions_task_id', columns: {#taskId})
class FocusSessions extends Table {
  TextColumn get id => text()();
  TextColumn get taskId => text().nullable()();

  /// `focus`, `short_break`, atau `long_break`.
  TextColumn get kind => text()();
  IntColumn get plannedSeconds => integer()();
  IntColumn get actualSeconds => integer()();

  /// UTC ISO-8601.
  TextColumn get startedAt => text()();
  TextColumn get endedAt => text()();

  /// Selesai penuh (true) atau dihentikan lebih awal (false).
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
