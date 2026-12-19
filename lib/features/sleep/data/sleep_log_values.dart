/// Aturan murni catatan tidur (FR-P035). Tanpa akses basis data.
abstract final class SleepLogValues {
  /// Batas durasi yang diterima (menit): 1 sampai 16 jam. Angka ini asumsi
  /// (OQ-P116), bukan aturan server.
  static const int minMinutes = 60;
  static const int maxMinutes = 960;

  static const int _day = 1440;

  static final RegExp _date = RegExp(r'^\d{4}-\d{2}-\d{2}$');
  static final RegExp _time = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)(:[0-5]\d)?$');

  static bool isDate(String value) {
    if (!_date.hasMatch(value)) {
      return false;
    }
    final DateTime? parsed = DateTime.tryParse(value);
    return parsed != null && parsed.toIso8601String().substring(0, 10) == value;
  }

  /// `HH:mm` atau `HH:mm:ss` menjadi `HH:mm`; `null` bila bukan jam.
  static String? normalizeTime(String value) {
    final RegExpMatch? match = _time.firstMatch(value);
    return match == null ? null : '${match[1]}:${match[2]}';
  }

  /// Menit sejak 00:00 dari `HH:mm`, atau `null` bila bukan jam.
  static int? minutesOfDay(String value) {
    final String? time = normalizeTime(value);
    if (time == null) {
      return null;
    }
    return int.parse(time.substring(0, 2)) * 60 + int.parse(time.substring(3));
  }

  /// `HH:mm` dari menit sejak 00:00 (0..1439).
  static String clockOfMinute(int minute) {
    final int hour = minute ~/ 60;
    final int rest = minute % 60;
    return '${hour.toString().padLeft(2, '0')}:'
        '${rest.toString().padLeft(2, '0')}';
  }

  /// Durasi tidur dalam menit. Bangun lebih awal dari tidur berarti lewat
  /// tengah malam. `null` bila jam tidak valid atau sama (tidak ada tidur).
  static int? durationMinutes(String bedtime, String wakeTime) {
    final int? bed = minutesOfDay(bedtime);
    final int? wake = minutesOfDay(wakeTime);
    if (bed == null || wake == null || bed == wake) {
      return null;
    }
    return (wake - bed) % _day;
  }

  static bool isValidDuration(String bedtime, String wakeTime) {
    final int? minutes = durationMinutes(bedtime, wakeTime);
    return minutes != null && minutes >= minMinutes && minutes <= maxMinutes;
  }
}
