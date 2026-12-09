import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/crisis/data/contact_launcher.dart';
import 'package:relaxplan/features/crisis/data/crisis_contact.dart';
import 'package:relaxplan/features/crisis/data/crisis_contact_list.dart';
import 'package:relaxplan/features/crisis/state/crisis_providers.dart';
import 'package:relaxplan/features/crisis/ui/crisis_contacts_screen.dart';

class _Launcher implements ContactLauncher {
  _Launcher({this.ok = true});

  final bool ok;
  final List<String> calls = <String>[];

  @override
  Future<bool> dial(String telUri) async {
    calls.add(telUri);
    return ok;
  }

  @override
  Future<bool> openWeb(String url) async {
    calls.add(url);
    return ok;
  }
}

const CrisisContact _contact = CrisisContact(
  name: 'Layanan Uji',
  phone: '119 ext 8',
  url: 'https://example.test',
  note: 'Gratis.',
);

Widget _app(
  _Launcher launcher, {
  CrisisContact contact = _contact,
  bool fail = false,
}) {
  return ProviderScope(
    // Tanpa percobaan ulang agar keadaan galat langsung tampil.
    retry: (retryCount, error) => null,
    overrides: [
      crisisContactsProvider.overrideWith((ref) async {
        if (fail) {
          throw StateError('uji');
        }
        return CrisisContactList(
          version: 'v1',
          contacts: <CrisisContact>[contact],
        );
      }),
      crisisContactsRefreshProvider.overrideWithValue(() async {}),
      contactLauncherProvider.overrideWithValue(launcher),
    ],
    child: MaterialApp(
      theme: RbTheme.light(),
      home: const CrisisContactsScreen(),
    ),
  );
}

void main() {
  testWidgets('menampilkan kontak dan catatan gaya hidup', (tester) async {
    await tester.pumpWidget(_app(_Launcher()));
    await tester.pumpAndSettle();

    expect(find.text('Layanan Uji'), findsOneWidget);
    expect(find.text('119 ext 8'), findsOneWidget);
    expect(find.text(AppTexts.crisisExtensionHint('8')), findsOneWidget);
    expect(find.text(AppTexts.lifestyleNote), findsOneWidget);
    expect(find.text(AppTexts.crisisDummyLabel), findsNothing);
  });

  testWidgets('Telepon dan Buka situs memanggil pembuka', (tester) async {
    final _Launcher launcher = _Launcher();
    await tester.pumpWidget(_app(launcher));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppTexts.crisisCall));
    await tester.tap(find.text(AppTexts.crisisOpenWeb));
    await tester.pumpAndSettle();

    expect(launcher.calls, <String>['tel:119,8', 'https://example.test']);
  });

  testWidgets('gagal membuka telepon memberi petunjuk manual', (tester) async {
    await tester.pumpWidget(_app(_Launcher(ok: false)));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppTexts.crisisCall));
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.crisisCallFailed('119 ext 8')), findsOneWidget);
  });

  testWidgets('kontak dummy diberi label', (tester) async {
    await tester.pumpWidget(
      _app(
        _Launcher(),
        contact: const CrisisContact(name: 'Contoh', dummy: true),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.crisisDummyLabel), findsOneWidget);
    expect(find.text(AppTexts.crisisCall), findsNothing);
  });

  testWidgets('gagal memuat menampilkan Coba lagi', (tester) async {
    await tester.pumpWidget(_app(_Launcher(), fail: true));
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.crisisLoadFailed), findsOneWidget);
    expect(find.text(AppTexts.retry), findsOneWidget);
  });
}
