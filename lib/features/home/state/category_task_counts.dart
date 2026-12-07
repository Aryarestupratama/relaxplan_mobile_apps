import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';

/// Jumlah tugas belum selesai per ID kategori, untuk ubin kategori di
/// Beranda (CMP-P04). Tugas tanpa kategori tidak dihitung.
abstract final class CategoryTaskCounts {
  static Map<String, int> of(List<Task> tasks) {
    final Map<String, int> counts = <String, int>{};
    for (final Task task in tasks) {
      final String? categoryId = task.categoryId;
      if (categoryId == null || task.status == TaskStatus.done) {
        continue;
      }
      counts[categoryId] = (counts[categoryId] ?? 0) + 1;
    }
    return counts;
  }
}
