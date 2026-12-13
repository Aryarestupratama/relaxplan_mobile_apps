import 'package:drift/drift.dart';

/// ENT-L04 (Fase 2, TASK-P079): riwayat pengingat untuk Kotak Notifikasi.
/// Tidak disinkron dan ikut terhapus saat keluar akun (`clearAllData`).
///
/// Baris ditulis saat pengingat dijadwalkan (bukan saat berbunyi: tidak ada
/// proses latar belakang, RULE-P032) dengan `fired_at` = waktu tembaknya,
/// dan baru tampil setelah `fired_at` lewat. Isinya sama dengan notifikasi,
/// jadi mengikuti pengaturan "sembunyikan judul" (RULE-P045). Tidak boleh
/// dicatat ke log (RULE-P040).
@DataClassName('InboxNotificationRow')
@TableIndex(name: 'idx_inbox_fired_at', columns: {#firedAt})
@TableIndex(name: 'idx_inbox_reminder_key', columns: {#reminderKey})
class InboxNotifications extends Table {
  /// `<reminder_key>@<fired_at>`: waktu tembak ikut di ID supaya pengingat
  /// yang sudah berbunyi tidak tertimpa saat tenggat tugas digeser.
  TextColumn get id => text()();

  /// Kunci pengingat asal (Schema ENT-L03), mis. `task:<id>:offset:60`.
  TextColumn get reminderKey => text()();

  /// Saluran: `deadline`, `sleep`, atau `sleep_affirmation`.
  TextColumn get kind => text()();
  TextColumn get title => text()();
  TextColumn get body => text()();

  /// Hanya ID (RULE-P045): `task:<id>` atau `sleep`.
  TextColumn get payload => text()();

  /// Waktu tembak lokal mengambang, ISO-8601 tanpa zona (RULE-P033).
  TextColumn get firedAt => text()();
  BoolColumn get isRead => boolean().withDefault(const Constant(false))();

  /// Waktu lokal mengambang pengingat ini berbunyi lagi; null bila tidak
  /// ditunda.
  TextColumn get snoozedUntil => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
