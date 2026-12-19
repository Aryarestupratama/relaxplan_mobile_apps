import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_theme_id.dart';

// Pastel kotak ikon kategori (FR-P036): tetap sama di semua tema. Teks di
// atasnya selalu navy (RULE-P052).
const Color _softLavender = Color(0xFFDED4FF);
const Color _softSky = Color(0xFFC9E2F8);
const Color _softMint = Color(0xFFCDEEDD);
const Color _softPeach = Color(0xFFFBDCCD);

// Bendera prioritas (tetap di semua tema): Tinggi, Sedang, Rendah.
const Color _priorityHigh = Color(0xFFD92D20);
const Color _priorityMedium = Color(0xFFB7791F);
const Color _priorityLow = Color(0xFF15803D);

// Merah khusus Pratinjau Bagi dengan AI (SCR-P15): bentrok dan tenggat.
// Pengecualian RULE-P052 (founder 2026-12-19); selalu disertai ikon atau teks.
const Color _previewAlert = Color(0xFFD92D20);

// Titik warna kategori pada kartu tugas dan chip filter Beranda (mockup 8).
// Nilai dari palet founder; makna kategori tetap ada di teks nama (RULE-P052).
const Color _dotSky = Color(0xFF6C8EBF);
const Color _dotLavender = Color(0xFF9A86C9);
const Color _dotMint = Color(0xFF6FAF95);
const Color _dotPeach = Color(0xFFD99A7B);

/// Tujuh peran warna yang berganti per tema (Design bagian 2, Tema warna).
class _ThemeRoles {
  const _ThemeRoles({
    required this.primary,
    required this.soft,
    required this.tint,
    required this.ink,
    required this.inkSecondary,
    required this.inkMuted,
    required this.hairline,
  });

  final Color primary;
  final Color soft;
  final Color tint;
  final Color ink;
  final Color inkSecondary;
  final Color inkMuted;
  final Color hairline;
}

const Map<RbThemeId, _ThemeRoles> _themeRoles = <RbThemeId, _ThemeRoles>{
  RbThemeId.lavender: _ThemeRoles(
    primary: Color(0xFF0A2244),
    soft: Color(0xFFDED4FF),
    tint: Color(0xFFF4F1FF),
    ink: Color(0xFF0A2244),
    inkSecondary: Color(0xFF42506A),
    inkMuted: Color(0xFF555B72),
    hairline: Color(0xFFE3E7F0),
  ),
  RbThemeId.ungu: _ThemeRoles(
    primary: Color(0xFF5B3FC4),
    soft: Color(0xFFE4DBFF),
    tint: Color(0xFFF6F3FF),
    ink: Color(0xFF1E1540),
    inkSecondary: Color(0xFF4A4466),
    inkMuted: Color(0xFF5C5778),
    hairline: Color(0xFFE8E3F5),
  ),
  RbThemeId.mawar: _ThemeRoles(
    primary: Color(0xFFB02A62),
    soft: Color(0xFFFFDCE8),
    tint: Color(0xFFFFF4F8),
    ink: Color(0xFF3B1024),
    inkSecondary: Color(0xFF6B3A52),
    inkMuted: Color(0xFF7A4C62),
    hairline: Color(0xFFF3E3EA),
  ),
  RbThemeId.mint: _ThemeRoles(
    primary: Color(0xFF1F6B54),
    soft: Color(0xFFCFEFE2),
    tint: Color(0xFFF0FAF5),
    ink: Color(0xFF0E2A22),
    inkSecondary: Color(0xFF3F5F54),
    inkMuted: Color(0xFF51685F),
    hairline: Color(0xFFDCEBE3),
  ),
  RbThemeId.langit: _ThemeRoles(
    primary: Color(0xFF1D5FA8),
    soft: Color(0xFFD2E6FA),
    tint: Color(0xFFEFF6FD),
    ink: Color(0xFF0C2540),
    inkSecondary: Color(0xFF3F5B7A),
    inkMuted: Color(0xFF52687F),
    hairline: Color(0xFFDEE9F4),
  ),
  RbThemeId.persik: _ThemeRoles(
    primary: Color(0xFFA2441A),
    soft: Color(0xFFFFE0D1),
    tint: Color(0xFFFFF6F0),
    ink: Color(0xFF3A1C0E),
    inkSecondary: Color(0xFF6A4A3A),
    inkMuted: Color(0xFF7A5C4D),
    hairline: Color(0xFFF2E5DC),
  ),
};

/// Pilihan tema warna (mockup 37, OQ-P95): warna utama dan pastel pendampingnya.
/// Hanya dipakai untuk pratinjau; belum mengubah tema aplikasi (TASK-P107).
/// Nilai diperkirakan dari mockup, belum palet resmi.
class RbThemeSwatch {
  const RbThemeSwatch({
    required this.id,
    required this.primary,
    required this.soft,
  });

  final String id;
  final Color primary;
  final Color soft;

  static const RbThemeSwatch lavender = RbThemeSwatch(
    id: 'lavender',
    primary: Color(0xFF0A2244),
    soft: Color(0xFFDED4FF),
  );
  static const RbThemeSwatch purple = RbThemeSwatch(
    id: 'ungu',
    primary: Color(0xFF5B3FD0),
    soft: Color(0xFFE6DFFB),
  );
  static const RbThemeSwatch rose = RbThemeSwatch(
    id: 'mawar',
    primary: Color(0xFFB0285E),
    soft: Color(0xFFFADCE8),
  );
  static const RbThemeSwatch mint = RbThemeSwatch(
    id: 'mint',
    primary: Color(0xFF1F6F5A),
    soft: Color(0xFFD5EFE4),
  );
  static const RbThemeSwatch sky = RbThemeSwatch(
    id: 'langit',
    primary: Color(0xFF2563B0),
    soft: Color(0xFFD6E6FA),
  );
  static const RbThemeSwatch peach = RbThemeSwatch(
    id: 'persik',
    primary: Color(0xFFA8461F),
    soft: Color(0xFFF8E0D3),
  );

  /// Urutan sesuai mockup 37.
  static const List<RbThemeSwatch> all = <RbThemeSwatch>[
    lavender,
    purple,
    rose,
    mint,
    sky,
    peach,
  ];
}

/// Token warna (Design bagian 2). Nilai mengikuti kode website
/// (`app.css`). Hanya berkas token yang boleh memuat nilai heksadesimal
/// (RULE-P050).
class RbColors extends ThemeExtension<RbColors> {
  const RbColors({
    required this.primary,
    required this.onPrimary,
    required this.pageBg,
    required this.card,
    required this.textSecondary,
    required this.textMuted,
    required this.border,
    required this.inputBorder,
    required this.surfaceAlt,
    required this.softLavender,
    required this.softSky,
    required this.softMint,
    required this.softPeach,
    required this.brandSoft,
    required this.success,
    required this.warning,
    required this.danger,
    required this.crisisBg,
    required this.crisisText,
    required this.navHover,
    required this.priorityHigh,
    required this.priorityMedium,
    required this.priorityLow,
    required this.previewAlert,
    required this.ink,
    required this.soft,
    required this.tint,
    required this.hairline,
  });

  static const RbColors light = RbColors(
    primary: Color(0xFF0A2244),
    onPrimary: Color(0xFFFFFFFF),
    pageBg: Color(0xFFFFFFFF),
    card: Color(0xFFFFFFFF),
    textSecondary: Color(0xFF42506A),
    textMuted: Color(0xFF555B72),
    border: Color(0xFFD5DCE8),
    inputBorder: Color(0xFF76819A),
    surfaceAlt: Color(0xFFEEF2F8),
    softLavender: _softLavender,
    softSky: _softSky,
    softMint: _softMint,
    softPeach: _softPeach,
    brandSoft: Color(0xFFC3B1FF),
    success: Color(0xFF047857),
    warning: Color(0xFFB45309),
    danger: Color(0xFFDC2626),
    crisisBg: Color(0xFFFEF2F2),
    crisisText: Color(0xFF991B1B),
    navHover: Color(0xFF163A6B),
    priorityHigh: _priorityHigh,
    priorityMedium: _priorityMedium,
    priorityLow: _priorityLow,
    previewAlert: _previewAlert,
    ink: Color(0xFF0A2244),
    soft: Color(0xFFDED4FF),
    tint: Color(0xFFF4F1FF),
    hairline: Color(0xFFE3E7F0),
  );

  static final Map<RbThemeId, RbColors> _byTheme = <RbThemeId, RbColors>{};

  /// Palet satu tema (OQ-P136). Lavender sama dengan [light]. Peran yang
  /// berganti: `primary`, `soft`, `tint`, `ink`, `inkSecondary`
  /// (`textSecondary`), `inkMuted` (`textMuted`), `hairline`; `brandSoft`
  /// mengikuti `soft` dan `navHover` diturunkan dari `primary`. Selebihnya
  /// (border, pastel kategori, status, bendera prioritas) tetap.
  static RbColors of(RbThemeId id) {
    if (id == RbThemeId.lavender) {
      return light;
    }
    return _byTheme.putIfAbsent(id, () => _build(_themeRoles[id]!));
  }

  static RbColors _build(_ThemeRoles r) {
    return RbColors(
      primary: r.primary,
      onPrimary: light.onPrimary,
      pageBg: light.pageBg,
      card: light.card,
      textSecondary: r.inkSecondary,
      textMuted: r.inkMuted,
      border: light.border,
      inputBorder: light.inputBorder,
      surfaceAlt: light.surfaceAlt,
      softLavender: light.softLavender,
      softSky: light.softSky,
      softMint: light.softMint,
      softPeach: light.softPeach,
      brandSoft: r.soft,
      success: light.success,
      warning: light.warning,
      danger: light.danger,
      crisisBg: light.crisisBg,
      crisisText: light.crisisText,
      navHover: navHoverFor(r.primary),
      priorityHigh: light.priorityHigh,
      priorityMedium: light.priorityMedium,
      priorityLow: light.priorityLow,
      previewAlert: light.previewAlert,
      ink: r.ink,
      soft: r.soft,
      tint: r.tint,
      hairline: r.hairline,
    );
  }

  /// Warna tekan tombol utama dari `primary` (OQ-P136d): primary sangat gelap
  /// (lightness < 0,2) dicerahkan 0,10; selainnya digelapkan 0,08 supaya teks
  /// putih tetap terbaca. Lavender memakai konstanta `#163A6B` di [light].
  static Color navHoverFor(Color primary) {
    final HSLColor hsl = HSLColor.fromColor(primary);
    final double lightness = hsl.lightness < 0.2
        ? hsl.lightness + 0.10
        : hsl.lightness - 0.08;
    return hsl.withLightness(lightness.clamp(0.0, 1.0).toDouble()).toColor();
  }

  final Color primary;
  final Color onPrimary;
  final Color pageBg;
  final Color card;
  final Color textSecondary;
  final Color textMuted;
  final Color border;
  final Color inputBorder;
  final Color surfaceAlt;
  final Color softLavender;
  final Color softSky;
  final Color softMint;
  final Color softPeach;
  final Color brandSoft;
  final Color success;
  final Color warning;
  final Color danger;
  final Color crisisBg;
  final Color crisisText;
  final Color navHover;
  final Color priorityHigh;
  final Color priorityMedium;
  final Color priorityLow;

  /// Merah bentrok dan tenggat di Pratinjau Bagi dengan AI saja (RULE-P052).
  final Color previewAlert;

  /// Peran tema (Design bagian 2). `ink` = teks utama; `soft` = latar chip
  /// terpilih, pil tab aktif, avatar, lintasan progres, kotak ikon; `tint` =
  /// latar halus; `hairline` = garis pemisah 1dp. Belum dipakai layar (P142).
  final Color ink;
  final Color soft;
  final Color tint;
  final Color hairline;

  /// Teks utama memakai warna `ink` (sama dengan `primary` di Lavender).
  Color get text => ink;

  /// Memetakan `color_key` kategori (Schema ENT-P01) ke warna latar pastel.
  /// Kunci tak dikenal jatuh ke lavender. Keempat pastel berbeda.
  Color categoryBackground(String colorKey) {
    switch (colorKey) {
      case 'sky':
        return softSky;
      case 'mint':
        return softMint;
      case 'peach':
        return softPeach;
      default:
        return softLavender;
    }
  }

  /// Memetakan `color_key` kategori ke warna titik kecil (bukan latar).
  /// Kunci tak dikenal jatuh ke ungu (sama seperti lavender di atas).
  Color categoryDot(String colorKey) {
    switch (colorKey) {
      case 'sky':
        return _dotSky;
      case 'mint':
        return _dotMint;
      case 'peach':
        return _dotPeach;
      default:
        return _dotLavender;
    }
  }

  /// Warna bendera prioritas (strip di kartu tugas): Tinggi `priorityHigh`,
  /// Sedang `priorityMedium`, Rendah `priorityLow`. Maknanya juga dibaca
  /// lewat label aksesibilitas (RULE-P052); strip bukan penanda terlambat.
  Color priorityStrip(int priority) {
    switch (priority) {
      case 1:
        return priorityHigh;
      case 3:
        return priorityLow;
      default:
        return priorityMedium;
    }
  }

  // Satu instans per tema (terang), tanpa animasi antar tema, sehingga
  // copyWith dan lerp sengaja sederhana.
  @override
  RbColors copyWith() => this;

  @override
  RbColors lerp(ThemeExtension<RbColors>? other, double t) {
    if (other is! RbColors) {
      return this;
    }
    return t < 0.5 ? this : other;
  }
}
