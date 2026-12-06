import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/features/tasks/data/subtask_repository.dart';
import 'package:relaxplan/features/tasks/data/task_repository.dart';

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
