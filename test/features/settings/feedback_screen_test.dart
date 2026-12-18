import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/settings/ui/feedback_screen.dart';

Future<void> _open(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(theme: RbTheme.light(), home: const FeedbackScreen()),
  );
}

void main() {
  testWidgets('kirim kosong: pesan di kolom, belum ada kabar', (tester) async {
    await _open(tester);
    await tester.tap(find.byKey(const Key('feedback_send')));
    await tester.pump();

    expect(find.text(AppTexts.feedbackEmpty), findsOneWidget);
    expect(find.text(AppTexts.settingsSoon), findsNothing);
  });

  testWidgets('isian valid: penghitung bertambah, lalu kabar ramah', (
    tester,
  ) async {
    await _open(tester);
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('feedback_message')),
        matching: find.byType(TextField),
      ),
      'Tambah mode gelap',
    );
    await tester.pump();
    expect(find.text('17/500'), findsOneWidget);

    await tester.tap(find.byKey(const Key('feedback_kind_issue')));
    await tester.tap(find.byKey(const Key('feedback_send')));
    await tester.pump();
    expect(find.text(AppTexts.settingsSoon), findsOneWidget);
  });
}
