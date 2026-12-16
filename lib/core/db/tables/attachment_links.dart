import 'package:drift/drift.dart';

/// ENT-P11 lokal (Fase 3, TASK-P100): tautan lampiran, entitas sinkron `link`
/// penuh (dua arah lewat `outbox`). Tautan dan deskripsinya adalah isi
/// pengguna dan tidak boleh masuk log (RULE-P040). Tanpa kunci asing, sama
/// dengan server.
@DataClassName('AttachmentLink')
@TableIndex(name: 'idx_attachment_links_owner', columns: {#ownerType, #ownerId})
class AttachmentLinks extends Table {
  TextColumn get id => text()();

  /// `task` atau `note`.
  TextColumn get ownerType => text()();
  TextColumn get ownerId => text()();
  TextColumn get url => text()();
  TextColumn get description => text()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
