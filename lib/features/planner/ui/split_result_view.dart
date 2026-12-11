import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/features/planner/data/split_result.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Usulan pembagian, hanya baca. Belum membuat tugas apa pun (RULE-P081).
// TODO(TASK-P051): ganti dengan pratinjau yang dapat diedit (`DayPlanCard`).
class SplitResultView extends StatelessWidget {
  const SplitResultView({
    required this.result,
    required this.onEdit,
    super.key,
  });

  final SplitResult result;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final text = context.rbText;
    final space = context.rbSpace;

    return ListView(
      padding: EdgeInsets.all(space.screenPadding),
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(AppTexts.splitPreviewTitle, style: text.h2),
        ),
        SizedBox(height: space.xs),
        Text(AppTexts.splitMethodNote, style: text.small),
        SizedBox(height: space.sm),
        if (result.aiText)
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppChip(label: AppTexts.splitAiLabel, icon: RbIcons.ai),
          )
        else
          Text(AppTexts.splitFallbackNote, style: text.body),
        SizedBox(height: space.lg),
        for (final SplitItem item in result.items)
          Padding(
            padding: EdgeInsets.only(bottom: space.cardGap),
            child: SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    AppTexts.splitDayMeta(
                      TaskLabels.fullDate(item.date),
                      item.portionPercent,
                      item.minutes,
                    ),
                    style: text.small,
                  ),
                  SizedBox(height: space.xs),
                  Text(item.title, style: text.h3),
                  if (item.description.isNotEmpty) ...<Widget>[
                    SizedBox(height: space.xs),
                    Text(item.description, style: text.body),
                  ],
                ],
              ),
            ),
          ),
        if (result.skippedDates.isNotEmpty)
          Text(
            AppTexts.splitSkippedCount(result.skippedDates.length),
            style: text.small,
          ),
        SizedBox(height: space.lg),
        Text(AppTexts.splitApplyLater, style: text.small),
        SizedBox(height: space.md),
        OutlinedButton(
          key: const Key('split_edit'),
          onPressed: onEdit,
          child: const Text(AppTexts.splitEditInput),
        ),
      ],
    );
  }
}
