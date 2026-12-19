import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/core/theme/rb_theme_id.dart';
import 'package:relaxplan/features/planner/ui/split_loading_view.dart';
import 'package:relaxplan/shared/widgets/drawn_check.dart';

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
        onCancel: onCancel ?? () {},
        ready: ready,
        onFinished: onFinished,
      ),
    ),
  );
}

double _blockWidth(WidgetTester tester, int i) =>
    tester.getSize(find.byKey(Key('split_block_$i'))).width;

bool _cancelVisible(WidgetTester tester) => tester
    .widget<Visibility>(find.byKey(const Key('split_loading_cancel_gate')))
    .visible;

double _skeletonOpacity(WidgetTester tester, int row) {
  return tester
      .widget<Opacity>(
        find
            .ancestor(
              of: find.byKey(Key('split_skeleton_$row')),
              matching: find.byType(Opacity),
            )
            .first,
      )
      .opacity;
}

void main() {
  testWidgets('blok tumbuh bergantian lalu mencapai lebar akhir', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap());
    expect(_blockWidth(tester, 0), 0);

    await tester.pump(const Duration(milliseconds: 100));
    expect(_blockWidth(tester, 0), greaterThan(0));
    // Blok keempat baru mulai pada 450 ms.
    expect(_blockWidth(tester, 3), 0);

    await tester.pump(const Duration(seconds: 2));
    expect(
      _blockWidth(tester, 1) / _blockWidth(tester, 0),
      closeTo(0.8 / 0.55, 0.01),
    );
    expect(
      _blockWidth(tester, 2) / _blockWidth(tester, 3),
      closeTo(0.4 / 0.65, 0.01),
    );
  });

  testWidgets('langkah berganti tiap 2,5 detik; "Sebentar lagi ya" di 10 dtk', (
    tester,
  ) async {
    const List<String> steps = AppTexts.splitLoadingSteps;
    await tester.pumpWidget(_wrap());
    expect(find.text(steps[0]), findsOneWidget);
    expect(find.byKey(const Key('split_loading_patience')), findsNothing);

    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(steps[1]), findsOneWidget);
    expect(find.text(steps[0]), findsNothing);

    await tester.pump(const Duration(milliseconds: 7500));
    await tester.pump(const Duration(milliseconds: 400));
    // Berhenti di langkah terakhir; tidak berputar kembali.
    expect(find.text(steps[3]), findsOneWidget);
    expect(find.text(AppTexts.splitLoadingPatience), findsOneWidget);
  });

  testWidgets('pengurangan gerak: blok langsung utuh, teks tetap berganti', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(reduced: true));
    expect(
      _blockWidth(tester, 1) / _blockWidth(tester, 0),
      closeTo(0.8 / 0.55, 0.01),
    );
    expect(_skeletonOpacity(tester, 1), 1);

    await tester.pump(const Duration(milliseconds: 2500));
    expect(find.text(AppTexts.splitLoadingSteps[1]), findsOneWidget);
  });

  testWidgets('kerangka berdenyut 0,6 sampai 1,0 dengan fase berbeda', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap());
    await tester.pump(const Duration(milliseconds: 500));

    final List<double> opacities = <double>[
      for (int i = 1; i <= SplitLoadingView.skeletonRows; i++)
        _skeletonOpacity(tester, i),
    ];
    for (final double o in opacities) {
      expect(o, inInclusiveRange(0.6, 1.0));
    }
    expect(opacities.toSet(), hasLength(opacities.length));
  });

  testWidgets('usulan tiba: blok merapat, centang, lalu onFinished', (
    tester,
  ) async {
    int finished = 0;
    await tester.pumpWidget(_wrap());
    await tester.pump(const Duration(seconds: 2));
    expect(_cancelVisible(tester), isTrue);

    await tester.pumpWidget(_wrap(ready: true, onFinished: () => finished++));
    await tester.pump();
    expect(find.byType(DrawnCheck), findsOneWidget);
    // "Batal" tidak berlaku lagi setelah usulan tiba (disembunyikan,
    // ruangnya tetap).
    expect(_cancelVisible(tester), isFalse);

    await tester.pump(const Duration(milliseconds: 450));
    expect(_blockWidth(tester, 0), closeTo(_blockWidth(tester, 1), 0.01));
    expect(_blockWidth(tester, 2), closeTo(_blockWidth(tester, 3), 0.01));
    expect(finished, 0);

    await tester.pump(const Duration(milliseconds: 450));
    expect(finished, 1);
  });

  testWidgets('Batal memanggil onCancel', (tester) async {
    int cancelled = 0;
    await tester.pumpWidget(_wrap(onCancel: () => cancelled++));
    await tester.tap(find.byKey(const Key('split_loading_cancel')));
    expect(cancelled, 1);
  });
}
