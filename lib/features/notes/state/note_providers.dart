import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/focus/data/focus_values.dart';
import 'package:relaxplan/features/notes/data/note_repository.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';

final Provider<NoteRepository> noteRepositoryProvider =
    Provider<NoteRepository>(
      (ref) => NoteRepository(
        ref.watch(appDatabaseProvider),
        ref.watch(outboxProvider),
        clock: ref.watch(clockProvider),
        newId: ref.watch(idGeneratorProvider),
      ),
    );

final noteByIdProvider = StreamProvider.autoDispose.family<Note?, String>(
  (ref, id) => ref.watch(noteRepositoryProvider).watchById(id),
);

final notesProvider = StreamProvider<List<Note>>(
  (ref) => ref.watch(noteRepositoryProvider).watchAll(),
);

DayClock _dayClock(Ref ref) => DayClock(
  dayStartHour:
      ref.watch(settingsProvider).value?.dayStartHour ??
      AppConstants.defaultDayStartHour,
);

/// Tanggal "hari" tampilan saat ini.
final noteTodayProvider = Provider.autoDispose<String>(
  (ref) => _dayClock(ref).displayDate(ref.watch(clockProvider)()),
);

/// Detik fokus per kunci `taskId|tanggal` (OQ-P67).
final noteFocusSecondsProvider = StreamProvider.autoDispose<Map<String, int>>((
  ref,
) {
  final DayClock day = _dayClock(ref);
  final AppDatabase db = ref.watch(appDatabaseProvider);
  final query = db.select(db.focusSessions)
    ..where((f) => f.kind.equals(FocusKind.focus) & f.isDeleted.equals(false));
  return query.watch().map((List<FocusSession> all) {
    final Map<String, int> total = <String, int>{};
    for (final FocusSession s in all) {
      final String date = day.displayDate(
        DateTime.parse(s.startedAt).toLocal(),
      );
      final String key = '${s.taskId}|$date';
      total[key] = (total[key] ?? 0) + s.actualSeconds;
    }
    return total;
  });
});
