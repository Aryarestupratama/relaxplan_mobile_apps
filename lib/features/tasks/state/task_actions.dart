import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/data/task_repository.dart';

/// Aksi pengguna atas tugas untuk lapisan UI. Membungkus [TaskRepository]
/// (RULE-P022) dan mengubah kegagalan menjadi `false` agar layar cukup
/// menampilkan pesan umum tanpa isi galat (RULE-P040).
class TaskActions {
  TaskActions(this._tasks);

  final TaskRepository _tasks;

  /// Membuat tugas baru.
  Future<bool> create(TaskDraft draft) {
    return _guard(() async {
      await _tasks.create(draft);
    });
  }

  /// Mengubah isian tugas; [status] diberikan hanya bila berubah.
  Future<bool> update(String id, TaskDraft draft, {int? status}) {
    return _guard(() async {
      await _tasks.update(id, draft);
      if (status != null) {
        await _tasks.setStatus(id, status);
      }
    });
  }

  Future<bool> setStatus(String id, int status) {
    return _guard(() => _tasks.setStatus(id, status));
  }

  Future<bool> delete(String id) {
    return _guard(() => _tasks.delete(id));
  }

  Future<bool> _guard(Future<void> Function() action) async {
    try {
      await action();
      return true;
    } on Object {
      return false;
    }
  }
}
