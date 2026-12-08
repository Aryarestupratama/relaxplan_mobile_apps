import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/error/api_error_kind.dart';
import 'package:relaxplan/core/error/api_exception.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/auth/data/session_profile.dart';
import 'package:relaxplan/features/auth/state/session_controller.dart';
import 'package:relaxplan/features/auth/state/session_state.dart';
import 'package:relaxplan/features/auth/ui/account_menu_button.dart';
import 'package:relaxplan/features/auth/ui/delete_account_screen.dart';

const SessionProfile _profile = SessionProfile(
  name: 'Dewi',
  email: 'dewi@example.test',
  emailVerified: true,
);

/// Pengganti [SessionController] yang mencatat penghapusan tanpa jaringan.
class _FakeSession extends SessionController {
  ApiException? result;
  final List<String> passwords = <String>[];

  @override
  SessionState build() => const SignedIn(_profile);

  @override
  Future<ApiException?> deleteAccount({required String password}) async {
    passwords.add(password);
    return result;
  }
}

Future<void> _pump(WidgetTester tester, _FakeSession fake) async {
  tester.view.physicalSize = const Size(800, 2400);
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
        home: const DeleteAccountScreen(),
      ),
    ),
  );
  await tester.pump();
}

Finder get _button => find.byKey(const Key('delete_account_button'));

bool _enabled(WidgetTester tester) =>
    tester.widget<FilledButton>(_button).onPressed != null;

Future<void> _fill(
  WidgetTester tester, {
  String? confirm,
  String? password,
}) async {
  if (confirm != null) {
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('delete_confirm_field')),
        matching: find.byType(TextField),
      ),
      confirm,
    );
  }
  if (password != null) {
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('delete_password_field')),
        matching: find.byType(TextField),
      ),
      password,
    );
  }
  await tester.pump();
}

void main() {
  group('Hapus akun', () {
    testWidgets('menampilkan peringatan yang menyebut produk lain', (
      tester,
    ) async {
      await _pump(tester, _FakeSession());

      expect(find.text(AppTexts.deleteAccountTitle), findsOneWidget);
      expect(find.text(AppTexts.deleteAccountBody), findsOneWidget);
      expect(find.text(AppTexts.deleteAccountOnline), findsOneWidget);
    });

    testWidgets('tombol nonaktif sampai kata hapus dan sandi terisi', (
      tester,
    ) async {
      final _FakeSession fake = _FakeSession();
      await _pump(tester, fake);
      expect(_enabled(tester), isFalse);

      await _fill(tester, confirm: 'hapus');
      expect(_enabled(tester), isFalse);

      await _fill(tester, password: 'rahasia123');
      expect(_enabled(tester), isTrue);

      await _fill(tester, confirm: 'hapu');
      expect(_enabled(tester), isFalse);
      expect(fake.passwords, isEmpty);
    });

    testWidgets('berhasil: memanggil hapus akun dengan sandi yang diketik', (
      tester,
    ) async {
      final _FakeSession fake = _FakeSession();
      await _pump(tester, fake);

      await _fill(tester, confirm: 'Hapus', password: 'rahasia123');
      await tester.tap(_button);
      await tester.pump();
      await tester.pump();

      expect(fake.passwords, <String>['rahasia123']);
    });

    testWidgets('sandi salah (422) tampil di bawah kolom sandi', (
      tester,
    ) async {
      final _FakeSession fake = _FakeSession()
        ..result = const ApiException(
          kind: ApiErrorKind.validation,
          message: AppTexts.errorValidation,
          statusCode: 422,
          fieldErrors: <String, List<String>>{
            'password': <String>['Kata sandi tidak cocok.'],
          },
        );
      await _pump(tester, fake);

      await _fill(tester, confirm: 'hapus', password: 'salah');
      await tester.tap(_button);
      await tester.pump();
      await tester.pump();

      expect(find.text('Kata sandi tidak cocok.'), findsOneWidget);
      expect(find.text(AppTexts.errorValidation), findsNothing);
      // Bisa mencoba lagi.
      expect(_enabled(tester), isTrue);
    });

    testWidgets('admin terakhir (422 kolom account) tampil sebagai kartu', (
      tester,
    ) async {
      final _FakeSession fake = _FakeSession()
        ..result = const ApiException(
          kind: ApiErrorKind.validation,
          message: AppTexts.errorValidation,
          statusCode: 422,
          fieldErrors: <String, List<String>>{
            'account': <String>['Kamu satu-satunya admin.'],
          },
        );
      await _pump(tester, fake);

      await _fill(tester, confirm: 'hapus', password: 'x');
      await tester.tap(_button);
      await tester.pump();
      await tester.pump();

      expect(find.text('Kamu satu-satunya admin.'), findsOneWidget);
    });

    testWidgets('offline: pesan ramah tampil dan isian tetap', (tester) async {
      final _FakeSession fake = _FakeSession()
        ..result = const ApiException(
          kind: ApiErrorKind.offline,
          message: AppTexts.errorOffline,
        );
      await _pump(tester, fake);

      await _fill(tester, confirm: 'hapus', password: 'rahasia123');
      await tester.tap(_button);
      await tester.pump();
      await tester.pump();

      expect(find.text(AppTexts.errorOffline), findsOneWidget);
      expect(_enabled(tester), isTrue);
    });
  });

  group('Menu akun', () {
    testWidgets('berisi empat pilihan dan membuka Hapus akun', (tester) async {
      final GoRouter router = GoRouter(
        routes: <RouteBase>[
          GoRoute(
            path: '/',
            builder: (context, state) => Scaffold(
              appBar: AppBar(actions: const <Widget>[AccountMenuButton()]),
            ),
          ),
          GoRoute(
            path: AppRoutes.deleteAccount,
            builder: (context, state) => const Text('layar hapus akun'),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sessionControllerProvider.overrideWith(_FakeSession.new)],
          child: MaterialApp.router(
            theme: RbTheme.light(),
            routerConfig: router,
            locale: const Locale('id'),
            supportedLocales: const <Locale>[Locale('id')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.byKey(const Key('account_menu_button')));
      await tester.pumpAndSettle();

      expect(find.text(AppTexts.termsLink), findsOneWidget);
      expect(find.text(AppTexts.privacyLink), findsOneWidget);
      expect(find.text(AppTexts.signOutAction), findsOneWidget);
      expect(find.text(AppTexts.deleteAccountAction), findsOneWidget);

      await tester.tap(find.text(AppTexts.deleteAccountAction));
      await tester.pumpAndSettle();

      expect(find.text('layar hapus akun'), findsOneWidget);
    });
  });
}
