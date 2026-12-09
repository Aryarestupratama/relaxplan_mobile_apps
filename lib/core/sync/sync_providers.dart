import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/api/api_providers.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/sync/pull_applier.dart';
import 'package:relaxplan/core/sync/sync_engine.dart';
import 'package:relaxplan/core/sync/sync_state_store.dart';
import 'package:relaxplan/features/reminders/state/reminder_providers.dart';

/// Mesin sinkron tunggal. Di-override pada pengujian.
final Provider<SyncEngine> syncEngineProvider = Provider<SyncEngine>((ref) {
  final AppDatabase db = ref.watch(appDatabaseProvider);
  return SyncEngine(
    api: ref.watch(apiClientProvider),
    db: db,
    outbox: ref.watch(outboxProvider),
    state: SyncStateStore(db, newId: ref.watch(idGeneratorProvider)),
    applier: PullApplier(db),
    clock: ref.watch(clockProvider),
    onRemoteChanges: () => ref.read(reminderSchedulerProvider).replan(),
  );
});

/// Jumlah mutasi yang menunggu dikirim; berubah setiap ada tulis lokal.
final StreamProvider<int> pendingMutationCountProvider = StreamProvider<int>(
  (ref) => ref.watch(outboxProvider).watchPendingCount(),
);
