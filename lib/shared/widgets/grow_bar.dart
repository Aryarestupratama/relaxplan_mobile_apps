import 'package:flutter/widgets.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';

/// Batang grafik tumbuh dari bawah sekali saat pertama tampil.
class GrowBar extends StatelessWidget {
  const GrowBar({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween<double>(begin: 0, end: 1),
    duration: RbMotion.resolve(context, RbMotion.slow),
    curve: RbMotion.appear,
    child: child,
    builder: (BuildContext context, double t, Widget? child) =>
        Transform.scale(
          scaleY: t,
          alignment: Alignment.bottomCenter,
          child: child,
        ),
  );
}
