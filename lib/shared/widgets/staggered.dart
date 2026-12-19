import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';

/// Anak-anak muncul bergantian (TASK-P144): satu controller, tiap anak
/// punya `Interval(i * 0.12, i * 0.12 + 0.4)` untuk fade dan geser naik
/// [offset] dp. Jumlah anak lebih dari enam dirapatkan agar semuanya
/// selesai dalam [duration]. Putar ulang dengan mengganti `key`.
///
/// Pengurangan gerak: semua anak langsung tampil.
class Staggered extends StatefulWidget {
  const Staggered({
    super.key,
    required this.children,
    this.offset = 10,
    this.duration = const Duration(milliseconds: 1000),
    this.crossAxisAlignment = CrossAxisAlignment.start,
    this.mainAxisSize = MainAxisSize.min,
  });

  final List<Widget> children;

  /// Geser naik awal, 8 sampai 12 dp.
  final double offset;

  /// Lama seluruh rangkaian; satu anak memakai 40% darinya.
  final Duration duration;
  final CrossAxisAlignment crossAxisAlignment;
  final MainAxisSize mainAxisSize;

  @override
  State<Staggered> createState() => _StaggeredState();
}

class _StaggeredState extends State<Staggered>
    with SingleTickerProviderStateMixin {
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
    final int count = widget.children.length;
    if (RbMotion.reduced(context)) {
      return Column(
        mainAxisSize: widget.mainAxisSize,
        crossAxisAlignment: widget.crossAxisAlignment,
        children: widget.children,
      );
    }
    final double step = count <= 1 ? 0 : math.min(0.12, 0.6 / (count - 1));
    return Column(
      mainAxisSize: widget.mainAxisSize,
      crossAxisAlignment: widget.crossAxisAlignment,
      children: <Widget>[
        for (int i = 0; i < count; i++)
          AnimatedBuilder(
            animation: _controller,
            child: widget.children[i],
            builder: (BuildContext context, Widget? child) {
              final double t = Interval(
                i * step,
                i * step + 0.4,
                curve: RbMotion.appear,
              ).transform(_controller.value);
              return Opacity(
                opacity: t,
                child: Transform.translate(
                  offset: Offset(0, (1 - t) * widget.offset),
                  child: child,
                ),
              );
            },
          ),
      ],
    );
  }
}
