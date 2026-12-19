import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/theme/rb_colors.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/core/theme/rb_theme_id.dart';
import 'package:relaxplan/features/focus/ui/focus_jeda_hint.dart';
import 'package:relaxplan/shared/widgets/settings_group.dart';
import 'package:relaxplan/shared/widgets/week_strip.dart';

Widget _wrap(RbThemeId id, Widget child) {
  return MaterialApp(
    theme: RbTheme.light(id: id),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

List<WeekStripDay> _days() {
  return <WeekStripDay>[
    for (int i = 0; i < 3; i++)
      WeekStripDay(
        weekdayLabel: 'H$i',
        dayNumber: '${i + 1}',
        taskCount: 2,
        isToday: false,
        isSelected: i == 1,
        semanticsLabel: 'Hari ${i + 1}',
      ),
  ];
}

/// Warna semua titik tugas (lingkaran seukuran `RbSize.weekDot`).
List<Color?> _dotColors(WidgetTester tester) {
  return tester
      .widgetList<Container>(find.byType(Container))
      .where((Container c) => c.constraints?.maxWidth == RbSize.weekDot)
      .map((Container c) => (c.decoration as BoxDecoration?)?.color)
      .toList();
}

void main() {
  for (final RbThemeId id in <RbThemeId>[
    RbThemeId.lavender,
    RbThemeId.mawar,
  ]) {
    final RbColors c = RbColors.of(id);

    group('OQ-P138 pada tema ${id.id}', () {
      testWidgets('titik tugas: primary, putih di tanggal terpilih', (
        tester,
      ) async {
        await tester.pumpWidget(
          _wrap(id, WeekStrip(days: _days(), onSelected: (_) {})),
        );
        final List<Color?> dots = _dotColors(tester);

        expect(dots.length, 6);
        expect(dots.where((Color? x) => x == c.onPrimary).length, 2);
        expect(dots.where((Color? x) => x == c.primary).length, 4);
        expect(dots.contains(c.soft), isFalse);
      });

      testWidgets('pemisah baris memakai hairline', (tester) async {
        await tester.pumpWidget(
          _wrap(
            id,
            const SettingsGroup(
              label: 'Grup',
              rows: <Widget>[Text('A'), Text('B')],
            ),
          ),
        );
        final Iterable<Divider> dividers = tester.widgetList<Divider>(
          find.byType(Divider),
        );

        expect(dividers, isNotEmpty);
        expect(dividers.every((Divider d) => d.color == c.hairline), isTrue);
      });

      testWidgets('kartu info Fokus memakai tint', (tester) async {
        await tester.pumpWidget(_wrap(id, const FocusJedaHint()));
        final bool found = tester
            .widgetList<DecoratedBox>(
              find.descendant(
                of: find.byType(FocusJedaHint),
                matching: find.byType(DecoratedBox),
              ),
            )
            .any((DecoratedBox b) {
              final Decoration d = b.decoration;
              return d is BoxDecoration && d.color == c.tint;
            });
        expect(found, isTrue);
      });
    });
  }
}
