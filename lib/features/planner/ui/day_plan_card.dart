import 'package:flutter/material.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/planner/data/split_result.dart';
import 'package:relaxplan/features/planner/ui/split_labels.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/shared/widgets/round_step_button.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Kartu satu hari pada pratinjau Bagi dengan AI (CMP-P12, mockup 11).
///
/// Tertutup: tanggal dan porsi, perkiraan waktu ("± 2 jam"), judul, dan
/// tombol ubah. Terbuka (tombol ubah ditekan): deskripsi dari AI, stepper
/// porsi, "Pindahkan ke hari lain", dan "Hapus hari". Tanpa jam dan tanpa
/// penanda bentrok (OQ-P42e, OQ-P55).
class DayPlanCard extends StatelessWidget {
  const DayPlanCard({
    required this.index,
    required this.item,
    required this.now,
    required this.expanded,
    required this.onToggle,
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

  /// Untuk menentukan perlu tidaknya tahun pada tanggal.
  final DateTime now;
  final bool expanded;
  final VoidCallback onToggle;
  final bool canStepUp;
  final bool canStepDown;
  final bool canRemove;

  /// Perubahan porsi dalam titik persen (negatif untuk mengurangi).
  final ValueChanged<int> onStep;
  final VoidCallback onMove;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String date = TaskLabels.shortFormDate(item.date, now: now);

    return SurfaceCard(
      key: Key('split_day_$index'),
      borderColor: expanded ? colors.primary : null,
      borderWidth: expanded ? RbSize.borderWidthSelected : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            AppTexts.splitDayMeta(date, item.portionPercent),
                            key: Key('split_meta_$index'),
                            style: text.small.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        SizedBox(width: space.sm),
                        Flexible(
                          child: Text(
                            SplitLabels.approxPrefixed(item.minutes),
                            key: Key('split_approx_$index'),
                            textAlign: TextAlign.end,
                            style: text.small.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: space.xs),
                    Text(
                      item.title,
                      style: text.body.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: Key('split_edit_$index'),
                tooltip: expanded
                    ? AppTexts.splitCloseDay(date)
                    : AppTexts.splitEditDay(date),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: RbSize.touchTarget,
                  minHeight: RbSize.touchTarget,
                ),
                onPressed: onToggle,
                icon: Container(
                  width: RbSize.circleButton,
                  height: RbSize.circleButton,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: expanded ? colors.softLavender : null,
                  ),
                  child: Icon(
                    RbIcons.edit,
                    size: RbSize.iconSmall,
                    color: colors.primary,
                  ),
                ),
              ),
            ],
          ),
          if (expanded) ...<Widget>[
            if (item.description.isNotEmpty) ...<Widget>[
              SizedBox(height: space.xs),
              Text(item.description, style: text.body),
            ],
            SizedBox(height: space.sm),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: space.xs,
              children: <Widget>[
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    RoundStepButton(
                      buttonKey: Key('split_step_down_$index'),
                      tooltip: AppTexts.splitStepDown(date),
                      icon: RbIcons.minus,
                      onPressed: canStepDown
                          ? () => onStep(-AppConstants.splitPortionStep)
                          : null,
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: RbSize.touchTarget,
                      ),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          AppTexts.splitPortionValue(item.portionPercent),
                          key: Key('split_portion_$index'),
                          textAlign: TextAlign.center,
                          style: text.h3,
                        ),
                      ),
                    ),
                    RoundStepButton(
                      buttonKey: Key('split_step_up_$index'),
                      tooltip: AppTexts.splitStepUp(date),
                      icon: RbIcons.add,
                      onPressed: canStepUp
                          ? () => onStep(AppConstants.splitPortionStep)
                          : null,
                    ),
                  ],
                ),
                TextButton(
                  key: Key('split_move_$index'),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(
                      RbSize.touchTarget,
                      RbSize.touchTarget,
                    ),
                  ),
                  onPressed: onMove,
                  child: Text(
                    AppTexts.splitMoveDay,
                    style: text.small.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
            if (canRemove)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  key: Key('split_remove_$index'),
                  onPressed: onRemove,
                  icon: const Icon(RbIcons.delete),
                  label: const Text(AppTexts.splitRemoveDay),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
