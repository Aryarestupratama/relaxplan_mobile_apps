import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/tasks/ui/task_checkbox.dart';

Widget _app({required bool checked, bool reduced = false}) {
  return MaterialApp(
    theme: RbTheme.light(),
    builder: (BuildContext context, Widget? app) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
      child: app!,
    ),
    home: Scaffold(
      body: Center(
        child: TaskCheckbox(
          checked: checked,
          label: 'Tandai',
          onChanged: () {},
        ),
      ),
    ),
  );
}

double _scale(WidgetTester tester) => tester
    .widget<ScaleTransition>(
      find.descendant(
        of: find.byType(TaskCheckbox),
        matching: find.byType(ScaleTransition),
      ),
    )
    .scale
    .value;

void main() {
  testWidgets('berubah ke selesai: membesar sebentar lalu kembali', (
    tester,
  ) async {
    await tester.pumpWidget(_app(checked: false));
    expect(_scale(tester), 1);

    await tester.pumpWidget(_app(checked: true));
    await tester.pump(const Duration(milliseconds: 80));
    expect(_scale(tester), greaterThan(1));

    await tester.pumpAndSettle();
    expect(_scale(tester), 1);
  });

  testWidgets('sudah selesai sejak tampil: tanpa gerak', (tester) async {
    await tester.pumpWidget(_app(checked: true));
    expect(_scale(tester), 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('pengurangan gerak: tanpa pop', (tester) async {
    await tester.pumpWidget(_app(checked: false, reduced: true));
    await tester.pumpWidget(_app(checked: true, reduced: true));
    await tester.pump(const Duration(milliseconds: 80));
    expect(_scale(tester), 1);
  });
}
