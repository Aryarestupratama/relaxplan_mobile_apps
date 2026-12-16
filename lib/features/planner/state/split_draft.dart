import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/features/planner/data/study_period.dart';

/// Isi formulir Bagi dengan AI selama layar terbuka. Hanya di memori
/// (RULE-P031).
class SplitDraft {
  const SplitDraft({
    required this.startDate,
    this.title = '',
    this.categoryId,
    this.deadline,
    this.minutes = AppConstants.splitMinutesDefault,
    this.skipWeekdays = const <int>{},
    this.note = '',
    this.preferredPeriod,
    this.reminderOffsets = const <int>{},
  });

  final String title;
  final String? categoryId;

  /// `YYYY-MM-DD`.
  final String startDate;
  final String? deadline;

  /// Waktu per hari dalam menit (stepper, mockup 9).
  final int minutes;

  /// Nomor hari ISO: 1 (Senin) sampai 7 (Minggu).
  final Set<int> skipWeekdays;
  final String note;

  /// Jam belajar favorit; `null` berarti tanpa jam. Bawaan di layar dipilih
  /// di TASK-P098.
  final StudyPeriod? preferredPeriod;

  /// "Ingatkan saya": menit sebelum jam selesai blok. Kosong berarti tugas
  /// hasil mengikuti pengingat tenggat global (OQ-P80).
  final Set<int> reminderOffsets;

  SplitDraft copyWith({
    String? title,
    String? startDate,
    String? deadline,
    int? minutes,
    Set<int>? skipWeekdays,
    String? note,
    Set<int>? reminderOffsets,
  }) {
    return SplitDraft(
      title: title ?? this.title,
      categoryId: categoryId,
      startDate: startDate ?? this.startDate,
      deadline: deadline ?? this.deadline,
      minutes: minutes ?? this.minutes,
      skipWeekdays: skipWeekdays ?? this.skipWeekdays,
      note: note ?? this.note,
      preferredPeriod: preferredPeriod,
      reminderOffsets: reminderOffsets ?? this.reminderOffsets,
    );
  }

  /// Terpisah dari [copyWith] karena `null` berarti "Tanpa kategori".
  SplitDraft withCategory(String? id) {
    return SplitDraft(
      title: title,
      categoryId: id,
      startDate: startDate,
      deadline: deadline,
      minutes: minutes,
      skipWeekdays: skipWeekdays,
      note: note,
      preferredPeriod: preferredPeriod,
      reminderOffsets: reminderOffsets,
    );
  }

  /// Terpisah dari [copyWith] karena `null` berarti tanpa jam belajar.
  SplitDraft withPeriod(StudyPeriod? period) {
    return SplitDraft(
      title: title,
      categoryId: categoryId,
      startDate: startDate,
      deadline: deadline,
      minutes: minutes,
      skipWeekdays: skipWeekdays,
      note: note,
      preferredPeriod: period,
      reminderOffsets: reminderOffsets,
    );
  }
}
