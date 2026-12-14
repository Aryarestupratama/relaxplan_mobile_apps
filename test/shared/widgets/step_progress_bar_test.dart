import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/theme/rb_colors.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/shared/widgets/step_progress_bar.dart';

Widget _wrap(int step) => MaterialApp(
  theme: RbTheme.light(),
  home: Scaffold(body: StepProgressBar(step: step, count: 3)),
);

Color _segmentColor(WidgetTester tester, int index) {
  final Container box = tester.widget<Container>(
    find.byKey(Key('step_segment_$index')),
  );
  return (box.decoration! as BoxDecoration).color!;
}

void main() {
  testWidgets('segmen sampai langkah aktif berwarna primary', (tester) async {
    await tester.pumpWidget(_wrap(2));
    const RbColors colors = RbColors.light;

    expect(_segmentColor(tester, 1), colors.primary);
    expect(_segmentColor(tester, 2), colors.primary);
    expect(_segmentColor(tester, 3), colors.border);
  });

  testWidgets('pembaca layar mendengar langkah, bukan segmennya', (
    tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(_wrap(1));

    expect(find.bySemanticsLabel('Langkah 1 dari 3'), findsOneWidget);
    handle.dispose();
  });
}
