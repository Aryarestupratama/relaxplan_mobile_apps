import 'package:relaxplan/core/db/app_database.dart';

/// Kemajuan subtugas satu tugas (FR-P005): berapa yang selesai dari berapa.
class SubtaskProgress {
  const SubtaskProgress({required this.done, required this.total});

  final int done;
  final int total;

  bool get isEmpty => total == 0;

  /// Bagian selesai, 0..1 (0 bila tidak ada subtugas).
  double get fraction => total == 0 ? 0 : done / total;

  /// Mengelompokkan [subtasks] per ID tugas. Subtugas yang sudah dihapus
  /// tidak dihitung. Tugas tanpa subtugas tidak punya entri.
  static Map<String, SubtaskProgress> byTask(Iterable<Subtask> subtasks) {
    final Map<String, int> totals = <String, int>{};
    final Map<String, int> dones = <String, int>{};
    for (final Subtask subtask in subtasks) {
      if (subtask.isDeleted) {
        continue;
      }
      totals.update(subtask.taskId, (int n) => n + 1, ifAbsent: () => 1);
      if (subtask.done) {
        dones.update(subtask.taskId, (int n) => n + 1, ifAbsent: () => 1);
      }
    }
    return <String, SubtaskProgress>{
      for (final MapEntry<String, int> entry in totals.entries)
        entry.key: SubtaskProgress(
          done: dones[entry.key] ?? 0,
          total: entry.value,
        ),
    };
  }
}
