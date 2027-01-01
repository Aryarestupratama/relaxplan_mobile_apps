import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';

/// Anak "bernapas" pelan (TASK-P147): membesar dan mengecil sedikit dengan
/// `RbMotion.loop`. Loop tak hingga ke-2 (OQ-P144); hanya dipakai di cincin
/// timer Fokus yang berjalan dan dihentikan lewat [enabled]. Ticker berhenti
/// sendiri saat halaman tidak terlihat (`TickerMode`). Pengurangan gerak:
/// diam di ukuran asli.
class Breathing extends StatefulWidget {
  const Breathing({
    super.key,
    required this.child,
    this.amount = 0.025,
    this.period = const Duration(milliseconds: 4000),
    this.enabled = true,
    this.cycles,
  });

  final Widget child;

  /// Selisih skala dari 1 pada napas penuh (0,025 = 2,5%).
  final double amount;

  /// Satu napas masuk lalu keluar.
  final Duration period;

  /// False menghentikan gerak dan mengembalikan [child] ke ukuran asli.
  final bool enabled;

  /// Berhenti setelah sekian siklus; `null` berarti terus berulang.
  final int? cycles;

  @override
  State<Breathing> createState() => _BreathingState();
}

class _BreathingState extends State<Breathing>
    with SingleTickerProviderStateMixin {
  /// Agar siklus terbatas tidak diulang saat rebuild.
  bool _started = false;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.period ~/ 2,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(Breathing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.period != widget.period) {
      _controller.duration = widget.period ~/ 2;
    }
    _sync();
  }

  void _sync() {
    final bool run = widget.enabled && !RbMotion.reduced(context);
    if (run) {
      final int? cycles = widget.cycles;
      if (!_controller.isAnimating && (cycles == null || !_started)) {
        _started = true;
        _controller.repeat(
          reverse: true,
          count: cycles == null ? null : cycles * 2,
        );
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
      child: ScaleTransition(
        scale: _controller.drive(
          Tween<double>(
            begin: 1,
            end: 1 + widget.amount,
          ).chain(CurveTween(curve: RbMotion.loop)),
        ),
        child: widget.child,
      ),
    );
  }
}
