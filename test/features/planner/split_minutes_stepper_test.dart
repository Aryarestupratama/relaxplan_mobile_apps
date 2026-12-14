import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/planner/ui/split_minutes_stepper.dart';

import '../../a11y/a11y_helpers.dart';

Widget _wrap(int minutes, ValueChanged<int> onChanged) => MaterialApp(
  theme: RbTheme.light(),
  home: Scaffold(
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: SplitMinutesStepper(minutes: minutes, onChanged: onChanged),
    ),
  ),
);

void main() {
  testWidgets('menampilkan nilai dan keterangan', (tester) async {
    await tester.pumpWidget(_wrap(120, (_) {}));

    expect(find.text('2 jam'), findsOneWidget);
    expect(find.text(AppTexts.splitMinutesLabel), findsOneWidget);
    expect(find.text(AppTexts.splitMinutesHint), findsOneWidget);
  });

  testWidgets('tombol tambah dan kurang melangkah sesuai konstanta', (
    tester,
  ) async {
    final List<int> changes = <int>[];
    await tester.pumpWidget(_wrap(60, changes.add));

    await tester.tap(find.byKey(const Key('split_minutes_increase')));
    await tester.tap(find.byKey(const Key('split_minutes_decrease')));

    expect(changes, <int>[
      60 + AppConstants.splitMinutesStep,
      60 - AppConstants.splitMinutesStep,
    ]);
  });

  testWidgets(
    'di batas bawah tombol kurang mati, di batas atas tombol tambah',
    (tester) async {
      final List<int> changes = <int>[];
      await tester.pumpWidget(_wrap(AppConstants.splitMinutesMin, changes.add));
      await tester.tap(find.byKey(const Key('split_minutes_decrease')));
      expect(changes, isEmpty);
      expect(
        tester
            .widget<IconButton>(find.byKey(const Key('split_minutes_decrease')))
            .onPressed,
        isNull,
      );

      await tester.pumpWidget(_wrap(AppConstants.splitMinutesMax, changes.add));
      await tester.tap(find.byKey(const Key('split_minutes_increase')));
      expect(changes, isEmpty);
      expect(
        tester
            .widget<IconButton>(find.byKey(const Key('split_minutes_increase')))
            .onPressed,
        isNull,
      );
    },
  );

  testWidgets('teks 200%: nilai panjang tidak meluap, target 48dp', (
    tester,
  ) async {
    useNarrowScreenWithLargeText(tester);
    await tester.pumpWidget(_wrap(75, (_) {}));

    expect(find.text('1 jam 15 mnt'), findsOneWidget);
    await expectAccessibleTargets(tester);
  });
}
