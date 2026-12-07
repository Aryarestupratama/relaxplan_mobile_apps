import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/features/auth/state/session_state.dart';

/// Memutuskan ke mana pengguna diarahkan menurut keadaan sesi; `null`
/// berarti tetap di [location]. Fungsi murni agar mudah diuji.
///
/// - Sesi sedang dibaca: layar tunggu.
/// - Belum masuk: hanya layar Masuk, Daftar, dan Lupa kata sandi.
/// - Sudah masuk tetapi email belum terverifikasi: hanya Cek email.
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

  switch (session) {
    case SessionLoading():
      return location == AppRoutes.splash ? null : AppRoutes.splash;
    case SignedOut():
      return guestRoutes.contains(location) ? null : AppRoutes.signIn;
    case SignedIn(isVerified: false):
      return location == AppRoutes.verifyEmail ? null : AppRoutes.verifyEmail;
    case SignedIn():
      final bool accountOnly =
          location == AppRoutes.splash ||
          location == AppRoutes.verifyEmail ||
          guestRoutes.contains(location);
      return accountOnly ? AppRoutes.home : null;
  }
}
