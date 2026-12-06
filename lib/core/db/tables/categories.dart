import 'package:drift/drift.dart';

/// ENT-P01 lokal. Kategori bawaan dibuat server pada pull pertama (ADR-P11).
@DataClassName('Category')
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get colorKey => text()();
  TextColumn get iconKey => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();

  /// Cap waktu UTC ISO-8601 (RULE-P033), disimpan sebagai teks agar presisi
  /// dari server tidak hilang.
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();

  /// Tanda hapus lokal; baris dibuang setelah mutasi hapus diterapkan.
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
