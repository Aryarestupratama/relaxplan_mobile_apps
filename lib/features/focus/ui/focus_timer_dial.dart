import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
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
    this.fullRing = false,
  });

  final Duration remaining;
  final int plannedSeconds;

  /// Widget di bawah angka waktu (mis. chip "+5 menit" di layar siap mulai).
  final Widget? footer;

  /// Cincin terisi penuh (layar siap mulai, mockup 17) alih-alih mengikuti
  /// waktu yang berjalan.
  final bool fullRing;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final int plannedMs = plannedSeconds * Duration.millisecondsPerSecond;
    final double progress = _progress(plannedMs);
    final Widget? extra = footer;

    final Widget dial = SizedBox(
      width: RbSize.focusDial,
      height: RbSize.focusDial,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: RbSize.focusDialStroke,
              backgroundColor: colors.border,
              color: colors.primary,
            ),
          ),
          Padding(
            padding: EdgeInsets.all(context.rbSpace.xl),
            // Hanya angka yang diperkecil bila tidak muat (teks sistem besar);
            // kontrol di bawahnya tetap berukuran asli supaya area
            // sentuhnya tidak menyusut di bawah 48dp (RULE-P055).
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(FocusLabels.clock(remaining), style: text.timer),
                ),
                ?extra,
              ],
            ),
          ),
        ],
      ),
    );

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
    final double elapsed = 1 - remaining.inMilliseconds / plannedMs;
    return elapsed.clamp(0.0, 1.0).toDouble();
  }
}
