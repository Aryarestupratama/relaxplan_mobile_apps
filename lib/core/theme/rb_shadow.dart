import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_colors.dart';

/// Token bayangan, diturunkan dari warna `primary` (Design bagian 2).
abstract final class RbShadow {
  /// Kartu: 6%, blur 12, offset (0, 4).
  static List<BoxShadow> card(RbColors colors) {
    return <BoxShadow>[
      BoxShadow(
        color: colors.primary.withValues(alpha: 0.06),
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
    ];
  }

  /// Navigasi bawah: bayangan lembut di sisi atas bar (CMP-P06).
  static List<BoxShadow> navBar(RbColors colors) {
    return <BoxShadow>[
      BoxShadow(
        color: colors.primary.withValues(alpha: 0.06),
        blurRadius: 12,
        offset: const Offset(0, -4),
      ),
    ];
  }

  /// Panel dan sheet: 12%, blur 24, offset (0, 8).
  static List<BoxShadow> panel(RbColors colors) {
    return <BoxShadow>[
      BoxShadow(
        color: colors.primary.withValues(alpha: 0.12),
        blurRadius: 24,
        offset: const Offset(0, 8),
      ),
    ];
  }
}
