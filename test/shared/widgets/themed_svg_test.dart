import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/shared/widgets/themed_svg.dart';

const String _raw =
    '<svg><path stroke="#0A2244" fill="#DED4FF"/><path stroke="#0a2244"/></svg>';

void main() {
  setUp(ThemedSvg.clearCache);

  test('mengganti ink dan soft dalam satu lintasan', () {
    // `soft` sama dengan warna sumber ink tidak boleh diganti dua kali.
    final String out = ThemedSvg.themed(
      'a.svg',
      _raw,
      ink: const Color(0xFFDED4FF),
      soft: const Color(0xFF112233),
    );
    expect(out, contains('stroke="#DED4FF"'));
    expect(out, contains('fill="#112233"'));
    expect(out, isNot(contains('0A2244')));
    expect(out.toLowerCase(), isNot(contains('0a2244')));
  });

  test('cache per aset dan pasangan warna', () {
    const Color ink = Color(0xFF0A2244);
    const Color soft = Color(0xFFDED4FF);
    ThemedSvg.themed('a.svg', _raw, ink: ink, soft: soft);
    ThemedSvg.themed('a.svg', _raw, ink: ink, soft: soft);
    expect(ThemedSvg.cachedCount, 1);

    ThemedSvg.themed('a.svg', _raw, ink: ink, soft: const Color(0xFFFFDCE8));
    expect(ThemedSvg.cachedCount, 2);
  });

  testWidgets('memuat aset dan menggambar SVG, dekoratif', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: RbTheme.light(),
        home: const Scaffold(
          body: ThemedSvg(
            asset: 'assets/illustrations/meja_belajar.svg',
            width: 240,
            height: 156,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SvgPicture), findsOneWidget);
    expect(
      find.ancestor(
        of: find.byType(SvgPicture),
        matching: find.byType(ExcludeSemantics),
      ),
      findsWidgets,
    );
  });
}
