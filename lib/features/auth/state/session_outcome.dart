import 'package:relaxplan/core/error/api_exception.dart';

/// Hasil cek atau kirim ulang verifikasi email di layar Cek email.
class VerificationOutcome {
  const VerificationOutcome({
    this.error,
    this.verified = false,
    this.sent = false,
  });

  /// Galat yang aman ditampilkan; `null` bila panggilan berhasil.
  final ApiException? error;

  /// Email sudah terverifikasi (sesi sudah diperbarui; router membawa
  /// pengguna ke Beranda).
  final bool verified;

  /// Email verifikasi dikirim ulang.
  final bool sent;
}
