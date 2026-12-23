import 'package:drift/drift.dart';

/// ENT-P03 lokal (kolom Fase 1 dan 2).
@DataClassName('Task')
@TableIndex(name: 'idx_tasks_due_date', columns: {#dueDate})
@TableIndex(name: 'idx_tasks_plan_id', columns: {#planId})
@TableIndex(name: 'idx_tasks_status', columns: {#status})
class Tasks extends Table {
  TextColumn get id => text()();
  TextColumn get categoryId => text().nullable()();
  TextColumn get planId => text().nullable()();
  IntColumn get planPart => integer().nullable()();
  IntColumn get portionPercent => integer().nullable()();

  /// `manual` atau `ai`.
  TextColumn get source => text().withDefault(const Constant('manual'))();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();

  /// 1 Tinggi, 2 Sedang, 3 Rendah.
  IntColumn get priority => integer().withDefault(const Constant(2))();

  /// 0 Belum, 1 Dikerjakan, 2 Selesai.
  IntColumn get status => integer().withDefault(const Constant(0))();

  /// Tanggal `YYYY-MM-DD` dan jam `HH:mm` mengambang (ADR-P05, RULE-P033).
  TextColumn get dueDate => text().nullable()();
  TextColumn get dueTime => text().nullable()();

  /// Blok jam pada timeline Jadwal (Fase 2, TASK-P071): `HH:mm` mengambang
  /// pada hari [dueDate]. Kosong bila tugas tidak punya blok. Aturan server:
  /// jam mulai butuh [dueDate]; jam selesai butuh jam mulai dan harus
  /// setelahnya pada hari yang sama (OQ-P36).
  TextColumn get startTime => text().nullable()();
  TextColumn get endTime => text().nullable()();
  IntColumn get estimateMinutes => integer().nullable()();

  /// Selisih pengingat tenggat milik tugas ini, menit sebelum tenggat dipisah
  /// koma (mis. `30` atau `1440,60,0`). Kosong berarti mengikuti
  /// `user_settings.reminder_offsets` (OQ-P77). Hanya berarti bila ada
  /// [dueDate].
  TextColumn get reminderOffsets => text().nullable()();

  /// Aturan pengulangan (FR-P056) sebagai JSON (`RepeatRule`).
  TextColumn get repeatRule => text().nullable()();

  /// Penilaian Eisenhower (Fase 4, FR-P040a, TASK-P131). Kosong pada keduanya
  /// berarti belum dinilai; kuadran lalu memakai aturan turunan.
  BoolColumn get isImportant => boolean().nullable()();
  BoolColumn get isUrgent => boolean().nullable()();

  /// UTC ISO-8601; terisi saat status Selesai.
  TextColumn get completedAt => text().nullable()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
