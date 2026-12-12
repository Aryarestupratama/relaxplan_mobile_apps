import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/features/focus/data/focus_active_store.dart';
import 'package:relaxplan/features/focus/data/focus_session_repository.dart';
import 'package:relaxplan/features/reminders/state/setup_providers.dart';

/// Penyimpanan sesi yang sedang berjalan. Di-override pada pengujian.
final Provider<FocusActiveStore> focusActiveStoreProvider =
    Provider<FocusActiveStore>(
      (ref) => SharedFocusActiveStore(ref.watch(sharedPreferencesProvider)),
    );

/// Pencatat sesi yang sudah berakhir (RULE-P034: lokal dan antrean dalam
/// satu transaksi).
final Provider<FocusSessionRepository> focusSessionRepositoryProvider =
    Provider<FocusSessionRepository>((ref) {
      return FocusSessionRepository(
        ref.watch(appDatabaseProvider),
        ref.watch(outboxProvider),
        newId: ref.watch(idGeneratorProvider),
        clock: ref.watch(clockProvider),
      );
    });
