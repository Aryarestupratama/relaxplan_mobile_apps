/// Pembantu tanggal dan jam lokal mengambang (ADR-P05, RULE-P033).
///
/// Tenggat disimpan sebagai teks `YYYY-MM-DD` dan `HH:mm` tanpa zona waktu.
/// Berkas ini tidak membaca jam sistem; jam diberikan pemanggil.
abstract final class FloatingTime {
  /// `YYYY-MM-DD` dari komponen tanggal [value].
  static String formatDate(DateTime value) {
    final String year = _pad(value.year, 4);
    final String month = _pad(value.month, 2);
    final String day = _pad(value.day, 2);
    return '$year-$month-$day';
  }

  /// `HH:mm`.
  static String formatTime(int hour, int minute) {
    return '${_pad(hour, 2)}:${_pad(minute, 2)}';
  }

  /// Mengurai `YYYY-MM-DD` menjadi tanggal lokal pukul 00.00; null bila
  /// bentuknya salah atau tanggalnya tidak ada di kalender.
  static DateTime? parseDate(String? value) {
    if (value == null) {
      return null;
    }
    final RegExpMatch? m = _datePattern.firstMatch(value);
    if (m == null) {
      return null;
    }
    final int? year = _group(m, 1);
    final int? month = _group(m, 2);
    final int? day = _group(m, 3);
    if (year == null || month == null || day == null) {
      return null;
    }
    final DateTime parsed = DateTime(year, month, day);
    // DateTime menggulung tanggal yang tidak ada (31 Februari), jadi dicek.
    if (parsed.year != year || parsed.month != month || parsed.day != day) {
      return null;
    }
    return parsed;
  }

  /// Mengurai `HH:mm`; null bila bentuknya salah.
  static ({int hour, int minute})? parseTime(String? value) {
    if (value == null) {
      return null;
    }
    final RegExpMatch? m = _timePattern.firstMatch(value);
    if (m == null) {
      return null;
    }
    final int? hour = _group(m, 1);
    final int? minute = _group(m, 2);
    if (hour == null || minute == null || hour > 23 || minute > 59) {
      return null;
    }
    return (hour: hour, minute: minute);
  }

  /// Selisih hari kalender `to - from` (keduanya tanggal `YYYY-MM-DD`);
  /// null bila salah satunya tidak valid.
  static int? daysBetween(String from, String to) {
    final DateTime? a = parseDate(from);
    final DateTime? b = parseDate(to);
    if (a == null || b == null) {
      return null;
    }
    // Dihitung di UTC agar pergantian jam musim tidak memengaruhi selisih.
    return DateTime.utc(
      b.year,
      b.month,
      b.day,
    ).difference(DateTime.utc(a.year, a.month, a.day)).inDays;
  }

  /// Tanggal [date] digeser [days] hari kalender (negatif ke belakang),
  /// pukul 00.00. Hanya komponen tanggal yang dipakai.
  static DateTime addDays(DateTime date, int days) {
    return DateTime(date.year, date.month, date.day + days);
  }

  /// Hari Senin pada minggu [date] (minggu Indonesia dimulai Senin).
  static DateTime weekStart(DateTime date) {
    return addDays(date, -(date.weekday - DateTime.monday));
  }

  static final RegExp _datePattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');
  static final RegExp _timePattern = RegExp(r'^(\d{2}):(\d{2})$');

  static int? _group(RegExpMatch match, int index) {
    return int.tryParse(match.group(index) ?? '');
  }

  static String _pad(int value, int width) {
    return value.toString().padLeft(width, '0');
  }
}
