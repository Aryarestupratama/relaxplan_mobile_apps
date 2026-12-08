import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';

/// Validasi isian akun di klien. Hanya untuk kemudahan: server tetap
/// memvalidasi dan menjadi acuan (RULE-P023). Mengembalikan pesan ramah,
/// atau `null` bila isian lolos.
abstract final class AuthValidator {
  static final RegExp _emailShape = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// [raw] dipangkas lebih dulu, sama seperti server.
  static String? email(String raw) {
    final String value = raw.trim();
    if (value.isEmpty) {
      return AppTexts.errorEmailRequired;
    }
    if (value.length > AppConstants.fallbackEmailMaxChars) {
      return AppTexts.errorEmailTooLong(AppConstants.fallbackEmailMaxChars);
    }
    if (!_emailShape.hasMatch(value)) {
      return AppTexts.errorEmailInvalid;
    }
    return null;
  }

  /// Apakah pengguna sudah mengetik kata konfirmasi hapus akun (tanpa
  /// membedakan huruf besar atau kecil dan spasi di tepi).
  static bool isDeleteConfirmed(String raw) {
    return raw.trim().toLowerCase() == AppConstants.deleteAccountConfirmWord;
  }

  /// Masuk: sandi hanya wajib diisi (panjang tidak diperiksa).
  static String? passwordForSignIn(String raw) {
    if (raw.isEmpty) {
      return AppTexts.errorPasswordRequired;
    }
    return null;
  }

  /// Daftar: panjang mengikuti aturan server.
  static String? passwordForSignUp(String raw) {
    if (raw.isEmpty) {
      return AppTexts.errorPasswordRequired;
    }
    if (raw.length < AppConstants.fallbackPasswordMinChars) {
      return AppTexts.errorPasswordTooShort(
        AppConstants.fallbackPasswordMinChars,
      );
    }
    if (raw.length > AppConstants.fallbackPasswordMaxChars) {
      return AppTexts.errorPasswordTooLong(
        AppConstants.fallbackPasswordMaxChars,
      );
    }
    return null;
  }

  static String? name(String raw) {
    final String value = raw.trim();
    if (value.isEmpty) {
      return AppTexts.errorNameRequired;
    }
    if (value.length > AppConstants.fallbackNameMaxChars) {
      return AppTexts.errorNameTooLong(AppConstants.fallbackNameMaxChars);
    }
    return null;
  }

  static String? terms({required bool accepted}) {
    return accepted ? null : AppTexts.errorTermsRequired;
  }
}
