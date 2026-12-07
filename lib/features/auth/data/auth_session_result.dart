import 'package:relaxplan/features/auth/data/session_profile.dart';

/// Hasil daftar atau masuk (API-M001, API-M002).
class AuthSessionResult {
  const AuthSessionResult({
    required this.token,
    required this.profile,
    this.emailSent = true,
  });

  /// Token Bearer. Hanya boleh disimpan lewat `TokenStorage` (RULE-P031).
  final String token;

  final SessionProfile profile;

  /// Hanya diisi pada daftar: `false` bila email verifikasi gagal terkirim
  /// (akun tetap dibuat).
  final bool emailSent;

  @override
  String toString() => 'AuthSessionResult(emailSent: $emailSent)';
}
