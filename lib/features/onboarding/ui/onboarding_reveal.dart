import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';

/// Bagian 0..1 dari [t] yang jatuh di antara [begin] dan [end], setelah
/// [curve]. Dipakai ilustrasi Onboarding untuk membagi satu adegan menjadi
/// beberapa gerak berurutan.
double onboardingSpan(
  double t,
  double begin,
  double end, [
  Curve curve = Curves.linear,
]) {
  final double raw = ((t - begin) / (end - begin)).clamp(0.0, 1.0);
  return curve.transform(raw);
}

/// Anak muncul pada rentang [begin]..[end] dari [progress] (adegan satu
/// kali, bukan loop): memudar masuk sambil bergeser [dx], [dy] dp ke
/// posisinya dan membesar dari [scaleFrom]. Pada 1 anak dikembalikan apa
/// adanya tanpa lapisan tambahan.
class OnboardingReveal extends StatelessWidget {
  const OnboardingReveal({
    super.key,
    required this.progress,
    required this.begin,
    required this.end,
    required this.child,
    this.dx = 0,
    this.dy = 14,
    this.scaleFrom = 1,
    this.curve = RbMotion.appear,
  });

  final Animation<double> progress;
  final double begin;
  final double end;
  final Widget child;
  final double dx;
  final double dy;
  final double scaleFrom;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: progress,
      child: child,
      builder: (BuildContext context, Widget? child) {
        final double raw = onboardingSpan(progress.value, begin, end);
        if (raw >= 1) {
          return child!;
        }
        final double p = curve.transform(raw);
        final double fade = onboardingSpan(
          progress.value,
          begin,
          begin + (end - begin) * 0.6,
          Curves.easeOut,
        );
        return Opacity(
          opacity: fade,
          child: Transform.translate(
            offset: Offset(dx * (1 - p), dy * (1 - p)),
            child: Transform.scale(
              scale: scaleFrom + (1 - scaleFrom) * p,
              child: child,
            ),
          ),
        );
      },
    );
  }
}
