import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Donat per kategori, dipakai Rekap minggu dan Bagikan rekap.
class DonutPainter extends CustomPainter {
  const DonutPainter({
    required this.values,
    required this.fills,
    required this.track,
    this.progress = 1,
    this.stroke = 24,
    this.outline,
  });

  final List<int> values;
  final List<Color> fills;
  final Color track;

  /// 0 sampai 1: seberapa jauh donat sudah terisi.
  final double progress;

  final double stroke;

  /// Garis tepi tiap segmen, agar segmen terang tetap terlihat di latar putih.
  final Color? outline;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = track;
    final int total = values.fold(0, (a, b) => a + b);
    if (total == 0) {
      canvas.drawArc(rect, 0, 2 * math.pi, false, paint);
      return;
    }
    final double gap = values.length > 1 ? 0.05 : 0;
    double start = -math.pi / 2;
    for (int i = 0; i < values.length; i++) {
      final double sweep = 2 * math.pi * values[i] / total * progress;
      paint.color = fills[math.min(i, fills.length - 1)];
      if (sweep > gap) {
        final double from = start + gap / 2;
        final Color? edge = outline;
        if (edge == null) {
          canvas.drawArc(rect, from, sweep - gap, false, paint);
        } else {
          paint.color = edge;
          canvas.drawArc(rect, from, sweep - gap, false, paint);
          // Isian 1dp lebih sempit di keempat sisi, menyisakan garis tepi.
          final double inset = 2 / rect.width;
          if (sweep - gap > 2 * inset) {
            paint
              ..color = fills[math.min(i, fills.length - 1)]
              ..strokeWidth = stroke - 2;
            canvas.drawArc(
              rect,
              from + inset,
              sweep - gap - 2 * inset,
              false,
              paint,
            );
            paint.strokeWidth = stroke;
          }
        }
      }
      start += 2 * math.pi * values[i] / total;
    }
  }

  @override
  bool shouldRepaint(DonutPainter old) =>
      old.values != values ||
      old.fills != fills ||
      old.track != track ||
      old.progress != progress ||
      old.stroke != stroke ||
      old.outline != outline;
}
