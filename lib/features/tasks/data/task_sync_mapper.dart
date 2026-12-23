import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/core/db/app_database.dart';

/// Bentuk `data` mutasi `task` (Schema 5). Hanya di sini JSON tugas dibuat.
JsonMap taskSyncData(Task task) {
  return <String, Object?>{
    'category_id': task.categoryId,
    'plan_id': task.planId,
    'plan_part': task.planPart,
    'portion_percent': task.portionPercent,
    'source': task.source,
    'title': task.title,
    'description': task.description,
    'priority': task.priority,
    'status': task.status,
    'due_date': task.dueDate,
    'due_time': task.dueTime,
    // Selalu dikirim berpasangan: server memakai nilai lama bila salah satu
    // tidak dikirim, dan hanya pasangan yang dapat memindah atau menghapus blok.
    'start_time': task.startTime,
    'end_time': task.endTime,
    'estimate_minutes': task.estimateMinutes,
    'reminder_offsets': task.reminderOffsets,
    'repeat_rule': task.repeatRule,
    // Null = belum dinilai (kunci tetap dikirim agar penilaian dapat dikosongkan).
    'is_important': task.isImportant,
    'is_urgent': task.isUrgent,
    'completed_at': task.completedAt,
    'client_updated_at': task.updatedAt,
  };
}

/// Bentuk `data` mutasi `subtask`.
JsonMap subtaskSyncData(Subtask subtask) {
  return <String, Object?>{
    'task_id': subtask.taskId,
    'title': subtask.title,
    'done': subtask.done,
    'sort_order': subtask.sortOrder,
    'client_updated_at': subtask.updatedAt,
  };
}
