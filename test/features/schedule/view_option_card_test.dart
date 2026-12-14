import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/schedule/ui/view_option_card.dart';

import '../../a11y/a11y_helpers.dart';

Widget wrapApp(Widget child) {
  return MaterialApp(
    theme: RbTheme.light(),
    home: Scaffold(body: child),
  );
}

void main() {
  Widget card({required bool selected, VoidCallback? onTap}) {
    return ViewOptionCard(
      icon: RbIcons.viewList,
      iconBackground: Colors.transparent,
      title: 'Daftar',
      hint: 'Semua tugas dalam satu daftar.',
      selected: selected,
      onTap: onTap,
    );
  }

  testWidgets('tersedia: bisa diketuk dan tidak memuat chip Segera hadir', (
    tester,
  ) async {
    int taps = 0;
    await tester.pumpWidget(
      wrapApp(card(selected: false, onTap: () => taps++)),
    );
    await tester.tap(find.text('Daftar'));
    expect(taps, 1);
    expect(find.text('Segera hadir'), findsNothing);
  });

  testWidgets('terpilih: menampilkan centang di lingkaran pilihan', (
    tester,
  ) async {
    await tester.pumpWidget(wrapApp(card(selected: true, onTap: () {})));
    expect(find.byIcon(RbIcons.check), findsOneWidget);
  });

  testWidgets('belum tersedia: chip Segera hadir dan tanpa lingkaran', (
    tester,
  ) async {
    await tester.pumpWidget(wrapApp(card(selected: false)));
    expect(find.text('Segera hadir'), findsOneWidget);
    expect(find.byIcon(RbIcons.check), findsNothing);
  });

  testWidgets('utuh pada teks 200% dan layar sempit', (tester) async {
    useNarrowScreenWithLargeText(tester);
    await tester.pumpWidget(wrapApp(card(selected: true, onTap: () {})));
    expect(tester.takeException(), isNull);
  });
}
