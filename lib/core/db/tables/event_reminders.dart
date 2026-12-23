import 'package:drift/drift.dart';

/// ENT-P13 lokal (FR-P055): pengingat acara, terpisah dari tugas.
@DataClassName('EventReminder')
class EventReminders extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get note => text().nullable()();

  /// Tanggal `YYYY-MM-DD` dan jam `HH:mm` mengambang (ADR-P05); jam kosong
  /// berarti seharian.
  TextColumn get startsOn => text()();
  TextColumn get startsAt => text().nullable()();

  /// Menit sebelum acara dipisah koma; kosong berarti bawaan acara.
  TextColumn get reminderOffsets => text().nullable()();

  /// Aturan pengulangan (FR-P056) sebagai JSON; dipakai mulai TASK-P161.
  TextColumn get repeatRule => text().nullable()();

  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
