import 'package:relaxplan/core/config/app_constants.dart';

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

  SplitDraft copyWith({
    String? title,
    String? startDate,
    String? deadline,
    int? minutes,
    Set<int>? skipWeekdays,
    String? note,
  }) {
    return SplitDraft(
      title: title ?? this.title,
      categoryId: categoryId,
      startDate: startDate ?? this.startDate,
      deadline: deadline ?? this.deadline,
      minutes: minutes ?? this.minutes,
      skipWeekdays: skipWeekdays ?? this.skipWeekdays,
      note: note ?? this.note,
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
    );
  }
}
