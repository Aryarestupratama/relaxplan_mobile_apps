import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/features/auth/state/session_state.dart';

/// Memutuskan ke mana pengguna diarahkan menurut keadaan sesi; `null`
/// berarti tetap di [location]. Fungsi murni agar mudah diuji.
///
/// - Sesi sedang dibaca: layar tunggu.
/// - Belum masuk: hanya layar Masuk, Daftar, Lupa kata sandi, teks
///   Ketentuan serta Privasi, dan Kontak bantuan. Bila [onboardingPending],
///   layar tamu didahului Onboarding (SCR-P02); teks hukum dan Kontak
///   bantuan tetap terbuka. Onboarding yang sudah selesai menuju Masuk.
/// - Sudah masuk tetapi email belum terverifikasi: hanya Cek email, Hapus
///   akun (server sengaja mengizinkannya tanpa verifikasi), teks hukum, dan
///   Kontak bantuan.
/// - Sudah masuk dan terverifikasi: layar akun tamu dan Cek email tidak
///   dipakai lagi, pengguna dibawa ke Beranda. Bila [setupPending], Beranda
///   didahului layar Penyiapan pengingat (SCR-P07) satu kali; rute lain
///   (mis. tautan dari notifikasi) tidak dihalangi.
String? authRedirect({
  required SessionState session,
  required String location,
  bool setupPending = false,
  bool onboardingPending = false,
}) {
  const Set<String> guestRoutes = <String>{
    AppRoutes.signIn,
    AppRoutes.signUp,
    AppRoutes.forgotPassword,
  };
  const Set<String> publicRoutes = <String>{
    AppRoutes.terms,
    AppRoutes.privacy,
    AppRoutes.crisisContacts,
  };

  switch (session) {
    case SessionLoading():
      return location == AppRoutes.splash ? null : AppRoutes.splash;
    case SignedOut():
      if (publicRoutes.contains(location)) {
        return null;
      }
      if (onboardingPending) {
        return location == AppRoutes.onboarding ? null : AppRoutes.onboarding;
      }
      return guestRoutes.contains(location) ? null : AppRoutes.signIn;
    case SignedIn(isVerified: false):
      final bool open =
          location == AppRoutes.verifyEmail ||
          location == AppRoutes.deleteAccount ||
          publicRoutes.contains(location);
      return open ? null : AppRoutes.verifyEmail;
    case SignedIn():
      if (setupPending && location == AppRoutes.home) {
        return AppRoutes.setup;
      }
      if (!setupPending && location == AppRoutes.setup) {
        return AppRoutes.home;
      }
      final bool accountOnly =
          location == AppRoutes.splash ||
          location == AppRoutes.verifyEmail ||
          location == AppRoutes.onboarding ||
          guestRoutes.contains(location);
      return accountOnly ? AppRoutes.home : null;
  }
}
