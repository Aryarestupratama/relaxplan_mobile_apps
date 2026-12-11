import 'package:flutter/material.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/features/planner/data/split_result.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Kartu satu hari pada pratinjau Bagi dengan AI (CMP-P12): tanggal dan
/// estimasi menit, porsi dengan stepper, judul dan deskripsi, lalu
/// "Pindahkan ke hari lain" dan "Hapus hari". Tanpa jam dan tanpa chip
/// "Bentrok" (Design A-DP2).
class DayPlanCard extends StatelessWidget {
  const DayPlanCard({
    required this.index,
    required this.item,
    required this.canStepUp,
    required this.canStepDown,
    required this.canRemove,
    required this.onStep,
    required this.onMove,
    required this.onRemove,
    super.key,
  });

  final int index;
  final SplitItem item;
  final bool canStepUp;
  final bool canStepDown;
  final bool canRemove;

  /// Perubahan porsi dalam titik persen (negatif untuk mengurangi).
  final ValueChanged<int> onStep;
  final VoidCallback onMove;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final text = context.rbText;
    final space = context.rbSpace;
    final String date = TaskLabels.fullDate(item.date);

    return SurfaceCard(
      key: Key('split_day_$index'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  AppTexts.splitDayMeta(date, item.minutes),
                  style: text.small,
                ),
              ),
              IconButton(
                key: Key('split_step_down_$index'),
                tooltip: AppTexts.splitStepDown(date),
                icon: const Icon(RbIcons.minus),
                onPressed: canStepDown
                    ? () => onStep(-AppConstants.splitPortionStep)
                    : null,
              ),
              Semantics(
                liveRegion: true,
                child: Text(
                  AppTexts.splitPortionValue(item.portionPercent),
                  key: Key('split_portion_$index'),
                  style: text.h3,
                ),
              ),
              IconButton(
                key: Key('split_step_up_$index'),
                tooltip: AppTexts.splitStepUp(date),
                icon: const Icon(RbIcons.add),
                onPressed: canStepUp
                    ? () => onStep(AppConstants.splitPortionStep)
                    : null,
              ),
            ],
          ),
          SizedBox(height: space.xs),
          Text(item.title, style: text.h3),
          if (item.description.isNotEmpty) ...<Widget>[
            SizedBox(height: space.xs),
            Text(item.description, style: text.body),
          ],
          SizedBox(height: space.sm),
          Wrap(
            spacing: space.sm,
            children: <Widget>[
              TextButton.icon(
                key: Key('split_move_$index'),
                onPressed: onMove,
                icon: const Icon(RbIcons.calendar),
                label: const Text(AppTexts.splitMoveDay),
              ),
              if (canRemove)
                TextButton.icon(
                  key: Key('split_remove_$index'),
                  onPressed: onRemove,
                  icon: const Icon(RbIcons.delete),
                  label: const Text(AppTexts.splitRemoveDay),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
