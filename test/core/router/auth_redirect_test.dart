import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/router/auth_redirect.dart';
import 'package:relaxplan/features/auth/data/session_profile.dart';
import 'package:relaxplan/features/auth/state/session_state.dart';

const SessionProfile _verified = SessionProfile(
  name: 'Dewi',
  email: 'dewi@example.test',
  emailVerified: true,
);
const SessionProfile _unverified = SessionProfile(
  name: 'Dewi',
  email: 'dewi@example.test',
  emailVerified: false,
);

String? _go(SessionState session, String location) =>
    authRedirect(session: session, location: location);

void main() {
  test('sesi dibaca: semua rute ke layar tunggu', () {
    expect(_go(const SessionLoading(), AppRoutes.home), AppRoutes.splash);
    expect(_go(const SessionLoading(), AppRoutes.splash), isNull);
  });

  test('belum masuk: hanya layar tamu', () {
    const SessionState out = SignedOut();
    expect(_go(out, AppRoutes.home), AppRoutes.signIn);
    expect(_go(out, AppRoutes.tasks), AppRoutes.signIn);
    expect(_go(out, '/tasks/abc'), AppRoutes.signIn);
    expect(_go(out, AppRoutes.splash), AppRoutes.signIn);
    expect(_go(out, AppRoutes.verifyEmail), AppRoutes.signIn);
    expect(_go(out, AppRoutes.signIn), isNull);
    expect(_go(out, AppRoutes.signUp), isNull);
    expect(_go(out, AppRoutes.forgotPassword), isNull);
  });

  test('masuk tetapi belum terverifikasi: hanya Cek email', () {
    const SessionState s = SignedIn(_unverified);
    expect(_go(s, AppRoutes.home), AppRoutes.verifyEmail);
    expect(_go(s, AppRoutes.signIn), AppRoutes.verifyEmail);
    expect(_go(s, AppRoutes.verifyEmail), isNull);
  });

  test('masuk dan terverifikasi: layar akun tamu menuju Beranda', () {
    const SessionState s = SignedIn(_verified);
    expect(_go(s, AppRoutes.home), isNull);
    expect(_go(s, AppRoutes.tasks), isNull);
    expect(_go(s, '/tasks/abc'), isNull);
    expect(_go(s, AppRoutes.signIn), AppRoutes.home);
    expect(_go(s, AppRoutes.signUp), AppRoutes.home);
    expect(_go(s, AppRoutes.verifyEmail), AppRoutes.home);
    expect(_go(s, AppRoutes.splash), AppRoutes.home);
  });

  test('teks hukum dapat dibuka di semua keadaan sesi', () {
    for (final String route in <String>[AppRoutes.terms, AppRoutes.privacy]) {
      expect(_go(const SignedOut(), route), isNull);
      expect(_go(const SignedIn(_unverified), route), isNull);
      expect(_go(const SignedIn(_verified), route), isNull);
    }
  });

  test('hapus akun: akun yang sudah masuk, juga yang belum terverifikasi', () {
    expect(_go(const SignedIn(_verified), AppRoutes.deleteAccount), isNull);
    expect(_go(const SignedIn(_unverified), AppRoutes.deleteAccount), isNull);
  });

  test('hapus akun: tamu dialihkan ke Masuk', () {
    expect(_go(const SignedOut(), AppRoutes.deleteAccount), AppRoutes.signIn);
  });

  test('Penyiapan tertunda: Beranda diarahkan ke Penyiapan satu kali', () {
    const SessionState s = SignedIn(_verified);
    String? go(String location, {required bool pending}) =>
        authRedirect(session: s, location: location, setupPending: pending);

    expect(go(AppRoutes.home, pending: true), AppRoutes.setup);
    expect(go(AppRoutes.setup, pending: true), isNull);
    // Tautan dari notifikasi tidak dihalangi.
    expect(go('/tasks/abc', pending: true), isNull);
    // Setelah selesai, Penyiapan pertama tidak dipakai lagi.
    expect(go(AppRoutes.setup, pending: false), AppRoutes.home);
    expect(go(AppRoutes.reminders, pending: false), isNull);
  });

  test('Penyiapan tidak menembus akun belum terverifikasi atau tamu', () {
    expect(
      authRedirect(
        session: const SignedIn(_unverified),
        location: AppRoutes.home,
        setupPending: true,
      ),
      AppRoutes.verifyEmail,
    );
    expect(
      authRedirect(
        session: const SignedOut(),
        location: AppRoutes.setup,
        setupPending: true,
      ),
      AppRoutes.signIn,
    );
  });

  test('kontak bantuan dapat dibuka di semua keadaan sesi', () {
    for (final SessionState session in <SessionState>[
      const SignedOut(),
      const SignedIn(_unverified),
      const SignedIn(_verified),
    ]) {
      expect(_go(session, AppRoutes.crisisContacts), isNull);
    }
  });

  test('Onboarding tertunda: tamu dibawa ke slide lebih dulu', () {
    String? go(String location) => authRedirect(
      session: const SignedOut(),
      location: location,
      onboardingPending: true,
    );

    expect(go(AppRoutes.home), AppRoutes.onboarding);
    expect(go(AppRoutes.signIn), AppRoutes.onboarding);
    expect(go(AppRoutes.signUp), AppRoutes.onboarding);
    expect(go(AppRoutes.splash), AppRoutes.onboarding);
    expect(go(AppRoutes.onboarding), isNull);
    // Teks hukum dan Kontak bantuan tetap terbuka.
    expect(go(AppRoutes.terms), isNull);
    expect(go(AppRoutes.privacy), isNull);
    expect(go(AppRoutes.crisisContacts), isNull);
  });

  test('Onboarding selesai: slide tidak dibuka lagi', () {
    expect(_go(const SignedOut(), AppRoutes.onboarding), AppRoutes.signIn);
    expect(_go(const SignedOut(), AppRoutes.signUp), isNull);
  });

  test('Onboarding tidak tampil untuk akun yang sudah masuk', () {
    for (final bool pending in <bool>[true, false]) {
      expect(
        authRedirect(
          session: const SignedIn(_verified),
          location: AppRoutes.onboarding,
          onboardingPending: pending,
        ),
        AppRoutes.home,
      );
      expect(
        authRedirect(
          session: const SignedIn(_verified),
          location: AppRoutes.home,
          onboardingPending: pending,
        ),
        isNull,
      );
      expect(
        authRedirect(
          session: const SignedIn(_unverified),
          location: AppRoutes.onboarding,
          onboardingPending: pending,
        ),
        AppRoutes.verifyEmail,
      );
    }
    expect(
      authRedirect(
        session: const SessionLoading(),
        location: AppRoutes.onboarding,
        onboardingPending: true,
      ),
      AppRoutes.splash,
    );
  });
}
