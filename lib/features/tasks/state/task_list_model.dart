import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';

/// Tugas yang sudah dikelompokkan untuk daftar (FR-P008): yang belum selesai
/// di atas, yang selesai dilipat ke grup "Selesai".
class TaskListModel {
  const TaskListModel({required this.active, required this.done});

  /// Mengelompokkan dan mengurutkan [tasks].
  ///
  /// Belum selesai: tenggat terdekat dulu (tanpa tenggat paling bawah), lalu
  /// jam, prioritas (Tinggi dulu), dan waktu dibuat. Selesai: yang terakhir
  /// diselesaikan dulu.
  factory TaskListModel.from(List<Task> tasks) {
    final List<Task> active =
        tasks.where((t) => t.status != TaskStatus.done).toList()
          ..sort(_compareActive);
    final List<Task> done =
        tasks.where((t) => t.status == TaskStatus.done).toList()
          ..sort(_compareDone);
    return TaskListModel(active: active, done: done);
  }

  final List<Task> active;
  final List<Task> done;

  bool get isEmpty => active.isEmpty && done.isEmpty;

  static int _compareActive(Task a, Task b) {
    final int byDate = _compareNullsLast(a.dueDate, b.dueDate);
    if (byDate != 0) {
      return byDate;
    }
    final int byTime = _compareNullsLast(a.dueTime, b.dueTime);
    if (byTime != 0) {
      return byTime;
    }
    final int byPriority = a.priority.compareTo(b.priority);
    if (byPriority != 0) {
      return byPriority;
    }
    return a.createdAt.compareTo(b.createdAt);
  }

  static int _compareDone(Task a, Task b) {
    final String? doneA = a.completedAt;
    final String? doneB = b.completedAt;
    if (doneA == null && doneB == null) {
      return b.createdAt.compareTo(a.createdAt);
    }
    if (doneA == null) {
      return 1;
    }
    if (doneB == null) {
      return -1;
    }
    return doneB.compareTo(doneA);
  }

  static int _compareNullsLast(String? a, String? b) {
    if (a == null && b == null) {
      return 0;
    }
    if (a == null) {
      return 1;
    }
    if (b == null) {
      return -1;
    }
    return a.compareTo(b);
  }
}
