import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_shadow.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/focus/ui/focus_labels.dart';

/// Cincin timer sesi fokus (SCR-P28): isian bertambah seiring waktu berjalan
/// dan sisa waktu `mm:ss` di tengah. Pembaca layar hanya mendapat sisa menit
/// (bukan tiap detik) supaya tidak berisik; teks dan cincin saling
/// melengkapi (RULE-P052, RULE-P055).
class FocusTimerDial extends StatelessWidget {
  const FocusTimerDial({
    super.key,
    required this.remaining,
    required this.plannedSeconds,
    this.footer,
    this.caption,
    this.fullRing = false,
    this.showKnob = false,
    this.depleting = false,
    this.track,
    this.compact = false,
    this.plate = false,
  });

  /// Cakram putih berbayang di belakang cincin (siap mulai dan berjalan).
  final bool plate;

  final Duration remaining;
  final int plannedSeconds;

  /// Widget di bawah angka waktu (mis. chip "+5 menit" di layar siap mulai).
  final Widget? footer;

  /// Teks kecil di bawah angka waktu (mis. "tersisa" di layar berjalan).
  final String? caption;

  /// Cincin terisi penuh (layar siap mulai, mockup 17) alih-alih mengikuti
  /// waktu yang berjalan.
  final bool fullRing;

  /// Titik di ujung busur (layar berjalan, mockup 18).
  final bool showKnob;

  /// Busur menunjukkan sisa waktu dan menyusut (istirahat, mockup 19);
  /// bawaannya menunjukkan waktu yang sudah berjalan dan bertambah.
  final bool depleting;

  /// Warna lintasan; bawaan `border` (putih di atas panel mint).
  final Color? track;

  /// Cincin kecil di atas panel Detail tugas (mockup 24).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final int plannedMs = plannedSeconds * Duration.millisecondsPerSecond;
    final double progress = _progress(plannedMs);
    final Widget? extra = footer;
    final String? note = caption;

    final Widget ring = SizedBox(
      width: compact ? RbSize.focusDialCompact : RbSize.focusDial,
      height: compact ? RbSize.focusDialCompact : RbSize.focusDial,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          // Busur bergerak linear selama satu detik menuju nilai ketukan
          // berikutnya, jadi tampak mengalir (TASK-P147). Nilai tetap dari
          // `endAt - now`; pengurangan gerak: melompat per detik.
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: progress),
            duration: RbMotion.resolve(context, RbMotion.dialTick),
            builder: (BuildContext context, double value, Widget? _) =>
                SizedBox.expand(
                  child: CustomPaint(
                    painter: _RingPainter(
                      progress: value,
                      track: track ?? colors.border,
                      arc: colors.primary,
                      knobBorder: colors.card,
                      showKnob: showKnob && !fullRing,
                      stroke: compact
                          ? RbSize.focusDialStrokeCompact
                          : RbSize.focusDialStroke,
                    ),
                  ),
                ),
          ),
          Padding(
            padding: EdgeInsets.all(
              compact ? context.rbSpace.md : context.rbSpace.xl,
            ),
            // Hanya angka yang diperkecil bila tidak muat (teks sistem besar);
            // kontrol di bawahnya tetap berukuran asli supaya area
            // sentuhnya tidak menyusut di bawah 48dp (RULE-P055).
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    FocusLabels.clock(remaining),
                    style: compact ? text.h2 : text.timer,
                  ),
                ),
                if (note != null)
                  Text(
                    note,
                    style: text.small.copyWith(color: colors.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                ?extra,
              ],
            ),
          ),
        ],
      ),
    );

    final Widget dial = plate
        ? DecoratedBox(
            decoration: BoxDecoration(
              color: colors.card,
              shape: BoxShape.circle,
              boxShadow: RbShadow.panel(colors),
            ),
            child: Padding(
              padding: EdgeInsets.all(context.rbSpace.md),
              child: ring,
            ),
          )
        : ring;

    // Dengan footer ada kontrol di dalam cincin, jadi cincin tidak dijadikan
    // satu teks semantik agar kontrolnya tetap dapat dijangkau pembaca layar.
    if (extra != null) {
      return dial;
    }
    return Semantics(
      container: true,
      label: AppTexts.focusRemainingSemantics(remaining.inMinutes),
      excludeSemantics: true,
      child: dial,
    );
  }

  double _progress(int plannedMs) {
    if (fullRing) {
      return 1;
    }
    if (plannedMs <= 0) {
      return 0;
    }
    final double left = remaining.inMilliseconds / plannedMs;
    return (depleting ? left : 1 - left).clamp(0.0, 1.0).toDouble();
  }
}

/// Lintasan, busur berujung bulat dari jam 12 searah jarum jam, dan (opsional)
/// titik di ujung busur.
class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.track,
    required this.arc,
    required this.knobBorder,
    required this.showKnob,
    required this.stroke,
  });

  final double progress;
  final Color track;
  final Color arc;
  final Color knobBorder;
  final bool showKnob;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double radius = (math.min(size.width, size.height) - stroke) / 2;
    final Rect rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = track,
    );
    if (progress <= 0) {
      return;
    }
    const double start = -math.pi / 2;
    final double sweep = 2 * math.pi * progress;
    canvas.drawArc(
      rect,
      start,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = arc,
    );
    if (showKnob && progress < 1) {
      final double angle = start + sweep;
      final Offset knob = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      final double r = stroke;
      canvas.drawCircle(knob, r, Paint()..color = knobBorder);
      canvas.drawCircle(knob, r - RbSize.focusKnobBorder, Paint()..color = arc);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) {
    return old.progress != progress ||
        old.track != track ||
        old.arc != arc ||
        old.knobBorder != knobBorder ||
        old.showKnob != showKnob ||
        old.stroke != stroke;
  }
}
