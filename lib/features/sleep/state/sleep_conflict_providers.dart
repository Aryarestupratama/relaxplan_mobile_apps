import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/features/sleep/data/sleep_conflict_repository.dart';

final Provider<SleepConflictRepository> sleepConflictRepositoryProvider =
    Provider<SleepConflictRepository>(
      (ref) => SleepConflictRepository(
        ref.watch(appDatabaseProvider),
        newId: ref.watch(idGeneratorProvider),
        clock: ref.watch(clockProvider),
      ),
    );

/// Riwayat bentrok jam tidur untuk baris "Bentrok jam tidur" di Statistik
/// tidur (TASK-P125).
final StreamProvider<List<SleepConflictRecord>> sleepConflictsProvider =
    StreamProvider<List<SleepConflictRecord>>(
      (ref) => ref.watch(sleepConflictRepositoryProvider).watchAll(),
    );
