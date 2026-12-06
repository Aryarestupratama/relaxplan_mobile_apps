import 'package:dio/dio.dart';
import 'package:relaxplan/core/api/session_expired_signal.dart';
import 'package:relaxplan/core/storage/token_storage.dart';

/// Memasang `Authorization: Bearer` dan menangani 401 (RULE-P039).
///
/// Token dihapus hanya bila permintaan yang ditolak memang membawa token
/// itu dan token tersimpan belum berganti (misalnya karena masuk ulang).
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required TokenStorage tokenStorage,
    required SessionExpiredSignal sessionExpired,
  }) : _tokenStorage = tokenStorage,
       _sessionExpired = sessionExpired;

  /// Isi `RequestOptions.extra` dengan `true` untuk tidak memasang token
  /// (masuk, daftar, lupa sandi, konfigurasi).
  static const String skipAuthKey = 'skipAuth';

  /// Token yang dikirim pada permintaan ini; diisi interceptor.
  static const String sentTokenKey = 'sentToken';

  final TokenStorage _tokenStorage;
  final SessionExpiredSignal _sessionExpired;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[skipAuthKey] != true) {
      final String? token = await _tokenStorage.read();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
        options.extra[sentTokenKey] = token;
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final Object? sent = err.requestOptions.extra[sentTokenKey];
    if (err.response?.statusCode == 401 && sent is String) {
      final String? current = await _tokenStorage.read();
      if (current == sent) {
        try {
          await _tokenStorage.clear();
        } on Exception {
          // Tetap beri sinyal agar pengguna diarahkan masuk ulang.
        }
        _sessionExpired.notify();
      }
    }
    handler.next(err);
  }
}
