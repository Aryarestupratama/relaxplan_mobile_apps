import 'package:drift/drift.dart';

/// ENT-P09 lokal (Fase 3, TASK-P100): metadata lampiran berkas. Nama berkas
/// adalah isi pengguna dan tidak boleh masuk log (RULE-P040). Tanpa kunci
/// asing: pemilik (tugas atau catatan) bisa tiba lebih dulu atau belakangan
/// lewat pull. Isi berkas tidak ada di basis data: berkas disimpan di folder
/// privat aplikasi dengan nama sama dengan [id] (cache unduhan, atau salinan
/// yang menunggu diunggah).
@DataClassName('Attachment')
@TableIndex(name: 'idx_attachments_owner', columns: {#ownerType, #ownerId})
class Attachments extends Table {
  TextColumn get id => text()();

  /// `task` atau `note`.
  TextColumn get ownerType => text()();
  TextColumn get ownerId => text()();
  TextColumn get originalName => text()();

  /// Tipe MIME. Sebelum diunggah hanya tebakan dari ekstensi; server
  /// menetapkan nilai akhirnya dari isi berkas.
  TextColumn get mime => text()();
  IntColumn get sizeBytes => integer()();

  /// `synced`, `queued` (menunggu unggah), `failed` (ditolak server; hanya
  /// bisa diulang atau dibuang pengguna), atau `deleting` (dihapus pengguna,
  /// menunggu DELETE ke server; disembunyikan dari tampilan).
  TextColumn get transferState =>
      text().withDefault(const Constant('synced'))();

  /// Kode galat server saat `failed`; tidak pernah pesannya (RULE-P040).
  TextColumn get lastErrorCode => text().nullable()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
