import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';

/// Validasi nama subtugas. Hanya untuk kemudahan pengguna; server tetap
/// memvalidasi (RULE-P023).
abstract final class SubtaskValidator {
  /// Pesan galat ramah, atau null bila nama baik.
  static String? validate(String title) {
    final String trimmed = title.trim();
    if (trimmed.isEmpty) {
      return AppTexts.errorSubtaskRequired;
    }
    // Hitung titik kode, bukan satuan UTF-16, agar emoji dihitung satu.
    if (trimmed.runes.length > AppConstants.fallbackSubtaskTitleMaxChars) {
      return AppTexts.errorSubtaskTooLong(
        AppConstants.fallbackSubtaskTitleMaxChars,
      );
    }
    return null;
  }
}
