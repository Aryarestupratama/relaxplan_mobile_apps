import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';

/// Pilihan pengingat per tugas (mockup 11) dan pembacaan nilai tersimpan
/// `tasks.reminder_offsets` (menit sebelum tenggat, dipisah koma).
abstract final class TaskReminderOptions {
  /// Pilihan yang ditawarkan, dari yang paling dekat dengan tenggat.
  static const List<int> presets = <int>[0, 30, 60, 1440];

  /// Teks satu pilihan, mis. "30 menit sebelum".
  static String label(int minutes) {
    if (minutes <= 0) {
      return AppTexts.reminderAtTime;
    }
    if (minutes % AppConstants.minutesPerDay == 0) {
      return AppTexts.reminderDaysBefore(minutes ~/ AppConstants.minutesPerDay);
    }
    if (minutes % 60 == 0) {
      return AppTexts.reminderHoursBefore(minutes ~/ 60);
    }
    return AppTexts.reminderMinutesBefore(minutes);
  }

  /// Selisih yang tersimpan pada [text]; entri rusak dibuang.
  static List<int> parse(String? text) {
    final String trimmed = (text ?? '').trim();
    if (trimmed.isEmpty) {
      return const <int>[];
    }
    final Set<int> found = <int>{};
    for (final String part in trimmed.split(',')) {
      final int? value = int.tryParse(part.trim());
      if (value != null && value >= 0) {
        found.add(value);
      }
    }
    return found.toList()..sort((a, b) => b.compareTo(a));
  }

  /// Isi `reminder_offsets` untuk satu pilihan.
  static String serialize(int minutes) => '$minutes';

  /// Teks chip "Ingatkan": pilihan tunggal diberi namanya, lebih dari satu
  /// (dari perangkat atau versi lain) diringkas jumlahnya, kosong kembali ke
  /// kata "Ingatkan".
  static String chipLabel(String? text) {
    final List<int> list = parse(text);
    if (list.isEmpty) {
      return AppTexts.chipRemind;
    }
    return list.length == 1
        ? label(list.first)
        : AppTexts.reminderCount(list.length);
  }
}
