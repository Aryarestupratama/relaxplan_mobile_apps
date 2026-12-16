import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/features/planner/data/plan_draft.dart';
import 'package:relaxplan/features/planner/data/split_result.dart';
import 'package:relaxplan/features/planner/state/split_draft.dart';
import 'package:relaxplan/features/planner/state/split_preview.dart';

/// Menyusun [PlanDraft] dari isian, jawaban server, dan pratinjau yang sudah
/// disunting. Logika murni (tanpa basis data) supaya mudah diuji.
abstract final class PlanDraftBuilder {
  /// [titleMaxChars] adalah batas judul dari server (`title_max_chars`).
  ///
  /// Aturan (`[Assumption]`, Architecture 6.25):
  /// - rentang rencana: dari tanggal bagian paling awal sampai tenggat
  ///   (atau tanggal bagian paling akhir bila lebih akhir), jadi selalu
  ///   di dalam rentang yang diterima server (maks. 31 hari);
  /// - `minutes_per_day` baris rencana dipotong ke 15..720 (OQ-P34);
  /// - judul tugas: teks AI apa adanya; bila teks cadangan (`ai_text =
  ///   false`), `nama tugas: Bagian n dari N` dengan nomor menurut
  ///   urutan akhir pratinjau.
  static PlanDraft build({
    required SplitDraft draft,
    required SplitResult result,
    required SplitPreview preview,
    required int titleMaxChars,
  }) {
    final List<SplitItem> items = preview.items;
    final String planTitle = _truncate(draft.title.trim(), titleMaxChars);
    final String firstDate = items.first.date;
    final String lastDate = items.last.date;
    final String? deadline = draft.deadline;
    final String endDate = deadline != null && deadline.compareTo(lastDate) > 0
        ? deadline
        : lastDate;

    final List<int> skipped = draft.skipWeekdays.toList()..sort();

    return PlanDraft(
      title: planTitle,
      categoryId: draft.categoryId,
      startDate: firstDate,
      endDate: endDate,
      minutesPerDay: _clampMinutes(items.first.minutes),
      skipWeekdays: skipped.isEmpty ? null : skipped.join(','),
      methodKey: result.method,
      aiText: result.aiText,
      reminderOffsets: _reminderOffsets(draft.reminderOffsets),
      parts: <PlanPartDraft>[
        for (int i = 0; i < items.length; i++)
          PlanPartDraft(
            date: items[i].date,
            portionPercent: items[i].portionPercent,
            minutes: items[i].minutes,
            title: _partTitle(
              planTitle: planTitle,
              item: items[i],
              number: i + 1,
              total: items.length,
              aiText: result.aiText,
              max: titleMaxChars,
            ),
            description: _description(items[i].description),
            startTime: items[i].startTime,
            endTime: items[i].endTime,
          ),
      ],
    );
  }

  /// Urut dari terbesar, dipisah koma (sama dengan `ReminderOffsets`);
  /// `null` bila kosong supaya tugas mengikuti pengaturan global.
  static String? _reminderOffsets(Set<int> offsets) {
    if (offsets.isEmpty) {
      return null;
    }
    final List<int> sorted = offsets.toList()..sort((a, b) => b.compareTo(a));
    return sorted.join(',');
  }

  static String _partTitle({
    required String planTitle,
    required SplitItem item,
    required int number,
    required int total,
    required bool aiText,
    required int max,
  }) {
    if (aiText) {
      return _truncate(item.title.trim(), max);
    }
    final String suffix = ': ${AppTexts.splitFallbackPart(number, total)}';
    final int room = max - suffix.runes.length;
    if (room <= 0) {
      return _truncate(AppTexts.splitFallbackPart(number, total), max);
    }
    return '${_truncate(planTitle, room)}$suffix';
  }

  static String? _description(String text) {
    final String trimmed = text.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    return _truncate(trimmed, AppConstants.fallbackDescriptionMaxChars);
  }

  static int _clampMinutes(int minutes) {
    if (minutes < AppConstants.planMinutesPerDayMin) {
      return AppConstants.planMinutesPerDayMin;
    }
    if (minutes > AppConstants.planMinutesPerDayMax) {
      return AppConstants.planMinutesPerDayMax;
    }
    return minutes;
  }

  /// Memotong menurut jumlah karakter (rune), seperti validasi server.
  static String _truncate(String text, int max) {
    if (max <= 0) {
      return '';
    }
    final List<int> runes = text.runes.toList();
    if (runes.length <= max) {
      return text;
    }
    return String.fromCharCodes(runes.take(max));
  }
}
