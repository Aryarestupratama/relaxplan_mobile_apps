import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/settings/ui/change_password_screen.dart';

Widget _app() => MaterialApp(
  theme: RbTheme.light(),
  home: const ChangePasswordScreen(),
);

Future<void> _type(WidgetTester tester, String key, String value) async {
  await tester.enterText(
    find.descendant(
      of: find.byKey(Key(key)),
      matching: find.byType(TextField),
    ),
    value,
  );
}

void main() {
  setUp(() {});

  testWidgets('sandi baru tidak sama: pesan ramah di kolom ulang', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());

    await _type(tester, 'password_current', 'lama12345');
    await _type(tester, 'password_new', 'baru12345');
    await _type(tester, 'password_repeat', 'beda12345');
    await tester.tap(find.byKey(const Key('password_save')));
    await tester.pump();

    expect(find.text(AppTexts.changePasswordMismatch), findsOneWidget);
    expect(find.text(AppTexts.settingsSoon), findsNothing);
  });

  testWidgets('isian valid: belum dikirim, memberi kabar ramah', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());

    await _type(tester, 'password_current', 'lama12345');
    await _type(tester, 'password_new', 'baru12345');
    await _type(tester, 'password_repeat', 'baru12345');
    await tester.tap(find.byKey(const Key('password_save')));
    await tester.pump();

    expect(find.text(AppTexts.settingsSoon), findsOneWidget);
  });
}
