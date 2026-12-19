import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/planner/state/split_minutes_suggestion.dart';
import 'package:relaxplan/features/planner/ui/split_shortfall_card.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';

/// Keterangan di bawah "Waktu per hari" bila tugas punya estimasi (FR-P012a,
/// mockup 2026-12-19): "Disarankan dari estimasi" dengan chip estimasi, atau
/// "Kamu ubah sendiri" dengan "Kembalikan ke saran"; lalu baris "cukup" atau
/// kartu peringatan dengan "Pakai ...". Seluruhnya dihitung di perangkat.
class SplitEstimateHint extends StatelessWidget {
  const SplitEstimateHint({
    required this.status,
    required this.minutes,
    required this.onUseSuggested,
    super.key,
  });

  final SplitEstimateStatus status;

  /// Waktu per hari saat ini.
  final int minutes;
  final VoidCallback onUseSuggested;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final int? suggested = status.suggestedMinutes;
    final int? plan = status.planMinutes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(height: space.sm),
        if (!status.edited)
          Wrap(
            key: const Key('split_estimate_suggested'),
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: space.sm,
            runSpacing: space.xs,
            children: <Widget>[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const ExcludeSemantics(
                    child: Icon(RbIcons.info, size: RbSize.iconSmall),
                  ),
                  SizedBox(width: space.xs),
                  Text(AppTexts.splitEstimateSuggested, style: text.small),
                ],
              ),
              AppChip(
                label: AppTexts.splitEstimateChip(
                  TaskLabels.estimate(status.estimateMinutes),
                ),
                background: colors.softLavender,
                dense: true,
              ),
            ],
          )
        else ...<Widget>[
          Row(
            key: const Key('split_estimate_edited'),
            children: <Widget>[
              const ExcludeSemantics(
                child: Icon(RbIcons.edit, size: RbSize.iconSmall),
              ),
              SizedBox(width: space.xs),
              Text(AppTexts.splitMinutesEdited, style: text.small),
            ],
          ),
          if (suggested != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                key: const Key('split_estimate_restore'),
                style: TextButton.styleFrom(
                  foregroundColor: colors.primary,
                  textStyle: text.button,
                  minimumSize: const Size(0, RbSize.touchTarget),
                  padding: EdgeInsets.zero,
                ),
                onPressed: onUseSuggested,
                child: const Text(AppTexts.splitMinutesRestore),
              ),
            ),
        ],
        if (status.enough && plan != null) ...<Widget>[
          SizedBox(height: space.xs),
          Semantics(
            liveRegion: true,
            container: true,
            child: Row(
              key: const Key('split_plan_enough'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                ExcludeSemantics(
                  child: Icon(
                    RbIcons.check,
                    size: RbSize.iconSmall,
                    color: colors.success,
                  ),
                ),
                SizedBox(width: space.xs),
                Expanded(
                  child: Text(
                    AppTexts.splitPlanEnough(plan),
                    style: text.small,
                  ),
                ),
              ],
            ),
          ),
        ],
        if (status.short && plan != null) ...<Widget>[
          SizedBox(height: space.sm),
          SplitShortfallCard(
            key: const Key('split_shortfall_card'),
            planMinutes: plan,
            estimateMinutes: status.estimateMinutes,
            actionKey: const Key('split_shortfall_use'),
            actionLabel: suggested != null && suggested != minutes
                ? AppTexts.splitShortfallUse(TaskLabels.estimate(suggested))
                : null,
            onAction: suggested != null && suggested != minutes
                ? onUseSuggested
                : null,
          ),
        ],
      ],
    );
  }
}
