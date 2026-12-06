import 'package:relaxplan/features/tasks/data/task_values.dart';

/// Isian formulir tugas. Validasi tampilan ada di layar (TASK-P032); server
/// tetap memvalidasi (RULE-P023).
class TaskDraft {
  const TaskDraft({
    required this.title,
    this.description,
    this.categoryId,
    this.priority = TaskPriority.medium,
    this.dueDate,
    this.dueTime,
    this.estimateMinutes,
  });

  final String title;
  final String? description;
  final String? categoryId;
  final int priority;

  /// `YYYY-MM-DD` mengambang.
  final String? dueDate;

  /// `HH:mm` mengambang; diabaikan bila [dueDate] kosong (Schema ENT-P03).
  final String? dueTime;
  final int? estimateMinutes;
}
