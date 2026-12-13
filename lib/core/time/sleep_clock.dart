import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/time/floating_time.dart';

/// Hitungan jam tidur (FR-P025). Fungsi murni atas jam dinding mengambang
/// `HH:mm` (RULE-P033): tanpa jam sistem, zona waktu, atau basis data.
abstract final class SleepClock {
  /// Menit sejak 00.00 dari [bedtime] (`HH:mm`); null bila bentuknya salah.
  static int? minutesOf(String? bedtime) {
    final ({int hour, int minute})? time = FloatingTime.parseTime(bedtime);
    if (time == null) {
      return null;
    }
    return time.hour * 60 + time.minute;
  }

  /// Titik tengah tidur: jam tidur + setengah target (FR-P025), dibulatkan
  /// ke bawah ke menit. Dapat melewati tengah malam (21.00 + 4 jam = 01.00).
  static String? midsleepTime(String? bedtime, int targetMinutes) {
    return _shifted(bedtime, targetMinutes ~/ 2);
  }

  /// Jam bangun yang diperkirakan: jam tidur + target.
  static String? wakeTime(String? bedtime, int targetMinutes) {
    return _shifted(bedtime, targetMinutes);
  }

  static String? _shifted(String? bedtime, int deltaMinutes) {
    final int? start = minutesOf(bedtime);
    if (start == null) {
      return null;
    }
    final int total = (start + deltaMinutes) % AppConstants.minutesPerDay;
    return FloatingTime.formatTime(total ~/ 60, total % 60);
  }
}
