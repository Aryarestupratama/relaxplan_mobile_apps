import 'package:relaxplan/core/config/app_constants.dart';

/// Pilihan Tunda di Kotak Notifikasi (FR-P027) `[Assumption]`.
enum SnoozeOption {
  shortWhile,
  longWhile,
  tomorrowMorning;

  /// Waktu berbunyi lagi untuk penundaan yang dipilih pada [now]. Menit
  /// dan detik dibulatkan ke menit penuh (alarm dijadwalkan per menit).
  /// "Besok pagi" jatuh pada [AppConstants.reminderDateOnlyHour] hari
  /// kalender berikutnya.
  DateTime resolve(DateTime now) {
    final DateTime minute = DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute,
    );
    switch (this) {
      case SnoozeOption.shortWhile:
        return _plusMinutes(minute, AppConstants.inboxSnoozeShortMinutes);
      case SnoozeOption.longWhile:
        return _plusMinutes(minute, AppConstants.inboxSnoozeLongMinutes);
      case SnoozeOption.tomorrowMorning:
        return DateTime(
          now.year,
          now.month,
          now.day + 1,
          AppConstants.reminderDateOnlyHour,
        );
    }
  }

  /// Ditambah di UTC supaya pergantian jam musim tidak menggeser hasilnya;
  /// dibaca kembali sebagai waktu dinding mengambang.
  static DateTime _plusMinutes(DateTime floating, int minutes) {
    final DateTime utc = DateTime.utc(
      floating.year,
      floating.month,
      floating.day,
      floating.hour,
      floating.minute,
    ).add(Duration(minutes: minutes));
    return DateTime(utc.year, utc.month, utc.day, utc.hour, utc.minute);
  }
}
