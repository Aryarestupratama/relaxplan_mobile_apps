import 'package:flutter/material.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/tasks/data/subtask_progress.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';

/// Baris chip meta tugas: kategori, prioritas, status Dikerjakan, tenggat
/// (disembunyikan bila terlambat, karena [TaskOverdueRow] yang menampilkan),
/// estimasi, dan hitungan subtugas bila [subtaskProgress] diberikan.
/// Dipakai kartu tugas dan layar Detail.
class TaskMetaChips extends StatelessWidget {
  const TaskMetaChips({
    super.key,
    required this.task,
    required this.category,
    required this.clock,
    required this.now,
    this.subtaskProgress,
  });

  final Task task;

  /// Kategori tugas; null menampilkan "Tanpa kategori".
  final Category? category;
  final DayClock clock;
  final DateTime now;
  final SubtaskProgress? subtaskProgress;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final Category? cat = category;
    final String? dueDate = task.dueDate;
    final String? dueTime = task.dueTime;
    final int? estimate = task.estimateMinutes;
    final SubtaskProgress? progress = subtaskProgress;
    final bool overdue =
        TaskLabels.taskOverdue(task, clock: clock, now: now) != null;

    return Wrap(
      spacing: space.sm,
      runSpacing: space.sm,
      children: <Widget>[
        if (cat != null)
          AppChip(
            label: cat.name,
            icon: RbIcons.category(cat.iconKey),
            background: colors.categoryBackground(cat.colorKey),
          )
        else
          const AppChip(
            label: AppTexts.noCategory,
            icon: RbIcons.uncategorized,
          ),
        AppChip(
          label: TaskLabels.priority(task.priority),
          icon: RbIcons.flag,
          background: task.priority == TaskPriority.high
              ? colors.softLavender
              : colors.surfaceAlt,
        ),
        if (task.source == TaskSource.ai)
          const AppChip(label: AppTexts.fromAi, icon: RbIcons.ai),
        if (task.status == TaskStatus.doing)
          AppChip(
            label: TaskLabels.status(task.status),
            icon: RbIcons.doing,
            background: colors.softLavender,
          ),
        if (dueDate != null && !overdue)
          AppChip(
            label: TaskLabels.due(
              dueDate: dueDate,
              dueTime: dueTime,
              clock: clock,
              now: now,
            ),
            icon: RbIcons.clock,
          ),
        if (estimate != null)
          AppChip(label: TaskLabels.estimate(estimate), icon: RbIcons.estimate),
        if (progress != null && !progress.isEmpty)
          AppChip(
            label: AppTexts.subtaskCount(progress.done, progress.total),
            icon: RbIcons.subtasks,
          ),
      ],
    );
  }
}
