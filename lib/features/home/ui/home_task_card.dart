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
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Kartu tugas Beranda (mockup 8): strip prioritas di kiri, kotak centang,
/// judul, satu baris meta (terlambat, jam, kategori bertitik, "Dari AI"),
/// dan tombol "Geser" untuk tugas terlambat. Prioritas dibaca lewat warna
/// strip dan label aksesibilitas (RULE-P052); terlambat tidak merah.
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
    // Pada teks besar, tombol "Geser" dipindah ke bawah meta agar kolom judul
    // tidak menyempit sampai isinya meluap (aksesibilitas teks 200%).
    final bool stackReschedule =
        overdueText != null && MediaQuery.textScalerOf(context).scale(16) >= 24;
    final Widget rescheduleButton = Semantics(
      label: AppTexts.homeRescheduleSemantics(task.title),
      button: true,
      excludeSemantics: true,
      onTap: onReschedule,
      child: TextButton(
        key: const Key('home_reschedule_button'),
        onPressed: onReschedule,
        child: Text(
          AppTexts.homeReschedule,
          style: text.button.copyWith(color: colors.primary),
        ),
      ),
    );

    final TextStyle titleStyle = isDone
        ? text.h3.copyWith(
            decoration: TextDecoration.lineThrough,
            color: colors.textSecondary,
          )
        : text.h3;

    return SurfaceCard(
      padding: EdgeInsets.zero,
      onTap: onOpen,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: space.md,
                vertical: space.md,
              ),
              child: Semantics(
                container: true,
                label: AppTexts.homePriorityLabel(
                  TaskLabels.priority(task.priority),
                ),
                child: Container(
                  key: const Key('home_priority_strip'),
                  width: RbSize.priorityStripWidth,
                  decoration: BoxDecoration(
                    color: colors.priorityStrip(task.priority),
                    borderRadius: RbRadius.pill,
                  ),
                ),
              ),
            ),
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
                padding: EdgeInsets.symmetric(vertical: space.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      task.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: titleStyle,
                    ),
                    SizedBox(height: space.xs),
                    _MetaLine(
                      task: task,
                      category: category,
                      overdueText: overdueText,
                    ),
                    if (stackReschedule)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: rescheduleButton,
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
            if (overdueText != null && !stackReschedule)
              Padding(
                padding: EdgeInsets.only(right: space.xs),
                child: Center(child: rescheduleButton),
              )
            else
              SizedBox(width: space.md),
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
          )
        else
          Text(AppTexts.noCategory, style: text.small),
        if (task.source == TaskSource.ai)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(RbIcons.ai, size: RbSize.iconSmall, color: colors.primary),
              SizedBox(width: space.xs),
              Flexible(child: Text(AppTexts.fromAi, style: text.small)),
            ],
          ),
      ],
    );
  }
}
