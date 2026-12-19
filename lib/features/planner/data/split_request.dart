import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/features/planner/data/study_period.dart';

/// Isi permintaan `POST /relaxplan/split` (API-P003). Hanya isian formulir
/// yang ada di sini; tidak ada data lain yang boleh ikut (FR-P018,
/// RULE-P082).
class SplitRequest {
  const SplitRequest({
    required this.title,
    required this.categoryId,
    required this.startDate,
    required this.deadline,
    required this.minutesPerDay,
    required this.skipWeekdays,
    required this.note,
    this.preferredPeriod,
    this.estimateMinutes,
  });

  final String title;
  final String? categoryId;

  /// `YYYY-MM-DD`, tanggal mengambang (ADR-P05).
  final String startDate;
  final String deadline;
  final int minutesPerDay;

  /// Nomor hari ISO: 1 (Senin) sampai 7 (Minggu).
  final List<int> skipWeekdays;
  final String? note;

  /// Jam belajar favorit; `null` berarti tanpa jam (seperti sebelum P096).
  final StudyPeriod? preferredPeriod;

  /// Estimasi total tugas (FR-P012a); dikirim hanya bila terisi.
  final int? estimateMinutes;

  JsonMap toJson() => <String, Object?>{
    'title': title,
    'category_id': categoryId,
    'start_date': startDate,
    'deadline': deadline,
    'minutes_per_day': minutesPerDay,
    'skip_weekdays': skipWeekdays,
    'note': note,
    if (estimateMinutes != null) 'estimate_minutes': estimateMinutes,
    if (preferredPeriod != null) 'preferred_period': preferredPeriod!.key,
  };
}
