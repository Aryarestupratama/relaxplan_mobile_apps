import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Pil di bar atas layar Fokus berjalan (mockup 18, ikon gelombang dan
/// "Fokus · Sesi n dari m") dan layar istirahat (mockup 19, tanpa ikon,
/// "Istirahat singkat · 5 menit"). Hanya penanda (bukan kontrol); mengecil
/// bila teks sistem besar supaya tidak meluap dari bar atas.
class FocusSessionChip extends StatelessWidget {
  const FocusSessionChip({
    super.key,
    required this.label,
    this.icon,
    this.background,
  });

  final String label;
  final IconData? icon;

  /// Latar pil; bawaan `surfaceAlt`.
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: space.md,
          vertical: space.xs,
        ),
        decoration: BoxDecoration(
          color: background ?? colors.surfaceAlt,
          borderRadius: RbRadius.pill,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: RbSize.iconSmall, color: colors.primary),
              SizedBox(width: space.xs),
            ],
            Text(
              label,
              style: text.small.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
