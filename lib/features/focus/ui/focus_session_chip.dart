import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Pil di bar atas layar Fokus berjalan (mockup 18): ikon gelombang dan
/// "Fokus · Sesi n dari m". Hanya penanda (bukan kontrol); mengecil bila
/// teks sistem besar supaya tidak meluap dari bar atas.
class FocusSessionChip extends StatelessWidget {
  const FocusSessionChip({
    super.key,
    required this.cycle,
    required this.cycles,
  });

  final int cycle;
  final int cycles;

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
          color: colors.surfaceAlt,
          borderRadius: RbRadius.pill,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(RbIcons.wave, size: RbSize.iconSmall, color: colors.primary),
            SizedBox(width: space.xs),
            Text(
              AppTexts.focusRunningChip(cycle, cycles),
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
