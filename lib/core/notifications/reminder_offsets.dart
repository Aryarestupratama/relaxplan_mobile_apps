import 'package:relaxplan/core/config/app_constants.dart';

/// Mengurai `reminder_offsets` (Schema ENT-P05): menit sebelum tenggat,
/// dipisah koma, mis. `1440,60,0`.
abstract final class ReminderOffsets {
  /// Selisih yang berlaku, unik dan urut dari terbesar.
  ///
  /// - Teks kosong berarti tidak ada pengingat (daftar kosong).
  /// - Entri yang bukan bilangan bulat, negatif, atau lebih jauh dari
  ///   jendela penjadwalan dibuang.
  /// - Teks tidak kosong tetapi tanpa satu pun entri valid dianggap rusak
  ///   dan diganti [AppConstants.fallbackReminderOffsets].
  static List<int> parse(String text) {
    final String trimmed = text.trim();
    if (trimmed.isEmpty) {
      return const <int>[];
    }
    const int maxOffset =
        AppConstants.reminderWindowDays * AppConstants.minutesPerDay;
    final Set<int> valid = <int>{};
    for (final String part in trimmed.split(',')) {
      final int? value = int.tryParse(part.trim());
      if (value != null && value >= 0 && value <= maxOffset) {
        valid.add(value);
      }
    }
    if (valid.isEmpty) {
      return AppConstants.fallbackReminderOffsets;
    }
    return valid.toList()..sort((a, b) => b.compareTo(a));
  }
}
