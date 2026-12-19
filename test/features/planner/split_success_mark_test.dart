import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/core/theme/rb_theme_id.dart';
import 'package:relaxplan/features/planner/ui/split_success_mark.dart';
import 'package:relaxplan/shared/widgets/drawn_check.dart';

Widget _wrap({bool reduced = false}) {
  return MaterialApp(
    theme: RbTheme.light(id: RbThemeId.lavender),
    builder: (BuildContext context, Widget? app) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
      child: app!,
    ),
    home: const Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: EdgeInsets.all(60),
          child: SplitSuccessMark(),
        ),
      ),
    ),
  );
}

double _scale(WidgetTester tester) => tester
    .widget<ScaleTransition>(
      find.descendant(
        of: find.byType(SplitSuccessMark),
        matching: find.byType(ScaleTransition),
      ),
    )
    .scale
    .value;

double _dotOpacity(WidgetTester tester, int i) => tester
    .widget<Opacity>(
      find.ancestor(
        of: find.byKey(Key('split_success_dot_$i')),
        matching: find.byType(Opacity),
      ),
    )
    .opacity;

void main() {
  testWidgets('lingkaran 72 dp membesar 0,8 ke 1,0, centang menyusul', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap());
    expect(_scale(tester), closeTo(0.8, 0.001));
    expect(
      tester.getSize(find.byType(SplitSuccessMark)),
      const Size.square(72),
    );

    await tester.pump(const Duration(milliseconds: 100));
    expect(_scale(tester), greaterThan(0.8));

    await tester.pump(const Duration(milliseconds: 700));
    expect(_scale(tester), closeTo(1, 0.001));
    expect(find.byType(DrawnCheck), findsOneWidget);
  });

  testWidgets('enam titik menyebar lalu memudar habis', (tester) async {
    await tester.pumpWidget(_wrap());
    await tester.pump();
    for (int i = 0; i < SplitSuccessMark.dotCount; i++) {
      expect(find.byKey(Key('split_success_dot_$i')), findsOneWidget);
    }
    expect(
      find.byKey(const Key('split_success_dot_${SplitSuccessMark.dotCount}')),
      findsNothing,
    );

    await tester.pump(const Duration(milliseconds: 500));
    final double mid = _dotOpacity(tester, 0);
    expect(mid, inExclusiveRange(0, 1));

    await tester.pump(const Duration(milliseconds: 600));
    expect(_dotOpacity(tester, 0), closeTo(0, 0.001));
  });

  testWidgets('pengurangan gerak: lingkaran utuh, tanpa titik', (tester) async {
    await tester.pumpWidget(_wrap(reduced: true));
    expect(_scale(tester), 1);
    expect(find.byKey(const Key('split_success_dot_0')), findsNothing);
    expect(find.byType(DrawnCheck), findsOneWidget);
  });
}
