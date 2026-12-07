import 'package:relaxplan/features/auth/data/session_profile.dart';

/// Keadaan sesi akun di perangkat.
///
/// Dibaca dari penyimpanan aman tanpa jaringan, sehingga aplikasi bisa
/// dibuka offline dengan akun yang sudah masuk (NFR-P05).
sealed class SessionState {
  const SessionState();
}

/// Token dan ringkasan akun sedang dibaca dari penyimpanan.
class SessionLoading extends SessionState {
  const SessionLoading();
}

/// Belum masuk. [notice] menjelaskan mengapa pengguna kembali ke Masuk
/// (sesi berakhir, akun dinonaktifkan); `null` pada keluar biasa.
class SignedOut extends SessionState {
  const SignedOut({this.notice});

  final String? notice;
}

/// Sudah masuk. [mailNotSent] hanya `true` tepat setelah daftar bila email
/// verifikasi gagal terkirim.
class SignedIn extends SessionState {
  const SignedIn(this.profile, {this.mailNotSent = false});

  final SessionProfile profile;
  final bool mailNotSent;

  bool get isVerified => profile.emailVerified;
}
