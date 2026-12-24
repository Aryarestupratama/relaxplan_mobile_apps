import 'package:intl/intl.dart';

/// Teks tracker belajar. Fungsi murni; tanggal memerlukan
/// `initializeDateFormatting('id')`.
abstract final class TrackerLabels {
  static const String _locale = 'id';

  /// Lama fokus: "2j 10m", "2j", "45m", "0m".
  static String duration(int seconds) {
    final int minutes = seconds ~/ Duration.secondsPerMinute;
    final int h = minutes ~/ Duration.minutesPerHour;
    final int m = minutes % Duration.minutesPerHour;
    if (h > 0 && m > 0) {
      return '${h}j ${m}m';
    }
    return h > 0 ? '${h}j' : '${m}m';
  }

  /// Rentang minggu: "14 – 20 Des", atau "30 Nov – 6 Des" bila beda bulan.
  static String weekRange(DateTime start, DateTime end) {
    final DateFormat f = DateFormat('d MMM', _locale);
    final bool sameMonth = start.year == end.year && start.month == end.month;
    final String first = sameMonth ? '${start.day}' : f.format(start);
    return '$first – ${f.format(end)}';
  }

  /// Nama hari singkat: "Sen".
  static String weekday(DateTime date) =>
      DateFormat('EEE', _locale).format(date);

  /// Tanggal penuh untuk pembaca layar: "Senin, 30 November".
  static String fullDate(DateTime date) =>
      DateFormat('EEEE, d MMMM', _locale).format(date);
}
