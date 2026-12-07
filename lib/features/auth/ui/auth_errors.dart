import 'package:relaxplan/core/error/api_error_kind.dart';
import 'package:relaxplan/core/error/api_exception.dart';
import 'package:relaxplan/core/texts/app_texts.dart';

/// Menerjemahkan galat API akun menjadi teks layar. Hanya memakai pesan yang
/// aman ditampilkan (RULE-P039).
abstract final class AuthErrors {
  /// Kode server untuk email atau kata sandi yang tidak cocok (401).
  static const String invalidCredentialsCode = 'invalid_credentials';

  /// Pesan umum untuk kartu galat di atas formulir.
  static String message(ApiException error) {
    if (error.code == invalidCredentialsCode) {
      return AppTexts.loginInvalid;
    }
    return error.message;
  }

  /// Galat server untuk satu kolom (422), atau `null`.
  static String? field(ApiException error, String name) {
    return error.fieldErrors[name]?.firstOrNull;
  }

  /// Pesan untuk kartu galat umum, atau `null` bila galat sudah tampil di
  /// bawah kolomnya ([fields] yang ada di layar).
  static String? general(ApiException error, List<String> fields) {
    final bool shownUnderField =
        error.kind == ApiErrorKind.validation &&
        fields.any((String name) => field(error, name) != null);
    return shownUnderField ? null : message(error);
  }
}
