import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/api/api_client.dart';
import 'package:relaxplan/core/api/api_providers.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/sync/attachment_uploader.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/core/sync/pull_applier.dart';
import 'package:relaxplan/core/sync/sync_engine.dart';
import 'package:relaxplan/core/sync/sync_state_store.dart';
import 'package:relaxplan/features/attachments/state/attachment_file_providers.dart';
import 'package:relaxplan/features/reminders/state/reminder_providers.dart';

/// Mesin sinkron tunggal. Di-override pada pengujian.
final Provider<SyncEngine> syncEngineProvider = Provider<SyncEngine>((ref) {
  final AppDatabase db = ref.watch(appDatabaseProvider);
  final ApiClient api = ref.watch(apiClientProvider);
  final Outbox outbox = ref.watch(outboxProvider);
  return SyncEngine(
    api: api,
    db: db,
    outbox: outbox,
    state: SyncStateStore(db, newId: ref.watch(idGeneratorProvider)),
    applier: PullApplier(db),
    clock: ref.watch(clockProvider),
    onRemoteChanges: () => ref.read(reminderSchedulerProvider).replan(),
    uploader: AttachmentUploader(
      api: api,
      db: db,
      outbox: outbox,
      files: ref.watch(attachmentFileStoreProvider),
      clock: ref.watch(clockProvider),
    ),
  );
});

/// Jumlah mutasi yang menunggu dikirim; berubah setiap ada tulis lokal.
final StreamProvider<int> pendingMutationCountProvider = StreamProvider<int>(
  (ref) => ref.watch(outboxProvider).watchPendingCount(),
);
