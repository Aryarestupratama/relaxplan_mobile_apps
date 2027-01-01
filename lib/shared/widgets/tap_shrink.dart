import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';

/// Tombol mengecil halus selama ditekan.
class TapShrink extends StatefulWidget {
  const TapShrink({required this.child, super.key});
  final Widget child;

  @override
  State<TapShrink> createState() => _TapShrinkState();
}

class _TapShrinkState extends State<TapShrink> {
  bool _down = false;
  void _set(bool v) {
    if (mounted && v != _down) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _set(true),
    onPointerUp: (_) => _set(false),
    onPointerCancel: (_) => _set(false),
    child: AnimatedScale(
      scale: _down && !RbMotion.reduced(context) ? 0.97 : 1,
      duration: RbMotion.resolve(context, RbMotion.fast),
      child: widget.child,
    ),
  );
}
