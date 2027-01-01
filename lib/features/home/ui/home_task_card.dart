import 'package:flutter/material.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/tasks/data/subtask_progress.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/ui/task_checkbox.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/shared/widgets/progress_bar.dart';

/// Baris tugas Beranda (mockup 8): kotak centang, judul (berikon kilau bila
/// dari AI), chip prioritas berbendera, satu baris meta, dan "Geser" untuk
/// tugas terlambat. Prioritas selalu ditulis, bukan hanya warna (RULE-P052).
class HomeTaskCard extends StatelessWidget {
  const HomeTaskCard({
    super.key,
    required this.task,
    required this.category,
    required this.clock,
    required this.now,
    required this.onToggleDone,
    required this.onOpen,
    required this.onReschedule,
    this.subtaskProgress,
  });

  final Task task;
  final Category? category;
  final DayClock clock;
  final DateTime now;
  final VoidCallback onToggleDone;
  final VoidCallback onOpen;
  final VoidCallback onReschedule;
  final SubtaskProgress? subtaskProgress;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final bool isDone = task.status == TaskStatus.done;
    final String? overdueText = isDone
        ? null
        : TaskLabels.taskOverdue(task, clock: clock, now: now);
    final SubtaskProgress? progress = subtaskProgress;
    final TextStyle titleStyle = isDone
        ? text.body.copyWith(
            fontWeight: FontWeight.w700,
            decoration: TextDecoration.lineThrough,
            color: colors.textSecondary,
          )
        : text.body.copyWith(fontWeight: FontWeight.w700);
    final bool fromAi = task.source == TaskSource.ai;
    final Widget priorityChip = _PriorityChip(priority: task.priority);
    // Pada teks besar chip turun ke bawah judul agar judul tidak menyempit.
    final bool stackChip = MediaQuery.textScalerOf(context).scale(16) >= 24;
    final Widget title = Text.rich(
      TextSpan(
        text: task.title,
        children: <InlineSpan>[
          if (fromAi)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: EdgeInsets.only(left: space.xs),
                child: Icon(
                  RbIcons.ai,
                  size: RbSize.iconSmall,
                  color: colors.primary,
                  semanticLabel: AppTexts.fromAi,
                ),
              ),
            ),
        ],
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: titleStyle,
    );

    return Semantics(
      button: true,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: space.sm,
            vertical: space.sm,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              TaskCheckbox(
                checked: isDone,
                label: isDone
                    ? AppTexts.markNotDone(task.title)
                    : AppTexts.markDone(task.title),
                onChanged: onToggleDone,
              ),
              SizedBox(width: space.xs),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(top: space.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (stackChip) ...<Widget>[
                        title,
                        SizedBox(height: space.xs),
                        priorityChip,
                      ] else
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(child: title),
                            SizedBox(width: space.sm),
                            priorityChip,
                          ],
                        ),
                      SizedBox(height: space.xs),
                      _MetaLine(
                        task: task,
                        category: category,
                        overdueText: overdueText,
                      ),
                      if (overdueText != null)
                        Semantics(
                          label: AppTexts.homeRescheduleSemantics(task.title),
                          button: true,
                          excludeSemantics: true,
                          onTap: onReschedule,
                          child: TextButton(
                            key: const Key('home_reschedule_button'),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              alignment: AlignmentDirectional.centerStart,
                            ),
                            onPressed: onReschedule,
                            child: const Text(AppTexts.homeReschedule),
                          ),
                        ),
                      if (progress != null && !progress.isEmpty)
                        Padding(
                          padding: EdgeInsets.only(top: space.sm),
                          child: ProgressBar(
                            value: progress.fraction,
                            semanticsLabel: AppTexts.subtaskProgressLabel(
                              progress.done,
                              progress.total,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriorityChip extends StatelessWidget {
  const _PriorityChip({required this.priority});

  final int priority;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    return Semantics(
      label: AppTexts.homePriorityLabel(TaskLabels.priority(priority)),
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: space.sm, vertical: space.xs),
        decoration: BoxDecoration(
          color: colors.surfaceAlt,
          borderRadius: RbRadius.pill,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              RbIcons.flag,
              size: RbSize.iconSmall,
              color: colors.priorityStrip(priority),
            ),
            SizedBox(width: space.xs),
            Text(TaskLabels.priority(priority), style: context.rbText.caption),
          ],
        ),
      ),
    );
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({
    required this.task,
    required this.category,
    required this.overdueText,
  });

  final Task task;
  final Category? category;
  final String? overdueText;

  String _when() {
    final String? start = task.startTime;
    final String? end = task.endTime;
    if (start != null && end != null) {
      return AppTexts.homeTimeRange(
        TaskLabels.time(start),
        TaskLabels.time(end),
      );
    }
    final String? time = task.startTime ?? task.dueTime;
    return time == null ? AppTexts.today : TaskLabels.time(time);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final Category? cat = category;
    final String? overdue = overdueText;

    return Wrap(
      spacing: space.sm,
      runSpacing: space.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        if (overdue != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                RbIcons.clock,
                size: RbSize.iconSmall,
                color: colors.warning,
              ),
              SizedBox(width: space.xs),
              Flexible(
                child: Text(
                  overdue,
                  style: text.small.copyWith(
                    color: colors.warning,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          )
        else
          Text(_when(), style: text.small),
        if (cat != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: RbSize.categoryDot,
                height: RbSize.categoryDot,
                decoration: BoxDecoration(
                  color: colors.categoryDot(cat.colorKey),
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: space.xs),
              Flexible(child: Text(cat.name, style: text.small)),
            ],
          ),
      ],
    );
  }
}
