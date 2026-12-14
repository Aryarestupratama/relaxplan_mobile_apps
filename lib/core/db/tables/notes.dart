import 'package:drift/drift.dart';

/// ENT-P08 lokal (Fase 3, TASK-P091): catatan belajar. Isinya tidak boleh
/// masuk log (RULE-P040). Tanpa kunci asing: tugas atau kategori yang dihapus
/// tidak membuang catatan, sama dengan server.
@DataClassName('Note')
@TableIndex(name: 'idx_notes_note_date', columns: {#noteDate})
class Notes extends Table {
  TextColumn get id => text()();
  TextColumn get taskId => text().nullable()();
  TextColumn get categoryId => text().nullable()();

  /// Tanggal mengambang `YYYY-MM-DD`.
  TextColumn get noteDate => text()();
  TextColumn get topic => text()();
  TextColumn get body => text().nullable()();

  /// 1..3, refleksi diri saja; tidak pernah dinilai.
  IntColumn get understanding => integer().nullable()();
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
