import 'package:intl/intl.dart';
import 'package:relaxplan/core/texts/app_texts.dart';

/// Teks tanggal untuk Jadwal. Fungsi murni; memerlukan data tanggal bahasa
/// Indonesia sudah diinisialisasi (`initializeDateFormatting('id')`).
abstract final class ScheduleLabels {
  static const String _locale = 'id';

  /// Nama hari singkat, mis. "Sen".
  static String weekdayShort(DateTime date) =>
      DateFormat('EEE', _locale).format(date);

  /// Judul hari terpilih, mis. "Senin, 7 Desember".
  static String dayHeading(DateTime date) =>
      DateFormat('EEEE, d MMMM', _locale).format(date);

  /// Label pembaca layar satu tanggal pada strip atau kisi bulan, mis.
  /// "Senin, 7 Desember, 3 tugas"; bila [hasConflict], ditambah
  /// ", ada bentrok".
  static String daySemantics(
    DateTime date,
    int taskCount, {
    bool hasConflict = false,
  }) {
    final String base =
        '${dayHeading(date)}, ${AppTexts.scheduleTaskCount(taskCount)}';
    return hasConflict ? '$base, ${AppTexts.scheduleDayConflict}' : base;
  }

  /// Judul bulan, mis. "Desember 2026".
  static String monthTitle(DateTime date) =>
      DateFormat('MMMM y', _locale).format(date);
}
