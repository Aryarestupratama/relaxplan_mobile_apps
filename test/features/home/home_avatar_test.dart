import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/home/ui/home_avatar.dart';

Widget _wrap(String? name, VoidCallback onTap) {
  return MaterialApp(
    theme: RbTheme.light(),
    home: Scaffold(
      body: Center(
        child: HomeAvatar(name: name, onTap: onTap),
      ),
    ),
  );
}

void main() {
  group('HomeAvatar.initialOf', () {
    test('huruf pertama dalam huruf besar', () {
      expect(HomeAvatar.initialOf('dinda'), 'D');
      expect(HomeAvatar.initialOf('  Arya Restu '), 'A');
    });

    test('kosong atau null menghasilkan null', () {
      expect(HomeAvatar.initialOf(null), isNull);
      expect(HomeAvatar.initialOf(''), isNull);
      expect(HomeAvatar.initialOf('   '), isNull);
    });
  });

  testWidgets('menampilkan huruf awal dan memanggil aksi saat diketuk', (
    tester,
  ) async {
    int taps = 0;
    await tester.pumpWidget(_wrap('Dinda', () => taps++));

    expect(find.text('D'), findsOneWidget);
    await tester.tap(find.byType(HomeAvatar));
    expect(taps, 1);
  });

  testWidgets('tanpa nama menampilkan ikon akun, bukan huruf', (tester) async {
    await tester.pumpWidget(_wrap(null, () {}));

    expect(find.byType(Icon), findsOneWidget);
    expect(find.byType(Text), findsNothing);
  });

  testWidgets('berlabel untuk pembaca layar dan berarea sentuh 48dp', (
    tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(_wrap('Dinda', () {}));

    expect(find.bySemanticsLabel('Buka Pengaturan'), findsOneWidget);
    final Size size = tester.getSize(find.byType(HomeAvatar));
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
    handle.dispose();
  });
}
