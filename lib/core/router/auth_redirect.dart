import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/features/auth/state/session_state.dart';

/// Memutuskan ke mana pengguna diarahkan menurut keadaan sesi; `null`
/// berarti tetap di [location]. Fungsi murni agar mudah diuji.
///
/// - Sesi sedang dibaca: layar tunggu.
/// - Belum masuk: hanya layar Masuk, Daftar, Lupa kata sandi, dan teks
///   Ketentuan serta Privasi.
/// - Sudah masuk tetapi email belum terverifikasi: hanya Cek email, Hapus
///   akun (server sengaja mengizinkannya tanpa verifikasi), dan teks hukum.
/// - Sudah masuk dan terverifikasi: layar akun tamu dan Cek email tidak
///   dipakai lagi, pengguna dibawa ke Beranda.
String? authRedirect({
  required SessionState session,
  required String location,
}) {
  const Set<String> guestRoutes = <String>{
    AppRoutes.signIn,
    AppRoutes.signUp,
    AppRoutes.forgotPassword,
  };
  const Set<String> legalRoutes = <String>{AppRoutes.terms, AppRoutes.privacy};

  switch (session) {
    case SessionLoading():
      return location == AppRoutes.splash ? null : AppRoutes.splash;
    case SignedOut():
      final bool open =
          guestRoutes.contains(location) || legalRoutes.contains(location);
      return open ? null : AppRoutes.signIn;
    case SignedIn(isVerified: false):
      final bool open =
          location == AppRoutes.verifyEmail ||
          location == AppRoutes.deleteAccount ||
          legalRoutes.contains(location);
      return open ? null : AppRoutes.verifyEmail;
    case SignedIn():
      final bool accountOnly =
          location == AppRoutes.splash ||
          location == AppRoutes.verifyEmail ||
          guestRoutes.contains(location);
      return accountOnly ? AppRoutes.home : null;
  }
}
