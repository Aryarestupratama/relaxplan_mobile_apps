import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Cincin progres (CMP-P05): lintasan `border`, isian `primary`, dan
/// persentase di tengah. Nilainya juga ada sebagai [semanticsLabel] dan
/// selalu didampingi teks oleh pemanggil (RULE-P052).
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    required this.percent,
    required this.semanticsLabel,
    this.trackColor,
  });

  final Color? trackColor;

  /// Bagian terisi, 0..1.
  final double value;

  /// Persentase yang ditulis di tengah cincin.
  final int percent;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;

    final double target = value.clamp(0.0, 1.0).toDouble();

    // Tanpa `begin`: tampil langsung, lalu bergerak dari nilai lama ke baru.
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: target),
      duration: RbMotion.resolve(context, RbMotion.slow),
      curve: RbMotion.appear,
      builder: (BuildContext context, double t, Widget? _) {
        return Semantics(
          container: true,
          label: semanticsLabel,
          excludeSemantics: true,
          child: SizedBox(
            width: RbSize.progressRing,
            height: RbSize.progressRing,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: t,
                    strokeWidth: RbSize.progressRingStroke,
                    backgroundColor: trackColor ?? colors.border,
                    color: colors.primary,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(context.rbSpace.md),
                  // Persentase tetap muat saat teks sistem diperbesar.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${t == target ? percent : (t * 100).round()}%',
                      style: text.small.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
