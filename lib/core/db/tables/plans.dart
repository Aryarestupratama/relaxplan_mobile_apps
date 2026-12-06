import 'package:drift/drift.dart';

/// ENT-P02 lokal: satu baris per pembagian AI yang diterapkan.
@DataClassName('Plan')
class Plans extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get categoryId => text().nullable()();

  /// Tanggal mengambang `YYYY-MM-DD` (ADR-P05).
  TextColumn get startDate => text()();
  TextColumn get endDate => text()();
  IntColumn get minutesPerDay => integer()();

  /// Hari ISO 1..7 dipisah koma, atau kosong.
  TextColumn get skipWeekdays => text().nullable()();
  TextColumn get methodKey => text()();
  BoolColumn get aiText => boolean().withDefault(const Constant(false))();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
