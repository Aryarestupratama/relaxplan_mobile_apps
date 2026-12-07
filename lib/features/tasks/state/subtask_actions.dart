import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/features/tasks/data/subtask_repository.dart';

/// Hasil menambah subtugas.
enum SubtaskAddResult { added, limitReached, failed }

/// Aksi pengguna atas subtugas untuk lapisan UI. Membungkus
/// [SubtaskRepository] (RULE-P022) dan mengubah kegagalan menjadi hasil
/// sederhana agar layar tidak menampilkan isi galat (RULE-P040).
class SubtaskActions {
  SubtaskActions(this._subtasks);

  final SubtaskRepository _subtasks;

  /// Menambah subtugas bila jumlahnya belum mencapai batas (FR-P005).
  Future<SubtaskAddResult> add(String taskId, String title) async {
    try {
      final int count = await _subtasks.countForTask(taskId);
      if (count >= AppConstants.fallbackSubtasksMax) {
        return SubtaskAddResult.limitReached;
      }
      await _subtasks.add(taskId, title);
      return SubtaskAddResult.added;
    } on Object {
      return SubtaskAddResult.failed;
    }
  }

  Future<bool> setDone(String id, {required bool done}) {
    return _guard(() => _subtasks.setDone(id, done: done));
  }

  Future<bool> delete(String id) {
    return _guard(() => _subtasks.delete(id));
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
