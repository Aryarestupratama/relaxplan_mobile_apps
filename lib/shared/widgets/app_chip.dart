import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Chip pil 32dp berisi ikon dan teks (CMP-P02). Makna tidak bergantung pada
/// warna: selalu ada teks, dan ikon bila diberikan.
///
/// Bila [onTap] diberikan, chip menjadi kontrol dengan area sentuh 48dp.
/// [selected] memberi tepi 2dp, latar lavender, dan ikon centang.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.icon,
    this.background,
    this.foreground,
    this.selected = false,
    this.onTap,
    this.semanticsLabel,
    this.dense = false,
    this.outlined = false,
    this.borderless = false,
  });

  /// Gaya pilihan pada formulir acara: tanpa latar bila belum dipilih,
  /// dengan tepi tipis pada kedua keadaan.
  final bool outlined;

  /// Tanpa garis tepi saat terpilih.
  final bool borderless;

  final String label;
  final IconData? icon;

  /// Latar; bawaan `surfaceAlt`. Teks tetap navy di atas pastel (RULE-P052).
  final Color? background;

  /// Warna teks dan ikon; bawaan navy.
  final Color? foreground;
  final bool selected;
  final VoidCallback? onTap;
  final String? semanticsLabel;

  /// Varian rapat (24dp, teks kecil) untuk kartu timeline; hanya penanda,
  /// jadi tidak dipakai bersama [onTap].
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final Color ink = foreground ?? colors.primary;
    final IconData? leading = selected ? RbIcons.check : icon;
    final VoidCallback? tap = onTap;

    // Latar dan tepi berganti halus saat dipilih (P150); pengurangan gerak:
    // langsung.
    final Widget pill = AnimatedContainer(
      duration: RbMotion.resolve(context, RbMotion.feedback),
      curve: RbMotion.curve,
      constraints: BoxConstraints(
        minHeight: dense ? RbSize.chipHeightDense : RbSize.chipHeight,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: dense ? space.sm : space.md,
        vertical: dense ? space.xs / 2 : space.xs,
      ),
      decoration: BoxDecoration(
        color: selected
            ? colors.soft
            : background ?? (outlined ? colors.card : colors.surfaceAlt),
        borderRadius: RbRadius.pill,
        border: selected && !borderless
            ? Border.all(
                color: colors.primary,
                width: outlined
                    ? RbSize.borderWidth
                    : RbSize.borderWidthSelected,
              )
            : (outlined ? Border.all(color: colors.hairline) : null),
      ),
      child: AnimatedSize(
        duration: RbMotion.resolve(context, RbMotion.normal),
        curve: RbMotion.appear,
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (leading != null) ...<Widget>[
              Icon(
                leading,
                size: dense ? RbSize.iconTiny : RbSize.iconSmall,
                color: ink,
              ),
              SizedBox(width: space.xs),
            ],
            Flexible(
              child: Text(
                label,
                style: (dense ? text.caption : text.small).copyWith(
                  color: ink,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (tap == null) {
      return Semantics(
        container: true,
        label: semanticsLabel ?? label,
        excludeSemantics: true,
        child: pill,
      );
    }

    return Semantics(
      button: true,
      selected: selected,
      label: semanticsLabel ?? label,
      excludeSemantics: true,
      // Aksi ketuk eksplisit: `excludeSemantics` membuang aksi milik InkWell,
      // padahal Switch Access dan Voice Access membutuhkannya.
      onTap: tap,
      child: InkWell(
        onTap: tap,
        borderRadius: RbRadius.pill,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
          child: Center(widthFactor: 1, child: pill),
        ),
      ),
    );
  }
}
