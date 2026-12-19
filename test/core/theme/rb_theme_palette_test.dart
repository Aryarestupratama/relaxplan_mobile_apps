import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/theme/rb_colors.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/core/theme/rb_theme_id.dart';
import 'package:relaxplan/features/settings/state/settings_choices.dart';

/// primary, soft, tint, ink, inkSecondary, inkMuted, hairline (Design 2).
const Map<RbThemeId, List<int>> _palette = <RbThemeId, List<int>>{
  RbThemeId.lavender: <int>[
    0xFF0A2244, 0xFFDED4FF, 0xFFF4F1FF, 0xFF0A2244,
    0xFF42506A, 0xFF555B72, 0xFFE3E7F0, //
  ],
  RbThemeId.ungu: <int>[
    0xFF5B3FC4, 0xFFE4DBFF, 0xFFF6F3FF, 0xFF1E1540,
    0xFF4A4466, 0xFF5C5778, 0xFFE8E3F5, //
  ],
  RbThemeId.mawar: <int>[
    0xFFB02A62, 0xFFFFDCE8, 0xFFFFF4F8, 0xFF3B1024,
    0xFF6B3A52, 0xFF7A4C62, 0xFFF3E3EA, //
  ],
  RbThemeId.mint: <int>[
    0xFF1F6B54, 0xFFCFEFE2, 0xFFF0FAF5, 0xFF0E2A22,
    0xFF3F5F54, 0xFF51685F, 0xFFDCEBE3, //
  ],
  RbThemeId.langit: <int>[
    0xFF1D5FA8, 0xFFD2E6FA, 0xFFEFF6FD, 0xFF0C2540,
    0xFF3F5B7A, 0xFF52687F, 0xFFDEE9F4, //
  ],
  RbThemeId.persik: <int>[
    0xFFA2441A, 0xFFFFE0D1, 0xFFFFF6F0, 0xFF3A1C0E,
    0xFF6A4A3A, 0xFF7A5C4D, 0xFFF2E5DC, //
  ],
};

void main() {
  test('RbThemeId sama dengan SettingsChoices.themes (nilai dan urutan)', () {
    expect(
      RbThemeId.values.map((RbThemeId t) => t.id).toList(),
      SettingsChoices.themes,
    );
  });

  test('fromId: kosong atau tak dikenal menjadi lavender', () {
    expect(RbThemeId.fromId(null), RbThemeId.lavender);
    expect(RbThemeId.fromId(''), RbThemeId.lavender);
    expect(RbThemeId.fromId('biru'), RbThemeId.lavender);
    expect(RbThemeId.fromId('mawar'), RbThemeId.mawar);
    for (final RbThemeId t in RbThemeId.values) {
      expect(RbThemeId.fromId(t.id), t);
    }
  });

  test('Lavender sama dengan RbColors.light', () {
    expect(identical(RbColors.of(RbThemeId.lavender), RbColors.light), isTrue);
    expect(RbColors.light.navHover, const Color(0xFF163A6B));
    expect(RbColors.light.brandSoft, const Color(0xFFDED4FF));
    expect(RbColors.light.brandSoft, RbColors.light.soft);
    expect(RbColors.light.border, const Color(0xFFD5DCE8));
  });

  test('tujuh peran tiap tema sesuai palet founder', () {
    for (final RbThemeId id in RbThemeId.values) {
      final RbColors c = RbColors.of(id);
      final List<int> v = _palette[id]!;
      expect(c.primary, Color(v[0]), reason: '${id.id} primary');
      expect(c.soft, Color(v[1]), reason: '${id.id} soft');
      expect(c.tint, Color(v[2]), reason: '${id.id} tint');
      expect(c.ink, Color(v[3]), reason: '${id.id} ink');
      expect(c.textSecondary, Color(v[4]), reason: '${id.id} inkSecondary');
      expect(c.textMuted, Color(v[5]), reason: '${id.id} inkMuted');
      expect(c.hairline, Color(v[6]), reason: '${id.id} hairline');
      expect(c.text, c.ink);
    }
  });

  test('peran lain tetap sama di semua tema', () {
    const RbColors base = RbColors.light;
    for (final RbThemeId id in RbThemeId.values) {
      final RbColors c = RbColors.of(id);
      expect(c.onPrimary, const Color(0xFFFFFFFF));
      expect(c.pageBg, base.pageBg);
      expect(c.card, base.card);
      expect(c.border, base.border);
      expect(c.inputBorder, base.inputBorder);
      expect(c.surfaceAlt, base.surfaceAlt);
      expect(c.softLavender, base.softLavender);
      expect(c.softSky, base.softSky);
      expect(c.softMint, base.softMint);
      expect(c.softPeach, base.softPeach);
      expect(c.success, base.success);
      expect(c.warning, base.warning);
      expect(c.danger, base.danger);
      expect(c.priorityHigh, base.priorityHigh);
      expect(c.priorityMedium, base.priorityMedium);
      expect(c.priorityLow, base.priorityLow);
      expect(c.previewAlert, base.previewAlert);
      expect(c.categoryDot('sky'), base.categoryDot('sky'));
    }
  });

  test('pastel kategori terpisah dari soft tema', () {
    final RbColors ungu = RbColors.of(RbThemeId.ungu);
    expect(ungu.soft, isNot(ungu.softLavender));
    expect(ungu.categoryBackground('lavender'), const Color(0xFFDED4FF));
  });

  test('kontras: putih di atas primary >= 5,8; ink di atas soft >= 11', () {
    for (final RbThemeId id in RbThemeId.values) {
      final RbColors c = RbColors.of(id);
      expect(_contrast(c.onPrimary, c.primary), greaterThanOrEqualTo(5.8));
      expect(_contrast(c.ink, c.soft), greaterThanOrEqualTo(11));
      expect(_contrast(c.ink, c.tint), greaterThanOrEqualTo(11));
    }
  });

  test('kontras teks pendukung dan keterangan di atas putih dan tint', () {
    for (final RbThemeId id in RbThemeId.values) {
      final RbColors c = RbColors.of(id);
      expect(_contrast(c.textSecondary, c.pageBg), greaterThanOrEqualTo(7));
      expect(_contrast(c.textMuted, c.pageBg), greaterThanOrEqualTo(5.7));
      expect(_contrast(c.textMuted, c.tint), greaterThanOrEqualTo(5.2));
      expect(_contrast(c.primary, c.soft), greaterThanOrEqualTo(4.9));
    }
  });

  test('navHover: Lavender konstanta; tema lain turunan primary', () {
    expect(RbColors.light.navHover, const Color(0xFF163A6B));
    for (final RbThemeId id in RbThemeId.values) {
      final RbColors c = RbColors.of(id);
      expect(_contrast(c.onPrimary, c.navHover), greaterThanOrEqualTo(4.5));
      if (id != RbThemeId.lavender) {
        expect(c.navHover, RbColors.navHoverFor(c.primary));
        expect(c.navHover, isNot(c.primary));
      }
    }
    // Primary gelap dicerahkan, primary lain digelapkan.
    final double dark = HSLColor.fromColor(RbColors.light.primary).lightness;
    final double lightened = HSLColor.fromColor(
      RbColors.navHoverFor(RbColors.light.primary),
    ).lightness;
    expect(lightened, greaterThan(dark));
    final RbColors mawar = RbColors.of(RbThemeId.mawar);
    expect(
      HSLColor.fromColor(mawar.navHover).lightness,
      lessThan(HSLColor.fromColor(mawar.primary).lightness),
    );
  });

  test('RbTheme.light(id): ThemeData dan ekstensi mengikuti tema', () {
    final ThemeData def = RbTheme.light();
    expect(def.colorScheme.primary, RbColors.light.primary);
    for (final RbThemeId id in RbThemeId.values) {
      final ThemeData data = RbTheme.light(id: id);
      final RbColors c = RbColors.of(id);
      expect(data.extension<RbColors>(), same(c));
      expect(data.colorScheme.primary, c.primary);
      expect(data.colorScheme.secondary, c.soft);
      expect(data.colorScheme.onSurface, c.ink);
    }
  });

  test('of memakai instans yang sama untuk tema yang sama', () {
    expect(
      identical(RbColors.of(RbThemeId.mint), RbColors.of(RbThemeId.mint)),
      isTrue,
    );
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
