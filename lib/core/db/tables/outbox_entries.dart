import 'package:drift/drift.dart';

/// ENT-L01: antrean mutasi yang menunggu dikirim.
///
/// `payload_json` memuat data pribadi dan diperlakukan sama dengan tabel
/// utama (RULE-P031, RULE-P040).
@DataClassName('OutboxEntry')
@TableIndex(name: 'idx_outbox_seq', columns: {#seq}, unique: true)
class OutboxEntries extends Table {
  @override
  String get tableName => 'outbox';

  TextColumn get mutationId => text()();

  /// Urutan kirim yang pasti (naik satu per mutasi). Menambah ENT-L01 karena
  /// cap waktu saja tidak membedakan mutasi dalam satu transaksi.
  IntColumn get seq => integer()();
  TextColumn get entity => text()();
  TextColumn get op => text()();
  TextColumn get entityId => text()();
  TextColumn get payloadJson => text()();
  TextColumn get createdAt => text()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();

  /// `pending` atau `failed`.
  TextColumn get status => text().withDefault(const Constant('pending'))();

  /// Hanya kode galat, tanpa pesan.
  TextColumn get lastErrorCode => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{mutationId};
}
