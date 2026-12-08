import 'package:relaxplan/core/api/api_client.dart';
import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/core/error/api_error_kind.dart';
import 'package:relaxplan/core/error/api_exception.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/features/auth/data/auth_session_result.dart';
import 'package:relaxplan/features/auth/data/session_profile.dart';

/// Hasil kirim ulang verifikasi (API-M005).
class ResendResult {
  const ResendResult({required this.emailVerified, required this.emailSent});

  final bool emailVerified;
  final bool emailSent;
}

/// Panggilan API akun: daftar, masuk, keluar, lupa sandi, kirim ulang
/// verifikasi, baca profil (API-M001 s.d. M006), dan hapus akun (API-M017). Satu-satunya tempat
/// JSON akun diparse (RULE-P021). Semua kegagalan berupa [ApiException].
///
/// Penggantian sandi diselesaikan di halaman web (`/reset-sandi/{token}`),
/// bukan di aplikasi.
class AuthRepository {
  AuthRepository(this._api);

  final ApiClient _api;

  Future<AuthSessionResult> login({
    required String email,
    required String password,
  }) async {
    final JsonMap data = await _api.post(
      '/auth/login',
      body: <String, Object?>{'email': email, 'password': password},
      withAuth: false,
    );
    return _parseSession(data);
  }

  /// `terms: true` dikirim karena server mewajibkannya; pengguna sudah
  /// mencentang persetujuan di layar Daftar.
  Future<AuthSessionResult> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final JsonMap data = await _api.post(
      '/auth/register',
      body: <String, Object?>{
        'name': name,
        'email': email,
        'password': password,
        'terms': true,
      },
      withAuth: false,
    );
    return _parseSession(data);
  }

  /// Respons server selalu sama, terdaftar atau tidak (API-M004).
  Future<void> forgotPassword({required String email}) async {
    await _api.post(
      '/auth/forgot-password',
      body: <String, Object?>{'email': email},
      withAuth: false,
    );
  }

  Future<ResendResult> resendVerification() async {
    final JsonMap data = await _api.post('/auth/resend-verification');
    final Object? verified = data['email_verified'];
    final Object? sent = data['email_sent'];
    if (verified is bool && sent is bool) {
      return ResendResult(emailVerified: verified, emailSent: sent);
    }
    throw _invalidResponse();
  }

  /// Profil akun dari `GET /me` (hanya bagian `user`).
  Future<SessionProfile> fetchProfile() async {
    final JsonMap data = await _api.get('/me');
    return SessionProfile.fromApi(data['user']);
  }

  /// Mencabut token yang sedang dipakai di server (API-M003).
  Future<void> logout() async {
    await _api.post('/auth/logout');
  }

  /// Menghapus akun dan seluruh datanya di server setelah konfirmasi kata
  /// sandi (API-M017, `DELETE /account`; balasan 204). Galat kata sandi dan
  /// admin terakhir datang sebagai 422 per kolom (`password`, `account`).
  Future<void> deleteAccount({required String password}) async {
    await _api.delete(
      '/account',
      body: <String, Object?>{'password': password},
    );
  }

  AuthSessionResult _parseSession(JsonMap data) {
    final Object? token = data['token'];
    if (token is! String || token.isEmpty) {
      throw _invalidResponse();
    }
    final Object? sent = data['email_sent'];
    return AuthSessionResult(
      token: token,
      profile: SessionProfile.fromApi(data['user']),
      emailSent: sent is bool ? sent : true,
    );
  }

  ApiException _invalidResponse() {
    return const ApiException(
      kind: ApiErrorKind.invalidResponse,
      message: AppTexts.errorGeneric,
    );
  }
}
