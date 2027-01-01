import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Bilah progres tipis berujung bulat. Nilainya juga tersedia sebagai label
/// pembaca layar ([semanticsLabel]) karena warna saja bukan makna (RULE-P052).
class ProgressBar extends StatelessWidget {
  const ProgressBar({
    super.key,
    required this.value,
    required this.semanticsLabel,
    this.trackColor,
  });

  /// Bagian terisi, 0..1.
  final double value;
  final String semanticsLabel;

  /// Mengganti warna lintasan (bawaan `surfaceAlt`).
  final Color? trackColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;

    return Semantics(
      container: true,
      label: semanticsLabel,
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: RbRadius.pill,
        // Tanpa `begin`: tampilan pertama langsung di nilainya; hanya
        // perubahan berikutnya yang bergerak (P150).
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: value.clamp(0.0, 1.0).toDouble()),
          duration: RbMotion.resolve(context, RbMotion.fill),
          curve: RbMotion.curve,
          builder: (BuildContext context, double animated, Widget? _) =>
              LinearProgressIndicator(
                value: animated,
                minHeight: RbSize.progressBarHeight,
                backgroundColor: trackColor ?? colors.surfaceAlt,
                color: colors.primary,
              ),
        ),
      ),
    );
  }
}
