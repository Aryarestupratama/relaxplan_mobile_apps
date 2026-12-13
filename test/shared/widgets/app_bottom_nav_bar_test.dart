import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/shared/widgets/app_bottom_nav_bar.dart';
import 'package:relaxplan/shared/widgets/app_nav_item.dart';

import '../../a11y/a11y_helpers.dart';

const List<AppNavItem> _items = <AppNavItem>[
  AppNavItem(id: 'home', icon: RbIcons.navHome, label: 'Beranda'),
  AppNavItem(id: 'schedule', icon: RbIcons.navSchedule, label: 'Jadwal'),
  AppNavItem(id: 'focus', icon: RbIcons.navFocus, label: 'Fokus'),
  AppNavItem(id: 'notes', icon: RbIcons.navNotes, label: 'Catatan'),
];

Widget _bar({
  int? selected,
  ValueChanged<int>? onSelected,
  VoidCallback? onAdd,
}) {
  return MaterialApp(
    theme: RbTheme.light(),
    home: Scaffold(
      bottomNavigationBar: AppBottomNavBar(
        items: _items,
        selectedIndex: selected,
        onSelected: onSelected ?? (_) {},
        onAdd: onAdd ?? () {},
        addLabel: 'Tambah tugas',
      ),
    ),
  );
}

void main() {
  testWidgets('menampilkan empat label dan tombol tambah', (tester) async {
    await tester.pumpWidget(_bar(selected: 0));

    for (final String label in <String>[
      'Beranda',
      'Jadwal',
      'Fokus',
      'Catatan',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.byKey(const Key('nav_add_button')), findsOneWidget);
  });

  testWidgets('tombol tambah berada di antara item kedua dan ketiga', (
    tester,
  ) async {
    await tester.pumpWidget(_bar(selected: 0));

    final double schedule = tester
        .getCenter(find.byKey(const Key('nav_schedule')))
        .dx;
    final double add = tester
        .getCenter(find.byKey(const Key('nav_add_button')))
        .dx;
    final double focus = tester
        .getCenter(find.byKey(const Key('nav_focus')))
        .dx;
    expect(schedule < add, isTrue);
    expect(add < focus, isTrue);
  });

  testWidgets('mengetuk item memanggil onSelected dengan indeksnya', (
    tester,
  ) async {
    final List<int> taps = <int>[];
    await tester.pumpWidget(_bar(selected: 0, onSelected: taps.add));

    await tester.tap(find.byKey(const Key('nav_schedule')));
    await tester.tap(find.byKey(const Key('nav_focus')));
    await tester.tap(find.byKey(const Key('nav_notes')));
    await tester.tap(find.byKey(const Key('nav_home')));

    expect(taps, <int>[1, 2, 3, 0]);
  });

  testWidgets('tombol tambah memanggil onAdd, bukan onSelected', (
    tester,
  ) async {
    int adds = 0;
    final List<int> taps = <int>[];
    await tester.pumpWidget(
      _bar(selected: 0, onSelected: taps.add, onAdd: () => adds++),
    );

    await tester.tap(find.byKey(const Key('nav_add_button')));

    expect(adds, 1);
    expect(taps, isEmpty);
  });

  testWidgets('item aktif berlabel tebal, yang lain tidak', (tester) async {
    await tester.pumpWidget(_bar(selected: 2));

    FontWeight? weight(String label) =>
        tester.widget<Text>(find.text(label)).style?.fontWeight;
    expect(weight('Fokus'), FontWeight.w700);
    expect(weight('Beranda'), isNot(FontWeight.w700));
    expect(weight('Jadwal'), isNot(FontWeight.w700));
    expect(weight('Catatan'), isNot(FontWeight.w700));
  });

  testWidgets('tanpa item aktif tetap dapat dirender', (tester) async {
    await tester.pumpWidget(_bar());

    expect(find.text('Beranda'), findsOneWidget);
  });

  testWidgets('aksesibilitas: target sentuh dan teks 200%', (tester) async {
    useNarrowScreenWithLargeText(tester);
    await tester.pumpWidget(_bar(selected: 1));
    await tester.pumpAndSettle();

    await expectAccessibleTargets(tester);
    expect(tester.takeException(), isNull);
  });
}
