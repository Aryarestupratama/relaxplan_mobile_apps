import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/auth/data/session_profile.dart';
import 'package:relaxplan/features/auth/state/session_controller.dart';
import 'package:relaxplan/features/auth/state/session_state.dart';
import 'package:relaxplan/features/settings/ui/edit_profile_screen.dart';

import '../../a11y/a11y_helpers.dart';

const SessionProfile _profile = SessionProfile(
  name: 'Dinda Pratiwi',
  email: 'dinda@kampus.ac.id',
  emailVerified: true,
);

class _FakeSession extends SessionController {
  @override
  SessionState build() => const SignedIn(_profile);
}

Widget _app() => ProviderScope(
  overrides: [sessionControllerProvider.overrideWith(_FakeSession.new)],
  child: MaterialApp(
    theme: RbTheme.light(),
    home: const EditProfileScreen(),
  ),
);

void _tallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('menampilkan kolom mockup 39 dengan data akun', (tester) async {
    _tallScreen(tester);
    await tester.pumpWidget(_app());

    expect(find.text(AppTexts.settingsEditProfile), findsOneWidget);
    expect(find.text('D'), findsOneWidget);
    expect(find.text(AppTexts.profileChangePhoto), findsOneWidget);
    expect(find.text(AppTexts.nameLabel), findsOneWidget);
    expect(find.text(AppTexts.profileFullName), findsOneWidget);
    expect(find.text('Dinda Pratiwi'), findsOneWidget);
    expect(find.text(AppTexts.profileEmail), findsOneWidget);
    expect(find.text('dinda@kampus.ac.id'), findsOneWidget);
    expect(find.text(AppTexts.profileEmailNote), findsOneWidget);
    expect(find.text(AppTexts.profileCampus), findsOneWidget);
    expect(find.text(AppTexts.profileMajor), findsOneWidget);
    expect(find.text(AppTexts.profileChangePassword), findsOneWidget);
    expect(find.text(AppTexts.profileSave), findsOneWidget);
  });

  testWidgets('email hanya baca: tidak ada isian untuk email', (tester) async {
    _tallScreen(tester);
    await tester.pumpWidget(_app());

    // Nama panggilan, nama lengkap, kampus, jurusan.
    expect(find.byType(TextField), findsNWidgets(4));
    expect(find.byKey(const Key('profile_email')), findsOneWidget);
  });

  testWidgets('Simpan, Ganti foto, dan Ubah kata sandi memberi kabar ramah', (
    tester,
  ) async {
    _tallScreen(tester);
    await tester.pumpWidget(_app());

    final List<Finder> targets = <Finder>[
      find.byKey(const Key('profile_save')),
      find.byKey(const Key('profile_change_photo')),
      find.text(AppTexts.profileChangePassword),
    ];
    for (final Finder target in targets) {
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pump();
      expect(find.text(AppTexts.settingsSoon), findsOneWidget);
      ScaffoldMessenger.of(
        tester.element(find.byType(Scaffold).first),
      ).hideCurrentSnackBar();
      await tester.pumpAndSettle();
    }
  });

  testWidgets(
    'aksesibilitas: teks 200%, tanpa overflow, target 48dp, berlabel',
    (tester) async {
      useNarrowScreenWithLargeText(tester);
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();

      await expectAccessibleTargets(tester);
    },
  );
}
