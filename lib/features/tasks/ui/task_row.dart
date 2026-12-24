import 'package:flutter/material.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/tasks/data/subtask_progress.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/ui/priority_pill.dart';
import 'package:relaxplan/features/tasks/ui/task_checkbox.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';

/// Baris tugas datar (Daftar dan Eisenhower): judul dan pil prioritas, lalu
/// waktu, kategori, dan "Geser" untuk tugas terlambat.
class TaskRow extends StatelessWidget {
  const TaskRow({
    super.key,
    required this.task,
    required this.category,
    required this.clock,
    required this.now,
    required this.onToggleDone,
    required this.onOpen,
    required this.onReschedule,
    this.handle,
    this.subtaskProgress,
    this.rescheduleAtEnd = false,
  });

  final Task task;
  final Category? category;
  final DayClock clock;
  final DateTime now;
  final VoidCallback onToggleDone;
  final VoidCallback onOpen;
  final VoidCallback onReschedule;

  /// Isi di ujung kanan, mis. pegangan pindah kuadran.
  final Widget? handle;
  final SubtaskProgress? subtaskProgress;

  /// Menaruh "Geser" rata kanan (Daftar).
  final bool rescheduleAtEnd;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final Category? cat = category;
    final String? due = task.dueDate;
    final bool done = task.status == TaskStatus.done;
    final String? overdue = TaskLabels.taskOverdue(
      task,
      clock: clock,
      now: now,
    );
    final String? start = task.startTime;
    final String? end = task.endTime;
    final SubtaskProgress? progress = subtaskProgress;
    final Widget? trailing = handle;
    final TextStyle late = text.small.copyWith(
      color: colors.warning,
      fontWeight: FontWeight.w600,
    );
    final Widget title = Text.rich(
      TextSpan(
        text: task.title,
        children: <InlineSpan>[
          if (task.source == TaskSource.ai)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: EdgeInsets.only(left: space.xs),
                child: Icon(
                  RbIcons.ai,
                  size: RbSize.iconStatus,
                  color: colors.primary,
                  semanticLabel: AppTexts.fromAi,
                ),
              ),
            ),
        ],
      ),
      style: text.h3.copyWith(
        fontSize: 16,
        decoration: done ? TextDecoration.lineThrough : null,
      ),
    );
    final Widget? reschedule = overdue == null
        ? null
        : Semantics(
            label: AppTexts.homeRescheduleSemantics(task.title),
            button: true,
            excludeSemantics: true,
            onTap: onReschedule,
            child: TextButton(
              onPressed: onReschedule,
              child: const Text(AppTexts.homeReschedule),
            ),
          );
    final Widget priority = PriorityPill(priority: task.priority);
    // Teks besar: pil turun ke bawah judul agar judul tidak menyempit.
    final bool stack = MediaQuery.textScalerOf(context).scale(16) >= 24;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.hairline)),
      ),
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: space.sm),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    TaskCheckbox(
                      checked: done,
                      label: done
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
                            if (stack) ...<Widget>[title, priority] else
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Expanded(child: title),
                                  SizedBox(width: space.sm),
                                  priority,
                                ],
                              ),
                            SizedBox(height: space.xs),
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Wrap(
                                    spacing: space.sm,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: <Widget>[
                                      if (overdue != null) ...<Widget>[
                                        Icon(
                                          RbIcons.clock,
                                          size: RbSize.iconStatus,
                                          color: colors.warning,
                                        ),
                                        Text(overdue, style: late),
                                      ] else if (start != null && end != null)
                                        Text(
                                          AppTexts.homeTimeRange(
                                            TaskLabels.time(start),
                                            TaskLabels.time(end),
                                          ),
                                          style: text.small,
                                        )
                                      else if (due != null)
                                        Text(
                                          TaskLabels.due(
                                            dueDate: due,
                                            dueTime: task.dueTime,
                                            clock: clock,
                                            now: now,
                                          ),
                                          style: text.small,
                                        ),
                                      if (cat != null)
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: <Widget>[
                                            Container(
                                              width: RbSize.categoryDot,
                                              height: RbSize.categoryDot,
                                              decoration: BoxDecoration(
                                                color: colors.categoryDot(
                                                  cat.colorKey,
                                                ),
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                            SizedBox(width: space.xs),
                                            Flexible(
                                              child: Text(
                                                cat.name,
                                                style: text.small,
                                              ),
                                            ),
                                          ],
                                        ),
                                      if (progress != null && !progress.isEmpty)
                                        Text(
                                          AppTexts.subtaskCount(
                                            progress.done,
                                            progress.total,
                                          ),
                                          style: text.small,
                                        ),
                                      if (!rescheduleAtEnd) ?reschedule,
                                    ],
                                  ),
                                ),
                                if (rescheduleAtEnd) ?reschedule,
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}
