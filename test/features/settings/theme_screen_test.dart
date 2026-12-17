import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_colors.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/settings/ui/theme_screen.dart';

import '../../a11y/a11y_helpers.dart';

Widget _app() => MaterialApp(
  theme: RbTheme.light(),
  home: const ThemeScreen(),
);

Color _previewButtonColor(WidgetTester tester) {
  final FilledButton button = tester.widget<FilledButton>(
    find.byKey(const Key('theme_preview_button')),
  );
  return button.style!.backgroundColor!.resolve(<WidgetState>{})!;
}

void main() {
  testWidgets('menampilkan pratinjau dan enam pilihan, Lavender terpilih', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());

    expect(find.text(AppTexts.themeTitle), findsOneWidget);
    expect(find.text(AppTexts.themePreview), findsOneWidget);
    expect(find.text(AppTexts.themePreviewTask), findsOneWidget);
    for (final String name in <String>[
      AppTexts.themeLavender,
      AppTexts.themePurple,
      AppTexts.themeRose,
      AppTexts.themeMint,
      AppTexts.themeSky,
      AppTexts.themePeach,
    ]) {
      expect(find.text(name), findsOneWidget, reason: name);
    }
    expect(_previewButtonColor(tester), RbThemeSwatch.lavender.primary);
  });

  testWidgets('memilih tema mengubah pratinjau, bukan aplikasi', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());

    await tester.tap(find.byKey(const Key('theme_option_mint')));
    await tester.pump();

    expect(_previewButtonColor(tester), RbThemeSwatch.mint.primary);
  });

  testWidgets('Terapkan tema memberi kabar segera hadir', (tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());

    await tester.tap(find.byKey(const Key('theme_apply')));
    await tester.pump();

    expect(find.text(AppTexts.settingsSoon), findsOneWidget);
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
