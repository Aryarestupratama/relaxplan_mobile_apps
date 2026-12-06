import 'package:relaxplan/core/error/api_error_kind.dart';

/// Galat dari pemanggilan API, sudah dipetakan dan aman ditampilkan.
///
/// Sengaja tidak menyimpan respons mentah, header, badan permintaan, atau
/// galat `dio` asli, karena semuanya bisa memuat token atau isi tugas
/// (RULE-P039, RULE-P040).
class ApiException implements Exception {
  const ApiException({
    required this.kind,
    required this.message,
    this.statusCode,
    this.code,
    this.fieldErrors = const <String, List<String>>{},
    this.retryAfter,
  });

  final ApiErrorKind kind;

  /// Pesan berbahasa Indonesia yang aman ditampilkan ke pengguna.
  final String message;

  /// Kode HTTP bila ada respons dari server.
  final int? statusCode;

  /// Kode galat server (`error.code`), misalnya `daily_limit`.
  final String? code;

  /// Galat per kolom pada 422 (`errors`).
  final Map<String, List<String>> fieldErrors;

  /// Tunggu yang diminta server lewat `Retry-After` (429).
  final Duration? retryAfter;

  /// Hanya jenis, status, dan kode; tanpa pesan atau isi respons.
  @override
  String toString() =>
      'ApiException(kind: ${kind.name}, status: $statusCode, code: $code)';
}
