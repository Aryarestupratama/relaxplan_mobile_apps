import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/planner/data/split_limits.dart';
import 'package:relaxplan/features/planner/data/split_request.dart';
import 'package:relaxplan/features/planner/state/split_draft.dart';

/// Galat per kolom formulir Bagi dengan AI; `null` berarti isian itu baik.
class SplitFormErrors {
  const SplitFormErrors({
    this.title,
    this.category,
    this.startDate,
    this.deadline,
    this.minutes,
    this.skipWeekdays,
    this.note,
    this.estimate,
  });

  /// Dari `errors` pada 422 server. Kolom yang tidak dikenal diabaikan;
  /// pemanggil memeriksa [hasAny].
  factory SplitFormErrors.fromServer(Map<String, List<String>> fields) {
    String? first(String name) {
      for (final MapEntry<String, List<String>> entry in fields.entries) {
        final bool match = entry.key == name || entry.key.startsWith('$name.');
        if (match && entry.value.isNotEmpty) {
          return entry.value.first;
        }
      }
      return null;
    }

    return SplitFormErrors(
      title: first('title'),
      category: first('category_id'),
      startDate: first('start_date'),
      deadline: first('deadline'),
      minutes: first('minutes_per_day'),
      skipWeekdays: first('skip_weekdays'),
      note: first('note'),
      estimate: first('estimate_minutes'),
    );
  }

  final String? title;
  final String? category;
  final String? startDate;
  final String? deadline;
  final String? minutes;
  final String? skipWeekdays;
  final String? note;

  /// Estimasi tugas (tidak punya kolom di formulir; tampil sebagai pesan di
  /// atas formulir).
  final String? estimate;

  bool get hasAny =>
      title != null ||
      category != null ||
      startDate != null ||
      deadline != null ||
      minutes != null ||
      skipWeekdays != null ||
      note != null ||
      estimate != null;
}

/// Validasi formulir (FR-P012). Hanya untuk kemudahan; server tetap
/// memvalidasi (RULE-P023). [today] adalah "hari" tampilan menurut jam awal
/// hari (RULE-P033).
abstract final class SplitFormValidator {
  static SplitFormErrors validate(
    SplitDraft draft, {
    required String today,
    required SplitLimits limits,
  }) {
    final String title = draft.title.trim();
    String? titleError;
    if (title.isEmpty) {
      titleError = AppTexts.errorTitleRequired;
    } else if (title.runes.length > limits.titleMaxChars) {
      titleError = AppTexts.errorTitleTooLong(limits.titleMaxChars);
    }

    final String? deadline = draft.deadline;
    String? deadlineError;
    String? skipError;
    if (deadline == null) {
      deadlineError = AppTexts.splitErrorDeadlineRequired;
    } else if (deadline.compareTo(today) < 0) {
      deadlineError = AppTexts.splitErrorDeadlinePast;
    } else if (deadline.compareTo(draft.startDate) < 0) {
      deadlineError = AppTexts.splitErrorDeadlineBeforeStart;
    } else {
      // Server memotong tanggal mulai yang sudah lewat ke hari ini.
      final String from = draft.startDate.compareTo(today) < 0
          ? today
          : draft.startDate;
      final int days = (FloatingTime.daysBetween(from, deadline) ?? 0) + 1;
      if (days > limits.maxDays) {
        deadlineError = AppTexts.splitErrorRangeTooLong(limits.maxDays);
      } else if (!_hasOpenDay(from, days, draft.skipWeekdays)) {
        skipError = AppTexts.splitErrorAllSkipped;
      }
    }

    final int minutes = draft.minutes;
    final bool minutesValid =
        minutes >= AppConstants.estimateMinMinutes &&
        minutes <= AppConstants.estimateMaxMinutes;

    final int? estimate = draft.estimateMinutes;
    final bool estimateValid =
        estimate == null ||
        (estimate >= AppConstants.estimateMinMinutes &&
            estimate <= AppConstants.estimateMaxMinutes);

    return SplitFormErrors(
      title: titleError,
      deadline: deadlineError,
      minutes: minutesValid ? null : AppTexts.splitErrorMinutes,
      skipWeekdays: skipError,
      note: draft.note.trim().runes.length > limits.noteMaxChars
          ? AppTexts.splitErrorNoteTooLong(limits.noteMaxChars)
          : null,
      estimate: estimateValid ? null : AppTexts.errorEstimateInvalid,
    );
  }

  /// Permintaan dari isian yang sudah lolos [validate]; `null` bila belum
  /// lengkap.
  static SplitRequest? toRequest(SplitDraft draft) {
    final String? deadline = draft.deadline;
    if (deadline == null) {
      return null;
    }
    final String note = draft.note.trim();
    return SplitRequest(
      title: draft.title.trim(),
      categoryId: draft.categoryId,
      startDate: draft.startDate,
      deadline: deadline,
      minutesPerDay: draft.minutes,
      skipWeekdays: draft.skipWeekdays.toList()..sort(),
      note: note.isEmpty ? null : note,
      preferredPeriod: draft.preferredPeriod,
      estimateMinutes: draft.estimateMinutes,
    );
  }

  static bool _hasOpenDay(String from, int days, Set<int> skip) {
    final DateTime? start = FloatingTime.parseDate(from);
    if (start == null) {
      return true;
    }
    for (int i = 0; i < days; i++) {
      if (!skip.contains(
        DateTime(start.year, start.month, start.day + i).weekday,
      )) {
        return true;
      }
    }
    return false;
  }
}
