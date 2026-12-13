import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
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
