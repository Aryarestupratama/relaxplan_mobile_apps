import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/theme/rb_colors.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/core/theme/rb_theme_id.dart';
import 'package:relaxplan/features/schedule/ui/view_option_card.dart';
import 'package:relaxplan/shared/widgets/app_bottom_nav_bar.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/app_nav_item.dart';
import 'package:relaxplan/shared/widgets/empty_state.dart';
import 'package:relaxplan/shared/widgets/settings_tile.dart';

const List<AppNavItem> _items = <AppNavItem>[
  AppNavItem(id: 'home', icon: RbIcons.navHome, label: 'Beranda'),
  AppNavItem(id: 'schedule', icon: RbIcons.navSchedule, label: 'Jadwal'),
  AppNavItem(id: 'focus', icon: RbIcons.navFocus, label: 'Fokus'),
  AppNavItem(id: 'notes', icon: RbIcons.navNotes, label: 'Catatan'),
];

Widget _wrap(RbThemeId id, Widget child) {
  return MaterialApp(
    theme: RbTheme.light(id: id),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

/// Ada kotak berlatar [color] di dalam [scope].
bool _hasFill(WidgetTester tester, Finder scope, Color color) {
  return tester
      .widgetList<DecoratedBox>(
        find.descendant(of: scope, matching: find.byType(DecoratedBox)),
      )
      .any((box) {
        final Decoration d = box.decoration;
        return d is BoxDecoration && d.color == color;
      });
}

void main() {
  test('Lavender: soft sama dengan pastel lama; tema lain berbeda', () {
    final RbColors lav = RbColors.of(RbThemeId.lavender);
    expect(lav.soft, lav.softLavender);
    expect(lav.brandSoft, lav.soft);
    for (final RbThemeId id in RbThemeId.values) {
      if (id == RbThemeId.lavender) {
        continue;
      }
      expect(RbColors.of(id).soft, isNot(lav.softLavender), reason: id.id);
    }
  });

  for (final RbThemeId id in <RbThemeId>[
    RbThemeId.lavender,
    RbThemeId.mawar,
    RbThemeId.mint,
  ]) {
    final RbColors c = RbColors.of(id);

    group('peran soft mengikuti tema ${id.id}', () {
      testWidgets('AppChip terpilih', (tester) async {
        await tester.pumpWidget(
          _wrap(id, const AppChip(label: 'Kuliah', selected: true)),
        );
        expect(_hasFill(tester, find.byType(AppChip), c.soft), isTrue);
      });

      testWidgets('EmptyState: lingkaran ikon', (tester) async {
        await tester.pumpWidget(
          _wrap(
            id,
            const EmptyState(
              icon: Icons.inbox_outlined,
              title: 'Judul',
              message: 'Pesan',
            ),
          ),
        );
        expect(_hasFill(tester, find.byType(EmptyState), c.soft), isTrue);
      });

      testWidgets('SettingsTile: kotak ikon', (tester) async {
        await tester.pumpWidget(
          _wrap(
            id,
            const SettingsTile(icon: RbIcons.theme, title: 'Tema'),
          ),
        );
        expect(_hasFill(tester, find.byType(SettingsTile), c.soft), isTrue);
      });

      testWidgets('bilah bawah: pil tab aktif', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: RbTheme.light(id: id),
            home: Scaffold(
              bottomNavigationBar: AppBottomNavBar(
                items: _items,
                selectedIndex: 0,
                onSelected: (_) {},
                onAdd: () {},
                addLabel: 'Tambah tugas',
              ),
            ),
          ),
        );
        expect(
          _hasFill(
            tester,
            find.byType(AppBottomNavBar),
            c.soft.withValues(alpha: 0.5),
          ),
          isTrue,
        );
      });

      testWidgets('ViewOptionCard terpilih', (tester) async {
        await tester.pumpWidget(
          _wrap(
            id,
            ViewOptionCard(
              icon: RbIcons.viewWeek,
              iconBackground: c.soft,
              title: 'Jadwal',
              hint: 'Per jam',
              selected: true,
              onTap: () {},
            ),
          ),
        );
        expect(_hasFill(tester, find.byType(ViewOptionCard), c.soft), isTrue);
      });
    });
  }
}
