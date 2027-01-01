import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/core/theme/rb_theme_id.dart';
import 'package:relaxplan/features/planner/ui/split_loading_view.dart';

Widget _wrap({
  bool ready = false,
  bool reduced = false,
  VoidCallback? onCancel,
  VoidCallback? onFinished,
}) {
  return MaterialApp(
    theme: RbTheme.light(id: RbThemeId.lavender),
    builder: (BuildContext context, Widget? app) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
      child: app!,
    ),
    home: Scaffold(
      body: SplitLoadingView(
        title: 'Laporan',
        onCancel: onCancel ?? () {},
        ready: ready,
        onFinished: onFinished,
      ),
    ),
  );
}

bool _cancelVisible(WidgetTester tester) => tester
    .widget<Visibility>(find.byKey(const Key('split_loading_cancel_gate')))
    .visible;

double _partsOpacity(WidgetTester tester) => tester
    .widget<FadeTransition>(
      find
          .ancestor(
            of: find.byKey(const Key('split_part_0')),
            matching: find.byType(FadeTransition),
          )
          .first,
    )
    .opacity
    .value;

void main() {
  testWidgets('ilustrasi: nama tugas dan tiga bagian', (tester) async {
    await tester.pumpWidget(_wrap());

    expect(find.text('Laporan'), findsOneWidget);
    for (int i = 0; i < 3; i++) {
      expect(find.byKey(Key('split_part_$i')), findsOneWidget);
    }
  });

  testWidgets('langkah berganti tiap 2,5 detik; "Sebentar lagi ya" di 10 dtk', (
    tester,
  ) async {
    const List<String> steps = AppTexts.splitLoadingSteps;
    await tester.pumpWidget(_wrap());
    expect(find.text(steps[0]), findsOneWidget);
    expect(find.byKey(const Key('split_loading_patience')), findsNothing);

    await tester.pump(const Duration(milliseconds: 2500));
    expect(find.text(steps[1]), findsOneWidget);
    expect(find.text(steps[0]), findsNothing);

    await tester.pump(const Duration(milliseconds: 7500));
    await tester.pump(const Duration(milliseconds: 2500));
    expect(find.text(steps[3]), findsOneWidget);
    expect(find.text(AppTexts.splitLoadingPatience), findsOneWidget);
  });

  testWidgets('bagian berdenyut; diam saat pengurangan gerak', (tester) async {
    await tester.pumpWidget(_wrap());
    await tester.pump(const Duration(milliseconds: 100));
    final double before = _partsOpacity(tester);
    await tester.pump(const Duration(milliseconds: 300));
    expect(_partsOpacity(tester), isNot(closeTo(before, 0.01)));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(_wrap(reduced: true));
    await tester.pump(const Duration(milliseconds: 300));
    expect(_partsOpacity(tester), 1);
  });

  testWidgets('usulan tiba: Batal hilang lalu onFinished', (tester) async {
    int finished = 0;
    await tester.pumpWidget(_wrap());
    await tester.pump(const Duration(seconds: 2));
    expect(_cancelVisible(tester), isTrue);

    await tester.pumpWidget(_wrap(ready: true, onFinished: () => finished++));
    await tester.pump();
    expect(_cancelVisible(tester), isFalse);
    expect(finished, 0);

    await tester.pump(const Duration(milliseconds: 900));
    expect(finished, 1);
  });

  testWidgets('Batal memanggil onCancel', (tester) async {
    int cancelled = 0;
    await tester.pumpWidget(_wrap(onCancel: () => cancelled++));
    await tester.tap(find.byKey(const Key('split_loading_cancel')));
    expect(cancelled, 1);
  });
}
