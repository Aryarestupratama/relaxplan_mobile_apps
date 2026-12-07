import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/features/tasks/data/subtask_progress.dart';
import 'package:relaxplan/features/tasks/data/subtask_repository.dart';
import 'package:relaxplan/features/tasks/data/task_repository.dart';
import 'package:relaxplan/features/tasks/state/subtask_actions.dart';
import 'package:relaxplan/features/tasks/state/task_actions.dart';
import 'package:relaxplan/features/tasks/state/task_list_model.dart';

final Provider<TaskRepository> taskRepositoryProvider =
    Provider<TaskRepository>((ref) {
      return TaskRepository(
        ref.watch(appDatabaseProvider),
        ref.watch(outboxProvider),
        newId: ref.watch(idGeneratorProvider),
        clock: ref.watch(clockProvider),
      );
    });

final Provider<SubtaskRepository> subtaskRepositoryProvider =
    Provider<SubtaskRepository>((ref) {
      return SubtaskRepository(
        ref.watch(appDatabaseProvider),
        ref.watch(outboxProvider),
        newId: ref.watch(idGeneratorProvider),
        clock: ref.watch(clockProvider),
      );
    });

/// Semua tugas yang belum dihapus.
final StreamProvider<List<Task>> tasksProvider = StreamProvider<List<Task>>(
  (ref) => ref.watch(taskRepositoryProvider).watchAll(),
);

final Provider<TaskActions> taskActionsProvider = Provider<TaskActions>(
  (ref) => TaskActions(ref.watch(taskRepositoryProvider)),
);

/// Tugas yang sudah dikelompokkan untuk layar daftar.
final Provider<AsyncValue<TaskListModel>> taskListProvider =
    Provider<AsyncValue<TaskListModel>>(
      (ref) => ref.watch(tasksProvider).whenData(TaskListModel.from),
    );

/// Tugas satu kategori yang sudah dikelompokkan (tampilan dari ubin
/// kategori di Beranda).
final categoryTaskListProvider =
    Provider.family<AsyncValue<TaskListModel>, String>(
      (ref, categoryId) => ref
          .watch(tasksProvider)
          .whenData(
            (tasks) => TaskListModel.from(
              tasks.where((t) => t.categoryId == categoryId).toList(),
            ),
          ),
    );

/// Satu tugas menurut ID; null bila tidak ada atau sudah dihapus.
final taskByIdProvider = StreamProvider.family<Task?, String>(
  (ref, id) => ref.watch(taskRepositoryProvider).watchById(id),
);

/// Subtugas milik satu tugas, berurutan.
final subtasksOfTaskProvider = StreamProvider.family<List<Subtask>, String>(
  (ref, taskId) => ref.watch(subtaskRepositoryProvider).watchForTask(taskId),
);

final Provider<SubtaskActions> subtaskActionsProvider =
    Provider<SubtaskActions>(
      (ref) => SubtaskActions(ref.watch(subtaskRepositoryProvider)),
    );

/// Semua subtugas yang belum dihapus, untuk kemajuan di kartu.
final StreamProvider<List<Subtask>> allSubtasksProvider =
    StreamProvider<List<Subtask>>(
      (ref) => ref.watch(subtaskRepositoryProvider).watchAll(),
    );

/// Kemajuan subtugas per ID tugas (tugas tanpa subtugas tidak punya entri).
final Provider<Map<String, SubtaskProgress>> subtaskProgressProvider =
    Provider<Map<String, SubtaskProgress>>((ref) {
      final List<Subtask> all =
          ref.watch(allSubtasksProvider).value ?? const <Subtask>[];
      return SubtaskProgress.byTask(all);
    });
