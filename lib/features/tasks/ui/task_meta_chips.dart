import 'package:flutter/material.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_colors.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/core/time/floating_time.dart';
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
    this.todayContext = false,
  });

  final Task task;

  /// Kategori tugas; null menampilkan "Tanpa kategori".
  final Category? category;
  final DayClock clock;
  final DateTime now;
  final SubtaskProgress? subtaskProgress;

  /// Dipakai di daftar "Tugas hari ini" (Beranda): tenggat hari ini tanpa
  /// jam tampil "Hari ini", dan dengan jam hanya jamnya (mockup B).
  final bool todayContext;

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
          background: priorityBackground(colors, task.priority),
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
          AppChip(label: _dueLabel(dueDate, dueTime), icon: RbIcons.clock),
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

  /// Latar chip prioritas: Tinggi `softPeach`, Rendah `surfaceAlt`, selain
  /// itu (Sedang) `softLavender` (mockup B). Maknanya tetap ada di teks dan ikon
  /// (RULE-P052).
  static Color priorityBackground(RbColors colors, int priority) {
    switch (priority) {
      case TaskPriority.high:
        return colors.softPeach;
      case TaskPriority.low:
        return colors.surfaceAlt;
      default:
        return colors.softLavender;
    }
  }

  String _dueLabel(String dueDate, String? dueTime) {
    final bool isToday =
        FloatingTime.daysBetween(clock.displayDate(now), dueDate) == 0;
    if (todayContext && isToday) {
      return dueTime == null ? AppTexts.today : TaskLabels.time(dueTime);
    }
    return TaskLabels.due(
      dueDate: dueDate,
      dueTime: dueTime,
      clock: clock,
      now: now,
    );
  }
}
