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
  });

  final Duration remaining;
  final int plannedSeconds;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final int plannedMs = plannedSeconds * Duration.millisecondsPerSecond;
    final double progress = plannedMs <= 0
        ? 0
        : (1 - remaining.inMilliseconds / plannedMs).clamp(0.0, 1.0).toDouble();

    return Semantics(
      container: true,
      label: AppTexts.focusRemainingSemantics(remaining.inMinutes),
      excludeSemantics: true,
      child: SizedBox(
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
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(FocusLabels.clock(remaining), style: text.timer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
