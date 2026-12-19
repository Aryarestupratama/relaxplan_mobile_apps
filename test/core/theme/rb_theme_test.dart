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
    expect(c.categoryBackground('mint'), c.softMint);
    expect(c.categoryBackground('peach'), c.softPeach);
    expect(c.categoryBackground('tidak-ada'), c.softLavender);
  });

  test('keempat pastel kategori berbeda dan bernilai dari palet founder', () {
    const RbColors c = RbColors.light;
    expect(c.softLavender, const Color(0xFFDED4FF));
    expect(c.softSky, const Color(0xFFC9E2F8));
    expect(c.softMint, const Color(0xFFCDEEDD));
    expect(c.softPeach, const Color(0xFFFBDCCD));
    final Set<Color> distinct = <Color>{
      c.softLavender,
      c.softSky,
      c.softMint,
      c.softPeach,
    };
    expect(distinct, hasLength(4));
  });

  test('teks navy di atas setiap pastel memenuhi kontras 11:1', () {
    const RbColors c = RbColors.light;
    final List<Color> pastels = <Color>[
      c.softLavender,
      c.softSky,
      c.softMint,
      c.softPeach,
    ];
    for (final Color pastel in pastels) {
      expect(_contrast(c.primary, pastel), greaterThanOrEqualTo(11));
    }
  });

  test('bendera prioritas: Tinggi, Sedang, Rendah', () {
    const RbColors c = RbColors.light;
    expect(c.priorityStrip(1), const Color(0xFFD92D20));
    expect(c.priorityStrip(2), const Color(0xFFB7791F));
    expect(c.priorityStrip(3), const Color(0xFF15803D));
    expect(c.priorityStrip(9), c.priorityMedium);
  });

  test('merah Pratinjau AI: D92D20, kontras putih >= 4,5', () {
    const RbColors c = RbColors.light;
    expect(c.previewAlert, const Color(0xFFD92D20));
    expect(_contrast(c.onPrimary, c.previewAlert), greaterThanOrEqualTo(4.5));
    expect(c.danger, const Color(0xFFDC2626));
  });

  test('status dan titik kategori tetap sesuai palet founder', () {
    const RbColors c = RbColors.light;
    expect(c.warning, const Color(0xFFB45309));
    expect(c.success, const Color(0xFF047857));
    expect(c.danger, const Color(0xFFDC2626));
    expect(c.categoryDot('sky'), const Color(0xFF6C8EBF));
    expect(c.categoryDot('lavender'), const Color(0xFF9A86C9));
    expect(c.categoryDot('mint'), const Color(0xFF6FAF95));
    expect(c.categoryDot('peach'), const Color(0xFFD99A7B));
  });
}

/// Rasio kontras WCAG antara dua warna.
double _contrast(Color a, Color b) {
  final double la = a.computeLuminance();
  final double lb = b.computeLuminance();
  final double hi = la > lb ? la : lb;
  final double lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}
