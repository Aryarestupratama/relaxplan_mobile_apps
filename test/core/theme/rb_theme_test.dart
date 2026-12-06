import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/theme/rb_colors.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';

void main() {
  testWidgets('RbTheme menyediakan token lewat context', (tester) async {
    late RbColors colors;
    late double sectionGap;
    late double bodySize;

    await tester.pumpWidget(
      MaterialApp(
        theme: RbTheme.light(),
        home: Builder(
          builder: (context) {
            colors = context.rbColors;
            sectionGap = context.rbSpace.sectionGap;
            bodySize = context.rbText.body.fontSize ?? 0;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(colors.primary, const Color(0xFF0A2244));
    expect(sectionGap, 24);
    expect(bodySize, 16);
  });

  test('categoryBackground memetakan kunci dan menolak kunci tak dikenal', () {
    const RbColors c = RbColors.light;
    expect(c.categoryBackground('sky'), c.softSky);
    expect(c.categoryBackground('tidak-ada'), c.softLavender);
  });
}
