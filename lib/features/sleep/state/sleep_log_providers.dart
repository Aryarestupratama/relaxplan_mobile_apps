import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/features/sleep/data/sleep_log_repository.dart';

final Provider<SleepLogRepository> sleepLogRepositoryProvider =
    Provider<SleepLogRepository>(
      (ref) => SleepLogRepository(
        ref.watch(appDatabaseProvider),
        ref.watch(outboxProvider),
        newId: ref.watch(idGeneratorProvider),
        clock: ref.watch(clockProvider),
      ),
    );

/// Semua catatan tidur, satu per tanggal, tanggal terbaru dulu. Dipakai UI
/// dan Statistik mulai TASK-P123.
final StreamProvider<List<SleepLog>> sleepLogsProvider =
    StreamProvider<List<SleepLog>>(
      (ref) => ref.watch(sleepLogRepositoryProvider).watchAll(),
    );
