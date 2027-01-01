import 'package:flutter/material.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/planner/data/split_result.dart';
import 'package:relaxplan/features/planner/state/split_conflicts.dart';
import 'package:relaxplan/features/planner/ui/split_labels.dart';
import 'package:relaxplan/features/planner/ui/split_time_field.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/features/tasks/ui/task_reminder_options.dart';
import 'package:relaxplan/shared/widgets/round_step_button.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Satu hari pada garis waktu pratinjau (CMP-P12): tanggal dan jam, judul,
/// porsi, pengingat, penanda bentrok dan tenggat, serta tombol pensil.
class DayPlanCard extends StatelessWidget {
  const DayPlanCard({
    required this.index,
    required this.item,
    required this.now,
    required this.onEdit,
    this.isDeadline = false,
    this.reminderOffsets = const <int>[],
    this.conflict,
    super.key,
  });

  final int index;
  final SplitItem item;
  final DateTime now;
  final VoidCallback onEdit;
  final bool isDeadline;
  final List<int> reminderOffsets;
  final SplitConflict? conflict;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String date = TaskLabels.shortFormDate(item.date, now: now);
    final String? start = item.startTime;
    final String? end = item.endTime;
    final bool timed = start != null && end != null;
    final String detail = timed
        ? '${TaskLabels.time(start)} - ${TaskLabels.time(end)}'
        : SplitLabels.approxPrefixed(item.minutes);
    final TextStyle secondary = text.small.copyWith(
      color: colors.textSecondary,
    );
    final SplitConflict? clash = conflict;

    return Row(
      key: Key('split_day_$index'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (isDeadline) ...<Widget>[
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: space.sm,
                    vertical: space.xs / 2,
                  ),
                  decoration: BoxDecoration(
                    color: colors.softPeach,
                    borderRadius: RbRadius.pill,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        RbIcons.flagFilled,
                        size: RbSize.splitRailIcon,
                        color: colors.previewAlert,
                      ),
                      SizedBox(width: space.xs),
                      Text(
                        AppTexts.splitDeadlineLabel,
                        style: text.small.copyWith(
                          color: colors.previewAlert,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: space.xs),
              ],
              Text(
                AppTexts.splitDayWhen(date, detail),
                key: Key('split_meta_$index'),
                style: secondary,
              ),
              Text(
                item.title,
                style: text.body.copyWith(fontWeight: FontWeight.w600),
              ),
              Text(
                AppTexts.splitPortionValue(item.portionPercent),
                key: Key('split_percent_$index'),
                style: secondary,
              ),
              if (timed && reminderOffsets.isNotEmpty)
                Row(
                  key: Key('split_reminder_$index'),
                  children: <Widget>[
                    Icon(
                      RbIcons.bell,
                      size: RbSize.splitRailIcon,
                      color: colors.textSecondary,
                    ),
                    SizedBox(width: space.xs),
                    Expanded(
                      child: Text(
                        reminderOffsets
                            .map(TaskReminderOptions.label)
                            .join(', '),
                        style: secondary,
                      ),
                    ),
                  ],
                ),
              if (clash != null) ...<Widget>[
                SizedBox(height: space.xs),
                SplitConflictBox(index: index, conflict: clash),
              ],
            ],
          ),
        ),
        IconButton(
          key: Key('split_edit_$index'),
          tooltip: AppTexts.splitEditDay(date),
          onPressed: onEdit,
          icon: Icon(
            RbIcons.edit,
            size: RbSize.iconSmall,
            color: colors.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// Isi lembar bawah untuk mengubah satu hari: jam, porsi, pindah, hapus.
class DayPlanSheet extends StatelessWidget {
  const DayPlanSheet({
    required this.index,
    required this.item,
    required this.now,
    required this.canStepUp,
    required this.canStepDown,
    required this.canRemove,
    required this.onStep,
    required this.onMove,
    required this.onRemove,
    required this.onStart,
    required this.onEnd,
    required this.onClose,
    this.conflict,
    super.key,
  });

  final int index;
  final SplitItem item;
  final DateTime now;
  final bool canStepUp;
  final bool canStepDown;
  final bool canRemove;
  final ValueChanged<int> onStep;
  final VoidCallback onMove;
  final VoidCallback onRemove;
  final ValueChanged<String> onStart;
  final ValueChanged<String> onEnd;
  final VoidCallback onClose;
  final SplitConflict? conflict;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String date = TaskLabels.shortFormDate(item.date, now: now);
    final String? start = item.startTime;
    final String? end = item.endTime;
    final SplitConflict? clash = conflict;
    final BoxDecoration box = BoxDecoration(
      color: colors.pageBg,
      borderRadius: RbRadius.input,
      border: Border.all(color: colors.hairline),
    );

    return SafeArea(
      child: SingleChildScrollView(
        key: Key('split_panel_$index'),
        padding: EdgeInsets.fromLTRB(
          space.screenPadding,
          0,
          space.screenPadding,
          space.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(child: Text(item.title, style: text.h3)),
                IconButton(
                  key: const Key('split_sheet_close'),
                  tooltip: AppTexts.splitCloseDay(date),
                  onPressed: onClose,
                  icon: const Icon(RbIcons.close),
                ),
              ],
            ),
            if (clash != null) ...<Widget>[
              SplitConflictBox(index: index, conflict: clash),
              SizedBox(height: space.sm),
            ],
            if (item.description.isNotEmpty) ...<Widget>[
              Text(item.description, style: text.small),
              SizedBox(height: space.sm),
            ],
            if (start != null && end != null) ...<Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: SplitTimeField(
                      key: Key('split_start_$index'),
                      label: AppTexts.splitStartLabel,
                      value: start,
                      onChanged: onStart,
                    ),
                  ),
                  SizedBox(width: space.sm),
                  Expanded(
                    child: SplitTimeField(
                      key: Key('split_end_$index'),
                      label: AppTexts.splitEndLabel,
                      value: end,
                      onChanged: onEnd,
                    ),
                  ),
                ],
              ),
              SizedBox(height: space.sm),
            ],
            Container(
              decoration: box,
              padding: EdgeInsets.symmetric(horizontal: space.md),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(AppTexts.splitPortionLabel, style: text.body),
                  ),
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
                    child: Text(
                      AppTexts.splitPortionValue(item.portionPercent),
                      key: Key('split_portion_$index'),
                      textAlign: TextAlign.center,
                      style: text.body.copyWith(fontWeight: FontWeight.w700),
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
            ),
            SizedBox(height: space.sm),
            InkWell(
              key: Key('split_move_$index'),
              onTap: onMove,
              borderRadius: RbRadius.input,
              child: Container(
                constraints: const BoxConstraints(
                  minHeight: RbSize.touchTarget,
                ),
                decoration: box,
                padding: EdgeInsets.symmetric(horizontal: space.md),
                child: Row(
                  children: <Widget>[
                    const Icon(RbIcons.calendar, size: RbSize.iconSmall),
                    SizedBox(width: space.sm),
                    Expanded(
                      child: Text(AppTexts.splitMoveDay, style: text.body),
                    ),
                    const Icon(RbIcons.chevronRight, size: RbSize.iconSmall),
                  ],
                ),
              ),
            ),
            if (canRemove)
              TextButton.icon(
                key: Key('split_remove_$index'),
                style: TextButton.styleFrom(
                  foregroundColor: colors.previewAlert,
                ),
                onPressed: onRemove,
                icon: const Icon(RbIcons.delete),
                label: const Text(AppTexts.splitRemoveDay),
              ),
            SizedBox(height: space.sm),
            TapShrink(
              child: FilledButton(
                key: const Key('split_sheet_done'),
                onPressed: onClose,
                child: const Text(AppTexts.splitDone),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kotak peach "Bentrok dengan ...".
class SplitConflictBox extends StatelessWidget {
  const SplitConflictBox({
    required this.index,
    required this.conflict,
    super.key,
  });

  final int index;
  final SplitConflict conflict;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final String? at = conflict.startTime;

    return Container(
      key: Key('split_conflict_$index'),
      width: double.infinity,
      padding: EdgeInsets.all(space.sm),
      decoration: BoxDecoration(
        color: colors.softPeach,
        borderRadius: RbRadius.input,
      ),
      child: Row(
        children: <Widget>[
          Icon(
            RbIcons.info,
            size: RbSize.iconSmall,
            color: colors.previewAlert,
          ),
          SizedBox(width: space.sm),
          Expanded(
            child: Text(
              '${AppTexts.splitConflictWith(conflict.title, at == null ? null : TaskLabels.time(at))}.',
              style: context.rbText.small,
            ),
          ),
        ],
      ),
    );
  }
}
