import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/settings/ui/priority_method_screen.dart';

void main() {
  testWidgets('Eisenhower belum tersimpan: simpan memberi kabar ramah', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: RbTheme.light(),
        home: const PriorityMethodScreen(),
      ),
    );

    expect(find.text(AppTexts.priorityMethodTitle), findsOneWidget);
    await tester.tap(find.byKey(const Key('priority_method_matrix')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('priority_method_save')));
    await tester.pump();

    expect(find.text(AppTexts.settingsSoon), findsOneWidget);
  });
}
