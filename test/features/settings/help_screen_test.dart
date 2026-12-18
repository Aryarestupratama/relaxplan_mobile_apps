import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/settings/ui/help_screen.dart';

void main() {
  testWidgets('pertanyaan pertama terbuka, bisa dibuka dan ditutup', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: RbTheme.light(), home: const HelpScreen()),
    );

    expect(find.text(AppTexts.faqAiA), findsOneWidget);
    expect(find.text(AppTexts.faqThemeA), findsNothing);

    await tester.tap(find.byKey(const Key('faq_2')));
    await tester.pump();
    expect(find.text(AppTexts.faqThemeA), findsOneWidget);

    await tester.tap(find.byKey(const Key('faq_2')));
    await tester.pump();
    expect(find.text(AppTexts.faqThemeA), findsNothing);
  });

  testWidgets('jalur menghubungi memberi kabar ramah', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: RbTheme.light(), home: const HelpScreen()),
    );

    await tester.tap(find.byKey(const Key('help_feedback')));
    await tester.pump();
    expect(find.text(AppTexts.settingsSoon), findsOneWidget);
  });
}
