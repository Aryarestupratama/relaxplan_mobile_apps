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
}
