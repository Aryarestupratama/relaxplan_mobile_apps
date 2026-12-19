import 'package:relaxplan/core/db/app_database.dart';

/// Pembuat data uji untuk tugas dan kategori (bukan berkas tes).
Task makeTask({
  String id = 't1',
  String title = 'Tugas',
  String? description,
  String? categoryId,
  String source = 'manual',
  int priority = 2,
  int status = 0,
  String? dueDate,
  String? dueTime,
  String? startTime,
  String? endTime,
  int? estimateMinutes,
  String? reminderOffsets,
  bool? isImportant,
  bool? isUrgent,
  int? portionPercent,
  String? planId,
  String? completedAt,
  String createdAt = '2026-12-06T01:00:00.000Z',
}) {
  return Task(
    id: id,
    categoryId: categoryId,
    source: source,
    title: title,
    description: description,
    priority: priority,
    status: status,
    dueDate: dueDate,
    dueTime: dueTime,
    startTime: startTime,
    endTime: endTime,
    estimateMinutes: estimateMinutes,
    reminderOffsets: reminderOffsets,
    isImportant: isImportant,
    isUrgent: isUrgent,
    portionPercent: portionPercent,
    planId: planId,
    completedAt: completedAt,
    createdAt: createdAt,
    updatedAt: createdAt,
    isDeleted: false,
  );
}

Category makeCategory({
  String id = 'c1',
  String name = 'Kuliah',
  String colorKey = 'sky',
  String iconKey = 'graduation-cap',
}) {
  return Category(
    id: id,
    name: name,
    colorKey: colorKey,
    iconKey: iconKey,
    sortOrder: 0,
    isDefault: true,
    createdAt: '2026-12-06T01:00:00.000Z',
    updatedAt: '2026-12-06T01:00:00.000Z',
    isDeleted: false,
  );
}

Subtask makeSubtask({
  String id = 's1',
  String taskId = 't1',
  String title = 'Langkah',
  bool done = false,
  int sortOrder = 0,
  bool isDeleted = false,
}) {
  return Subtask(
    id: id,
    taskId: taskId,
    title: title,
    done: done,
    sortOrder: sortOrder,
    createdAt: '2026-12-06T01:00:00.000Z',
    updatedAt: '2026-12-06T01:00:00.000Z',
    isDeleted: isDeleted,
  );
}
