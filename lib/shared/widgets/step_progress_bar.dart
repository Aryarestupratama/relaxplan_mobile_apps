import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Penanda langkah berupa segmen sama lebar (CMP-P17 varian segmen, mockup
/// 9): segmen sampai [step] berwarna `primary`, sisanya `border`. Pembaca
/// layar mendengar "Langkah n dari N"; segmennya sendiri disembunyikan.
class StepProgressBar extends StatelessWidget {
  const StepProgressBar({super.key, required this.step, required this.count});

  /// Langkah aktif, mulai dari 1.
  final int step;
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    return Semantics(
      label: AppTexts.pageIndicatorLabel(step, count),
      excludeSemantics: true,
      child: Row(
        children: <Widget>[
          for (int i = 1; i <= count; i++) ...<Widget>[
            if (i > 1) SizedBox(width: space.xs),
            Expanded(
              child: Container(
                key: Key('step_segment_$i'),
                height: RbSize.stepSegmentHeight,
                decoration: BoxDecoration(
                  color: i <= step ? colors.primary : colors.border,
                  borderRadius: RbRadius.pill,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
