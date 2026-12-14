import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/focus/data/focus_values.dart';
import 'package:relaxplan/features/notes/data/study_tracker.dart';
import 'package:relaxplan/features/notes/state/note_providers.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';

/// Sesi fokus yang belum dihapus (untuk hari belajar dan waktu fokus).
final studyFocusSessionsProvider =
    StreamProvider.autoDispose<List<FocusSession>>((ref) {
      final AppDatabase db = ref.watch(appDatabaseProvider);
      return (db.select(db.focusSessions)..where(
            (f) => f.kind.equals(FocusKind.focus) & f.isDeleted.equals(false),
          ))
          .watch();
    });

/// Tracker belajar minggu berjalan (FR-P031), dihitung dari data lokal.
final studyTrackerProvider = Provider.autoDispose<AsyncValue<StudyTracker>>((
  ref,
) {
  final AsyncValue<List<Note>> notes = ref.watch(notesProvider);
  final AsyncValue<List<FocusSession>> sessions = ref.watch(
    studyFocusSessionsProvider,
  );
  final AsyncValue<List<Task>> tasks = ref.watch(tasksProvider);
  final AsyncValue<List<Subtask>> subtasks = ref.watch(allSubtasksProvider);
  final String today = ref.watch(noteTodayProvider);
  final DayClock day = ref.watch(dayClockProvider);

  for (final AsyncValue<Object?> source in <AsyncValue<Object?>>[
    notes,
    sessions,
    tasks,
    subtasks,
  ]) {
    if (source.hasError) {
      return AsyncValue<StudyTracker>.error(
        source.error ?? StateError('tracker'),
        source.stackTrace ?? StackTrace.empty,
      );
    }
  }
  final List<Note>? n = notes.value;
  final List<FocusSession>? f = sessions.value;
  final List<Task>? t = tasks.value;
  final List<Subtask>? s = subtasks.value;
  if (n == null || f == null || t == null || s == null) {
    return const AsyncValue<StudyTracker>.loading();
  }
  return AsyncValue<StudyTracker>.data(
    StudyTracker.build(
      today: today,
      notes: n,
      sessions: f,
      tasks: t,
      subtasks: s,
      dateOfSession: (startedAt) =>
          day.displayDate(DateTime.parse(startedAt).toLocal()),
    ),
  );
});
