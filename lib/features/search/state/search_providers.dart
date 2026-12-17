import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/features/attachments/data/attachment_values.dart';
import 'package:relaxplan/features/search/data/task_search.dart';
import 'package:relaxplan/features/tasks/state/task_list_model.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';

/// Hasil pencarian untuk satu kueri, mengikuti perubahan data lokal. Kueri
/// hanya hidup di memori selama layar Pencarian terbuka.
final searchResultsProvider = Provider.autoDispose
    .family<AsyncValue<TaskListModel>, String>((ref, query) {
      final List<Subtask> subtasks =
          ref.watch(allSubtasksProvider).value ?? const <Subtask>[];
      return ref
          .watch(tasksProvider)
          .whenData(
            (List<Task> tasks) => TaskSearch.filter(
              tasks: tasks,
              subtasks: subtasks,
              query: query,
            ),
          );
    });

/// Semua lampiran berkas yang tidak sedang dihapus (untuk cari nama berkas).
final searchAttachmentsProvider = StreamProvider.autoDispose<List<Attachment>>((
  ref,
) {
  final AppDatabase db = ref.watch(appDatabaseProvider);
  return (db.select(db.attachments)..where(
        (a) => a.transferState.equals(AttachmentTransfer.deleting).not(),
      ))
      .watch();
});

/// Pencarian terakhir, hanya di memori (hilang saat aplikasi ditutup,
/// OQ-P103). Tidak disimpan dan tidak dicatat (RULE-P040).
class RecentSearches extends Notifier<List<String>> {
  static const int _max = 5;

  @override
  List<String> build() => const <String>[];

  void add(String query) {
    final String q = query.trim();
    if (q.isEmpty) {
      return;
    }
    state = <String>[q, ...state.where((String e) => e != q)].take(_max).toList();
  }

  void clear() => state = const <String>[];
}

final NotifierProvider<RecentSearches, List<String>> recentSearchesProvider =
    NotifierProvider<RecentSearches, List<String>>(RecentSearches.new);
