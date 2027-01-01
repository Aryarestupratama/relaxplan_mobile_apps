import 'package:flutter/widgets.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';

/// Mengecil halus ke 0,97 selama ditekan. Pasang [ValueChanged] dari
/// [builder] ke `InkWell.onHighlightChanged`, agar guliran tidak ikut
/// mengecilkan dan ketukan tidak tertunda.
class PressScale extends StatefulWidget {
  const PressScale({required this.builder, super.key});

  final Widget Function(BuildContext context, ValueChanged<bool> onPressed)
  builder;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  void _set(bool value) {
    if (mounted && value != _pressed) {
      setState(() => _pressed = value);
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: _pressed && !RbMotion.reduced(context) ? 0.97 : 1,
    duration: RbMotion.resolve(context, RbMotion.fast),
    curve: RbMotion.appear,
    child: widget.builder(context, _set),
  );
}
