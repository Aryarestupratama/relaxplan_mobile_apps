import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';

/// Centang yang tergambar bertahap (TASK-P144). Garis digambar dengan
/// `PathMetric.extractPath`; haptic ringan setelah selesai.
///
/// Pengurangan gerak: langsung tampil utuh, tanpa haptic. [onCompleted]
/// tetap dipanggil. Beri [semanticsLabel] bila centang membawa makna
/// (mis. "Selesai"); tanpa label, centang dianggap dekoratif.
class DrawnCheck extends StatefulWidget {
  const DrawnCheck({
    super.key,
    this.size = 24,
    this.color,
    this.delay = Duration.zero,
    this.duration = RbMotion.drawnCheck,
    this.haptic = true,
    this.semanticsLabel,
    this.onCompleted,
  });

  final double size;

  /// Bawaan: `primary` tema.
  final Color? color;
  final Duration delay;
  final Duration duration;

  /// Matikan untuk centang yang tampil statis (mis. baris yang sudah selesai).
  final bool haptic;
  final String? semanticsLabel;
  final VoidCallback? onCompleted;

  @override
  State<DrawnCheck> createState() => _DrawnCheckState();
}

class _DrawnCheckState extends State<DrawnCheck>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  Timer? _delayTimer;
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
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          widget.onCompleted?.call();
        }
      });
      return;
    }
    _controller.addStatusListener(_onStatus);
    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      _delayTimer = Timer(widget.delay, () {
        if (mounted) {
          _controller.forward();
        }
      });
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) {
      return;
    }
    if (widget.haptic) {
      HapticFeedback.lightImpact();
    }
    widget.onCompleted?.call();
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color color = widget.color ?? context.rbColors.primary;
    final Widget check = SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, Widget? _) => CustomPaint(
          painter: DrawnCheckPainter(
            progress: RbMotion.appear.transform(_controller.value),
            color: color,
          ),
        ),
      ),
    );
    final String? label = widget.semanticsLabel;
    if (label == null) {
      return ExcludeSemantics(child: check);
    }
    return Semantics(
      label: label,
      image: true,
      excludeSemantics: true,
      child: check,
    );
  }
}

/// Pelukis centang; [progress] 0..1 = bagian garis yang sudah tergambar.
class DrawnCheckPainter extends CustomPainter {
  const DrawnCheckPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) {
      return;
    }
    final double w = size.width;
    final double h = size.height;
    final Path path = Path()
      ..moveTo(w * 0.22, h * 0.54)
      ..lineTo(w * 0.43, h * 0.74)
      ..lineTo(w * 0.80, h * 0.32);
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.shortestSide * 0.11
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final metric = path.computeMetrics().first;
    final double fraction = progress.clamp(0.0, 1.0).toDouble();
    canvas.drawPath(metric.extractPath(0, metric.length * fraction), paint);
  }

  @override
  bool shouldRepaint(DrawnCheckPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
