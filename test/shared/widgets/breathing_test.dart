import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/shared/widgets/breathing.dart';

Widget _host({bool reduced = false, bool enabled = true}) {
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reduced),
      child: Breathing(
        enabled: enabled,
        child: const SizedBox(key: Key('dial'), width: 10, height: 10),
      ),
    ),
  );
}

double _scale(WidgetTester tester) {
  final ScaleTransition t = tester.widget<ScaleTransition>(
    find.descendant(
      of: find.byType(Breathing),
      matching: find.byType(ScaleTransition),
    ),
  );
  return t.scale.value;
}

void main() {
  testWidgets('membesar sedikit lalu kembali (satu napas 4 dtk)', (
    tester,
  ) async {
    await tester.pumpWidget(_host());
    expect(_scale(tester), 1.0);

    await tester.pump(const Duration(seconds: 2));
    expect(_scale(tester), closeTo(1.025, 0.001));

    await tester.pump(const Duration(seconds: 2));
    expect(_scale(tester), closeTo(1.0, 0.001));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('enabled false diam di ukuran asli', (tester) async {
    await tester.pumpWidget(_host(enabled: false));
    await tester.pump(const Duration(seconds: 2));
    expect(_scale(tester), 1.0);
  });

  testWidgets('pengurangan gerak: diam di ukuran asli', (tester) async {
    await tester.pumpWidget(_host(reduced: true));
    await tester.pump(const Duration(seconds: 2));
    expect(_scale(tester), 1.0);
  });
}
