import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';

/// Gerak naik-turun berbentuk sinus (TASK-P144). Loop tak hingga: hanya
/// dipakai di tempat yang sudah ditetapkan (OQ-P144), dan dihentikan lewat
/// [enabled]. Ticker berhenti sendiri saat halaman tidak terlihat
/// (`TickerMode`). Pengurangan gerak: diam di tempat.
class Floating extends StatefulWidget {
  const Floating({
    super.key,
    required this.child,
    this.amplitude = 4,
    this.period = const Duration(milliseconds: 3200),
    this.enabled = true,
  });

  final Widget child;

  /// Simpangan naik dan turun, dalam dp.
  final double amplitude;
  final Duration period;

  /// False menghentikan gerak dan mengembalikan [child] ke posisi awal.
  final bool enabled;

  @override
  State<Floating> createState() => _FloatingState();
}

class _FloatingState extends State<Floating>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.period,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(Floating oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.period != widget.period) {
      _controller.duration = widget.period;
      if (_controller.isAnimating) {
        _controller.repeat();
      }
    }
    _sync();
  }

  void _sync() {
    final bool run = widget.enabled && !RbMotion.reduced(context);
    if (run) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (BuildContext context, Widget? child) {
          final double dy =
              -math.sin(_controller.value * 2 * math.pi) * widget.amplitude;
          return Transform.translate(offset: Offset(0, dy), child: child);
        },
      ),
    );
  }
}
