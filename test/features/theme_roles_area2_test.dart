import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/theme/rb_colors.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/core/theme/rb_theme_id.dart';
import 'package:relaxplan/features/planner/ui/split_status_icon.dart';
import 'package:relaxplan/features/tasks/ui/task_form_chip.dart';

Widget _wrap(RbThemeId id, Widget child) {
  return MaterialApp(
    theme: RbTheme.light(id: id),
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  for (final RbThemeId id in <RbThemeId>[
    RbThemeId.lavender,
    RbThemeId.mawar,
    RbThemeId.mint,
  ]) {
    final RbColors c = RbColors.of(id);

    group('peran soft mengikuti tema ${id.id} (Tugas, Bagi dengan AI)', () {
      testWidgets('TaskFormChip terpilih', (tester) async {
        await tester.pumpWidget(
          _wrap(
            id,
            TaskFormChip(
              label: 'Tenggat',
              icon: RbIcons.check,
              selected: true,
              onTap: () {},
            ),
          ),
        );
        final bool found = tester
            .widgetList<Material>(
              find.descendant(
                of: find.byType(TaskFormChip),
                matching: find.byType(Material),
              ),
            )
            .any((Material m) => m.color == c.soft);
        expect(found, isTrue);
      });

      testWidgets('SplitStatusIcon: lingkaran ikon', (tester) async {
        await tester.pumpWidget(
          _wrap(id, const SplitStatusIcon(icon: RbIcons.check)),
        );
        final bool found = tester
            .widgetList<DecoratedBox>(
              find.descendant(
                of: find.byType(SplitStatusIcon),
                matching: find.byType(DecoratedBox),
              ),
            )
            .any((DecoratedBox b) {
              final Decoration d = b.decoration;
              return d is BoxDecoration && d.color == c.soft;
            });
        expect(found, isTrue);
      });
    });
  }
}
