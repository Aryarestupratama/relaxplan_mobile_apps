import 'package:drift/drift.dart';

/// ENT-L03: pengingat yang sudah dijadwalkan ke sistem. Tidak disinkron dan
/// ikut terhapus saat keluar akun (`clearAllData`).
///
/// Berisi kunci, ID notifikasi, waktu tembak, dan sidik jari isi; judul
/// tugas tidak disalin ke sini (RULE-P031).
@DataClassName('ScheduledReminderRow')
class ScheduledReminders extends Table {
  /// Contoh: `task:<id>:offset:60`, `task:<id>:day:1`.
  TextColumn get reminderKey => text()();

  /// ID notifikasi Android, diturunkan stabil dari kunci (unik).
  IntColumn get notifId => integer().unique()();

  /// Waktu tembak lokal mengambang, ISO-8601 tanpa zona (RULE-P033).
  TextColumn get fireAt => text()();

  /// `deadline` (Fase 1).
  TextColumn get channel => text()();
  TextColumn get taskId => text().nullable()();

  /// Sidik jari isi (waktu, judul, teks, saluran, mode, visibilitas). Berubah
  /// bila pengingat harus dijadwalkan ulang; menambah ENT-L03.
  TextColumn get signature => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{reminderKey};
}
