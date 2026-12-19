import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/time/floating_time.dart';

/// Usulan waktu per hari dari estimasi tugas (FR-P012a bagian 1). Murni:
/// tanpa jaringan dan tanpa AI.
abstract final class SplitMinutesSuggestion {
  static const int _round = 5;

  /// Estimasi dibagi jumlah hari tersedia, dibulatkan ke atas ke kelipatan
  /// 5 menit, dibatasi 15 sampai 720. Hari tersedia: dari [startDate] (atau
  /// [today] bila sudah lewat, seperti server) sampai [deadline], tanpa hari
  /// di [skipWeekdays] (ISO 1..7).
  ///
  /// `null` bila usulan tidak dapat dihitung: tanpa estimasi atau estimasi di
  /// luar 1 sampai 1440, tenggat belum ada atau sebelum awal, atau semua
  /// hari dilewati.
  static int? suggest({
    required int? estimateMinutes,
    required String startDate,
    required String? deadline,
    required Set<int> skipWeekdays,
    required String today,
  }) {
    if (estimateMinutes == null ||
        estimateMinutes < AppConstants.estimateMinMinutes ||
        estimateMinutes > AppConstants.estimateMaxMinutes ||
        deadline == null) {
      return null;
    }
    final String from = startDate.compareTo(today) < 0 ? today : startDate;
    final DateTime? start = FloatingTime.parseDate(from);
    final int? span = FloatingTime.daysBetween(from, deadline);
    if (start == null || span == null || span < 0) {
      return null;
    }
    int open = 0;
    for (int i = 0; i <= span; i++) {
      final int weekday = DateTime(
        start.year,
        start.month,
        start.day + i,
      ).weekday;
      if (!skipWeekdays.contains(weekday)) {
        open++;
      }
    }
    if (open == 0) {
      return null;
    }
    final int perDay = (estimateMinutes + open - 1) ~/ open;
    final int rounded = (perDay + _round - 1) ~/ _round * _round;
    return rounded.clamp(
      AppConstants.splitMinutesMin,
      AppConstants.splitMinutesMax,
    );
  }
}
