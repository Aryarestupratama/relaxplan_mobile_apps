import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/core/config/app_constants.dart';

/// Batas isian formulir Bagi dengan AI. Diambil dari `GET /config`
/// (`limits.relaxplan`); angka di [AppConstants] hanya cadangan (RULE-P026).
class SplitLimits {
  const SplitLimits({
    required this.titleMaxChars,
    required this.noteMaxChars,
    required this.maxDays,
  });

  static const SplitLimits fallback = SplitLimits(
    titleMaxChars: AppConstants.fallbackTitleMaxChars,
    noteMaxChars: AppConstants.fallbackSplitNoteMaxChars,
    maxDays: AppConstants.fallbackSplitMaxDays,
  );

  /// Membaca blok `limits.relaxplan` dari isi `data` milik `GET /config`.
  /// Nilai yang hilang atau tidak masuk akal diganti cadangan.
  factory SplitLimits.fromConfig(JsonMap data) {
    final Object? limits = data['limits'];
    final Object? block = limits is JsonMap ? limits['relaxplan'] : null;
    if (block is! JsonMap) {
      return fallback;
    }
    int read(String key, int other) {
      final Object? value = block[key];
      return value is int && value > 0 ? value : other;
    }

    return SplitLimits(
      titleMaxChars: read('title_max_chars', fallback.titleMaxChars),
      noteMaxChars: read('split_note_max_chars', fallback.noteMaxChars),
      maxDays: read('split_max_days', fallback.maxDays),
    );
  }

  final int titleMaxChars;
  final int noteMaxChars;

  /// Rentang terpanjang dalam hari kalender, kedua ujung ikut.
  final int maxDays;
}
