import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/error/api_error_kind.dart';
import 'package:relaxplan/core/error/api_exception.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/auth/data/session_profile.dart';
import 'package:relaxplan/features/auth/state/session_controller.dart';
import 'package:relaxplan/features/auth/state/session_outcome.dart';
import 'package:relaxplan/features/auth/state/session_state.dart';
import 'package:relaxplan/features/auth/ui/sign_in_screen.dart';
import 'package:relaxplan/features/auth/ui/sign_up_screen.dart';
import 'package:relaxplan/features/auth/ui/verify_email_screen.dart';

import '../../a11y/a11y_helpers.dart';

/// Pengganti [SessionController] yang mencatat panggilan tanpa jaringan.
class _FakeSession extends SessionController {
  _FakeSession(this.initial);

  final SessionState initial;
  ApiException? signInResult;
  ApiException? signUpResult;
  VerificationOutcome checkResult = const VerificationOutcome();
  VerificationOutcome resendResult = const VerificationOutcome(sent: true);
  final List<String> calls = <String>[];

  @override
  SessionState build() => initial;

  @override
  Future<ApiException?> signIn({
    required String email,
    required String password,
  }) async {
    calls.add('signIn:$email');
    return signInResult;
  }

  @override
  Future<ApiException?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    calls.add('signUp:$name:$email');
    return signUpResult;
  }

  @override
  Future<VerificationOutcome> checkVerification() async {
    calls.add('check');
    return checkResult;
  }

  @override
  Future<VerificationOutcome> resendVerification() async {
    calls.add('resend');
    return resendResult;
  }
}

Future<void> _pump(
  WidgetTester tester,
  _FakeSession fake,
  Widget screen,
) async {
  tester.view.physicalSize = const Size(800, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sessionControllerProvider.overrideWith(() => fake)],
      child: MaterialApp(
        theme: RbTheme.light(),
        locale: const Locale('id'),
        supportedLocales: const <Locale>[Locale('id')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: screen,
      ),
    ),
  );
  await tester.pump();
}

void main() {
  group('Masuk', () {
    testWidgets('isian kosong menampilkan pesan dan tidak memanggil server', (
      tester,
    ) async {
      final _FakeSession fake = _FakeSession(const SignedOut());
      await _pump(tester, fake, const SignInScreen());

      await tester.tap(find.byKey(const Key('sign_in_button')));
      await tester.pump();

      expect(find.text(AppTexts.errorEmailRequired), findsOneWidget);
      expect(find.text(AppTexts.errorPasswordRequired), findsOneWidget);
      expect(fake.calls, isEmpty);
    });

    testWidgets('salah sandi menampilkan pesan ramah', (tester) async {
      final _FakeSession fake = _FakeSession(const SignedOut())
        ..signInResult = const ApiException(
          kind: ApiErrorKind.unauthenticated,
          message: 'Email atau kata sandi tidak cocok.',
          statusCode: 401,
          code: 'invalid_credentials',
        );
      await _pump(tester, fake, const SignInScreen());

      await tester.enterText(find.byType(TextField).at(0), 'dewi@example.test');
      await tester.enterText(find.byType(TextField).at(1), 'salah');
      await tester.tap(find.byKey(const Key('sign_in_button')));
      await tester.pump();
      await tester.pump();

      expect(fake.calls, <String>['signIn:dewi@example.test']);
      expect(find.text(AppTexts.loginInvalid), findsOneWidget);
    });

    testWidgets('pesan sesi berakhir tampil dari keadaan keluar', (
      tester,
    ) async {
      final _FakeSession fake = _FakeSession(
        const SignedOut(notice: AppTexts.errorUnauthenticated),
      );
      await _pump(tester, fake, const SignInScreen());

      expect(find.text(AppTexts.errorUnauthenticated), findsOneWidget);
    });

    testWidgets('tampilan mockup 6: tanpa nama aplikasi, tautan Daftar', (
      tester,
    ) async {
      final _FakeSession fake = _FakeSession(const SignedOut());
      await _pump(tester, fake, const SignInScreen());

      expect(find.text(AppTexts.signInTitle), findsOneWidget);
      expect(find.text(AppTexts.signInSubtitle), findsOneWidget);
      expect(find.text(AppTexts.appName), findsNothing);
      expect(find.byKey(const Key('forgot_password_link')), findsOneWidget);
      expect(find.byKey(const Key('sign_up_link')), findsOneWidget);
      // Lanjutkan dengan Google belum dibangun (abaikan, permintaan founder).
      expect(find.textContaining('Google'), findsNothing);
    });

    testWidgets('kata sandi tersamar dan dapat ditampilkan', (tester) async {
      final _FakeSession fake = _FakeSession(const SignedOut());
      await _pump(tester, fake, const SignInScreen());

      TextField field() =>
          tester.widget<TextField>(find.byType(TextField).at(1));
      expect(field().obscureText, isTrue);

      await tester.tap(find.byTooltip(AppTexts.showPassword));
      await tester.pump();
      expect(field().obscureText, isFalse);
    });
  });

  group('Daftar', () {
    testWidgets('tampilan mockup 5: tanpa nama aplikasi, label, tautan', (
      tester,
    ) async {
      final _FakeSession fake = _FakeSession(const SignedOut());
      await _pump(tester, fake, const SignUpScreen());

      expect(find.text(AppTexts.signUpTitle), findsOneWidget);
      expect(find.text(AppTexts.appName), findsNothing);
      expect(find.text(AppTexts.nameLabel), findsOneWidget);
      expect(find.text(AppTexts.termsPrefix), findsOneWidget);
      expect(find.byKey(const Key('terms_link')), findsOneWidget);
      expect(find.byKey(const Key('privacy_link')), findsOneWidget);
      expect(find.text(AppTexts.termsLinkShort), findsOneWidget);
      expect(find.text(AppTexts.privacyLinkShort), findsOneWidget);
      expect(find.byKey(const Key('back_to_sign_in_link')), findsOneWidget);
      expect(find.textContaining('Google'), findsNothing);
    });

    testWidgets('syarat kata sandi berubah saat diketik', (tester) async {
      final _FakeSession fake = _FakeSession(const SignedOut());
      await _pump(tester, fake, const SignUpScreen());

      expect(find.text('Minimal 8 karakter'), findsOneWidget);
      // Aturan huruf dan angka tidak dipakai server, jadi tidak ditampilkan.
      expect(find.text('Ada huruf dan angka'), findsNothing);
      expect(find.byIcon(RbIcons.ruleUnmet), findsOneWidget);
      expect(find.byIcon(RbIcons.ruleMet), findsNothing);

      await tester.enterText(find.byType(TextField).at(2), 'pendek');
      await tester.pump();
      expect(find.byIcon(RbIcons.ruleUnmet), findsOneWidget);

      await tester.enterText(find.byType(TextField).at(2), 'rahasia123');
      await tester.pump();
      expect(find.byIcon(RbIcons.ruleMet), findsOneWidget);
      expect(find.byIcon(RbIcons.ruleUnmet), findsNothing);
    });

    testWidgets('mengetuk kotak centang mengubah persetujuan', (tester) async {
      final _FakeSession fake = _FakeSession(const SignedOut());
      await _pump(tester, fake, const SignUpScreen());

      Checkbox box() =>
          tester.widget<Checkbox>(find.byKey(const Key('terms_checkbox')));
      expect(box().value, isFalse);
      await tester.tap(find.byKey(const Key('terms_checkbox')));
      await tester.pump();
      expect(box().value, isTrue);
    });

    testWidgets('persetujuan wajib dicentang', (tester) async {
      final _FakeSession fake = _FakeSession(const SignedOut());
      await _pump(tester, fake, const SignUpScreen());

      await tester.enterText(find.byType(TextField).at(0), 'Dewi');
      await tester.enterText(find.byType(TextField).at(1), 'dewi@example.test');
      await tester.enterText(find.byType(TextField).at(2), 'rahasia123');
      await tester.tap(find.byKey(const Key('sign_up_button')));
      await tester.pump();

      expect(find.text(AppTexts.errorTermsRequired), findsOneWidget);
      expect(fake.calls, isEmpty);
    });

    testWidgets('isian lengkap memanggil daftar', (tester) async {
      final _FakeSession fake = _FakeSession(const SignedOut());
      await _pump(tester, fake, const SignUpScreen());

      await tester.enterText(find.byType(TextField).at(0), 'Dewi');
      await tester.enterText(find.byType(TextField).at(1), 'dewi@example.test');
      await tester.enterText(find.byType(TextField).at(2), 'rahasia123');
      await tester.tap(find.byKey(const Key('terms_checkbox')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('sign_up_button')));
      await tester.pump();

      expect(fake.calls, <String>['signUp:Dewi:dewi@example.test']);
    });

    testWidgets('galat 422 per kolom tampil di bawah kolomnya', (tester) async {
      final _FakeSession fake = _FakeSession(const SignedOut())
        ..signUpResult = const ApiException(
          kind: ApiErrorKind.validation,
          message: 'Periksa lagi isianmu, ya.',
          fieldErrors: <String, List<String>>{
            'email': <String>['Email ini sudah terdaftar.'],
          },
        );
      await _pump(tester, fake, const SignUpScreen());

      await tester.enterText(find.byType(TextField).at(0), 'Dewi');
      await tester.enterText(find.byType(TextField).at(1), 'dewi@example.test');
      await tester.enterText(find.byType(TextField).at(2), 'rahasia123');
      await tester.tap(find.byKey(const Key('terms_checkbox')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('sign_up_button')));
      await tester.pump();
      await tester.pump();

      expect(find.text('Email ini sudah terdaftar.'), findsOneWidget);
      expect(find.text('Periksa lagi isianmu, ya.'), findsNothing);
    });
  });

  group('Cek email', () {
    const SessionProfile profile = SessionProfile(
      name: 'Dewi',
      email: 'dewi@example.test',
      emailVerified: false,
    );

    testWidgets('menampilkan email dan memberi tahu bila belum terverifikasi', (
      tester,
    ) async {
      final _FakeSession fake = _FakeSession(const SignedIn(profile));
      await _pump(tester, fake, const VerifyEmailScreen());

      expect(
        find.text(AppTexts.verifyBody('dewi@example.test')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('verify_done_button')));
      await tester.pump();
      await tester.pump();

      expect(fake.calls, <String>['check']);
      expect(find.text(AppTexts.verifyNotYet), findsOneWidget);
    });

    testWidgets('kirim ulang menampilkan konfirmasi', (tester) async {
      final _FakeSession fake = _FakeSession(const SignedIn(profile));
      await _pump(tester, fake, const VerifyEmailScreen());

      await tester.tap(find.byKey(const Key('verify_resend_button')));
      await tester.pump();
      await tester.pump();

      expect(fake.calls, <String>['resend']);
      expect(find.text(AppTexts.verifyResent), findsOneWidget);
    });

    testWidgets('peringatan bila email verifikasi gagal terkirim saat daftar', (
      tester,
    ) async {
      final _FakeSession fake = _FakeSession(
        const SignedIn(profile, mailNotSent: true),
      );
      await _pump(tester, fake, const VerifyEmailScreen());

      expect(find.text(AppTexts.verifyMailNotSent), findsOneWidget);
    });
  });

  group('Aksesibilitas', () {
    testWidgets('Masuk: teks 200%, galat tampil, target 48dp, berlabel', (
      tester,
    ) async {
      final _FakeSession fake = _FakeSession(const SignedOut());
      await _pump(tester, fake, const SignInScreen());
      useNarrowScreenWithLargeText(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('sign_in_button')));
      await tester.pumpAndSettle();

      expect(find.text(AppTexts.errorEmailRequired), findsOneWidget);
      await expectAccessibleTargets(tester);
    });

    testWidgets('Daftar: teks 200%, galat tampil, target 48dp, berlabel', (
      tester,
    ) async {
      final _FakeSession fake = _FakeSession(const SignedOut());
      await _pump(tester, fake, const SignUpScreen());
      useNarrowScreenWithLargeText(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('sign_up_button')));
      await tester.pumpAndSettle();

      await expectAccessibleTargets(tester);
    });
  });
}
