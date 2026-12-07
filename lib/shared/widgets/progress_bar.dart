import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Bilah progres tipis berujung bulat. Nilainya juga tersedia sebagai label
/// pembaca layar ([semanticsLabel]) karena warna saja bukan makna (RULE-P052).
class ProgressBar extends StatelessWidget {
  const ProgressBar({
    super.key,
    required this.value,
    required this.semanticsLabel,
  });

  /// Bagian terisi, 0..1.
  final double value;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;

    return Semantics(
      container: true,
      label: semanticsLabel,
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: RbRadius.pill,
        child: LinearProgressIndicator(
          value: value.clamp(0.0, 1.0).toDouble(),
          minHeight: RbSize.progressBarHeight,
          backgroundColor: colors.surfaceAlt,
          color: colors.primary,
        ),
      ),
    );
  }
}
