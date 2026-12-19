import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';

/// Cincin progres bergaya lembut (TASK-P144): lintasan `soft`, isian
/// `primary`, ujung bulat. Melengkapi `ProgressRing`, tidak
/// menggantikannya. Tidak beranimasi sendiri: pemanggil memberi
/// [progress] (mis. lewat `TweenAnimationBuilder`).
///
/// Beri [semanticsLabel] (mis. "16 menit tersisa"); isi [child] dibaca
/// lewat label itu.
class SoftRing extends StatelessWidget {
  const SoftRing({
    super.key,
    required this.progress,
    this.stroke = 10,
    this.size = 120,
    this.child,
    this.semanticsLabel,
    this.trackColor,
    this.progressColor,
  });

  /// Bagian terisi, 0..1.
  final double progress;
  final double stroke;
  final double size;
  final Widget? child;
  final String? semanticsLabel;

  /// Bawaan `soft`; ganti untuk peralihan warna (`Color.lerp`).
  final Color? trackColor;

  /// Bawaan `primary`.
  final Color? progressColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final Widget ring = SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: SoftRingPainter(
          progress: progress.clamp(0.0, 1.0).toDouble(),
          stroke: stroke,
          trackColor: trackColor ?? colors.soft,
          progressColor: progressColor ?? colors.primary,
        ),
        child: child == null
            ? null
            : Padding(
                padding: EdgeInsets.all(stroke),
                child: Center(child: child),
              ),
      ),
    );
    final String? label = semanticsLabel;
    if (label == null) {
      return ring;
    }
    return Semantics(
      container: true,
      label: label,
      excludeSemantics: true,
      child: ring,
    );
  }
}

class SoftRingPainter extends CustomPainter {
  const SoftRingPainter({
    required this.progress,
    required this.stroke,
    required this.trackColor,
    required this.progressColor,
  });

  final double progress;
  final double stroke;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = (Offset.zero & size).deflate(stroke / 2);
    final Paint track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(rect, 0, 2 * math.pi, false, track);
    if (progress <= 0) {
      return;
    }
    final Paint fill = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * progress, false, fill);
  }

  @override
  bool shouldRepaint(SoftRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.stroke != stroke ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.progressColor != progressColor;
}
