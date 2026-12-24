import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/planner/state/split_draft.dart';

/// Usulan waktu per hari dari estimasi tugas (FR-P012a bagian 1). Murni:
/// tanpa jaringan dan tanpa AI.
abstract final class SplitMinutesSuggestion {
  static const int _round = 30;

  /// Estimasi dibagi jumlah hari tersedia, dibulatkan ke atas ke kelipatan
  /// 30 menit, dibatasi 15 sampai 720. Hari tersedia: dari [startDate] (atau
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
    final int open = openDays(
      startDate: startDate,
      deadline: deadline,
      skipWeekdays: skipWeekdays,
      today: today,
    );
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

  /// Jumlah hari tersedia dari [startDate] (atau [today] bila sudah lewat,
  /// seperti server) sampai [deadline], tanpa hari di [skipWeekdays] (ISO
  /// 1..7). 0 bila tenggat belum ada, sebelum awal, atau semua hari dilewati.
  static int openDays({
    required String startDate,
    required String? deadline,
    required Set<int> skipWeekdays,
    required String today,
  }) {
    if (deadline == null) {
      return 0;
    }
    final String from = startDate.compareTo(today) < 0 ? today : startDate;
    final DateTime? start = FloatingTime.parseDate(from);
    final int? span = FloatingTime.daysBetween(from, deadline);
    if (start == null || span == null || span < 0) {
      return 0;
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
    return open;
  }

  /// Keadaan estimasi untuk keterangan di formulir (FR-P012a); `null` bila
  /// tugas tanpa estimasi yang sah. Murni dan dihitung di perangkat.
  static SplitEstimateStatus? statusOf(
    SplitDraft draft, {
    required String today,
  }) {
    final int? estimate = draft.estimateMinutes;
    if (estimate == null ||
        estimate < AppConstants.estimateMinMinutes ||
        estimate > AppConstants.estimateMaxMinutes) {
      return null;
    }
    final int open = openDays(
      startDate: draft.startDate,
      deadline: draft.deadline,
      skipWeekdays: draft.skipWeekdays,
      today: today,
    );
    return SplitEstimateStatus(
      estimateMinutes: estimate,
      suggestedMinutes: suggest(
        estimateMinutes: estimate,
        startDate: draft.startDate,
        deadline: draft.deadline,
        skipWeekdays: draft.skipWeekdays,
        today: today,
      ),
      planMinutes: open == 0 ? null : draft.minutes * open,
      edited: draft.minutesEdited,
    );
  }
}

/// Keadaan estimasi pada formulir Bagi dengan AI.
class SplitEstimateStatus {
  const SplitEstimateStatus({
    required this.estimateMinutes,
    required this.suggestedMinutes,
    required this.planMinutes,
    required this.edited,
  });

  final int estimateMinutes;

  /// Usulan waktu per hari; `null` bila belum dapat dihitung.
  final int? suggestedMinutes;

  /// Waktu per hari kali hari tersedia; `null` bila belum dapat dihitung.
  final int? planMinutes;

  /// Pengguna sudah mengubah waktu per hari sendiri.
  final bool edited;

  bool get enough => planMinutes != null && planMinutes! >= estimateMinutes;
  bool get short => planMinutes != null && planMinutes! < estimateMinutes;
}
