import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/auth/ui/sign_out_dialog.dart';

void main() {
  testWidgets('menampilkan judul dan isi, Batal menutup tanpa keluar', (
    tester,
  ) async {
    bool? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: RbTheme.light(),
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: TextButton(
              key: const Key('open'),
              onPressed: () async {
                result = await SignOutDialog.show(context, unsynced: false);
              },
              child: const Text('buka'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open')));
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.signOutTitle), findsOneWidget);
    expect(find.text(AppTexts.signOutBody), findsOneWidget);
    await tester.tap(find.byKey(const Key('signout_cancel')));
    await tester.pumpAndSettle();
    expect(result, isFalse);
  });

  testWidgets('Keluar mengembalikan true', (tester) async {
    bool? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: RbTheme.light(),
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: TextButton(
              key: const Key('open'),
              onPressed: () async {
                result = await SignOutDialog.show(context, unsynced: true);
              },
              child: const Text('buka'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open')));
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.signOutUnsyncedBody), findsOneWidget);
    await tester.tap(find.byKey(const Key('signout_confirm')));
    await tester.pumpAndSettle();
    expect(result, isTrue);
  });
}
