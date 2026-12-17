import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/features/tasks/state/task_list_model.dart';

/// Pencarian tugas di perangkat (SCR-P34, FR-P027). Fungsi murni: tidak
/// membaca basis data, tidak menyimpan, dan tidak mencatat kata yang dicari
/// (RULE-P040).
abstract final class TaskSearch {
  static final RegExp _whitespace = RegExp(r'\s+');

  /// Kata-kata yang dicari, huruf kecil. Kosong bila [query] hanya spasi.
  static List<String> terms(String query) => query
      .toLowerCase()
      .split(_whitespace)
      .where((String term) => term.isNotEmpty)
      .toList();

  /// True bila setiap kata di [wanted] ada pada salah satu [fields].
  static bool matches(List<String> wanted, List<String?> fields) {
    final String text = fields.nonNulls.join('\n').toLowerCase();
    return wanted.isNotEmpty && wanted.every(text.contains);
  }

  /// Tugas yang cocok dengan [query], dikelompokkan dan diurutkan seperti
  /// layar Tugas. Tugas cocok bila **setiap** kata ada di judul, deskripsi,
  /// atau nama subtugasnya (boleh di isian yang berbeda), tanpa membedakan
  /// huruf besar dan kecil. Kueri kosong tidak menghasilkan apa pun.
  static TaskListModel filter({
    required List<Task> tasks,
    required List<Subtask> subtasks,
    required String query,
  }) {
    final List<String> wanted = terms(query);
    if (wanted.isEmpty) {
      return const TaskListModel(active: <Task>[], done: <Task>[]);
    }
    final Map<String, List<String>> subtaskTitles = <String, List<String>>{};
    for (final Subtask subtask in subtasks) {
      if (!subtask.isDeleted) {
        (subtaskTitles[subtask.taskId] ??= <String>[]).add(subtask.title);
      }
    }
    return TaskListModel.from(
      tasks.where((Task task) {
        // Baris baru memisahkan isian, jadi satu kata tidak bisa cocok
        // lintas isian (kata pencarian tidak pernah memuat baris baru).
        final String text = <String>[
          task.title,
          task.description ?? '',
          ...?subtaskTitles[task.id],
        ].join('\n').toLowerCase();
        return wanted.every(text.contains);
      }).toList(),
    );
  }
}
