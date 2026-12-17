import 'package:flutter/material.dart';

const Color _softLavender = Color(0xFFDED4FF);

// Titik warna kategori pada kartu tugas dan chip filter Beranda (mockup 8).
// Nilai dari palet founder; makna kategori tetap ada di teks nama (RULE-P052).
const Color _dotSky = Color(0xFF6C8EBF);
const Color _dotLavender = Color(0xFF9A86C9);
const Color _dotMint = Color(0xFF6FAF95);
const Color _dotPeach = Color(0xFFD99A7B);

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
    // Alias ke lavender di kode website saat ini (OQ-DP1, OQ-P7).
    softSky: _softLavender,
    softMint: _softLavender,
    softPeach: _softLavender,
    brandSoft: Color(0xFFC3B1FF),
    success: Color(0xFF047857),
    warning: Color(0xFFB45309),
    danger: Color(0xFFDC2626),
    crisisBg: Color(0xFFFEF2F2),
    crisisText: Color(0xFF991B1B),
    navHover: Color(0xFF163A6B),
  );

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

  /// Teks utama memakai warna `primary` (navy).
  Color get text => primary;

  /// Memetakan `color_key` kategori (Schema ENT-P01) ke warna latar pastel.
  /// Kunci tak dikenal jatuh ke lavender.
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

  /// Warna strip prioritas di kartu tugas Beranda: Tinggi `danger`, Sedang
  /// `warning`, Rendah `success`. Maknanya juga dibaca lewat label
  /// aksesibilitas (RULE-P052); strip bukan penanda terlambat.
  Color priorityStrip(int priority) {
    switch (priority) {
      case 1:
        return danger;
      case 3:
        return success;
      default:
        return warning;
    }
  }

  // Token bersifat tetap dan hanya ada satu tema (terang), sehingga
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
