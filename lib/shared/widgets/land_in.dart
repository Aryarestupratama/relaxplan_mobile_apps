import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';

/// Anak "mendarat" satu kali (TASK-P149): membesar 0,7 ke 1 dengan
/// `RbMotion.land` sambil memudar masuk. Bukan loop. Pengurangan gerak:
/// langsung tampil utuh.
class LandIn extends StatefulWidget {
  const LandIn({
    super.key,
    required this.child,
    this.duration = RbMotion.appearLong,
  });

  final Widget child;
  final Duration duration;

  @override
  State<LandIn> createState() => _LandInState();
}

class _LandInState extends State<LandIn> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      return;
    }
    _started = true;
    if (RbMotion.reduced(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller.drive(
        CurveTween(curve: const Interval(0, 0.6, curve: Curves.easeOut)),
      ),
      child: ScaleTransition(
        scale: _controller.drive(
          Tween<double>(
            begin: 0.7,
            end: 1,
          ).chain(CurveTween(curve: RbMotion.land)),
        ),
        child: widget.child,
      ),
    );
  }
}
