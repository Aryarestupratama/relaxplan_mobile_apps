import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/error/api_error_kind.dart';
import 'package:relaxplan/core/sync/sync_providers.dart';
import 'package:relaxplan/core/sync/sync_report.dart';
import 'package:relaxplan/features/auth/state/session_controller.dart';
import 'package:relaxplan/features/auth/state/session_state.dart';
import 'package:relaxplan/features/startup/state/update_gate_controller.dart';
import 'package:relaxplan/features/sync/state/sync_state.dart';

/// Pemilik pemicu sinkron dan status sinkron untuk UI (Architecture 6.1).
///
/// Tidak ada pengulangan otomatis (RULE-P044): tiap pemicu paling banyak
/// satu putaran, dan setelah 429 pemicu otomatis diam sampai jeda yang
/// diminta server lewat.
///
/// `build` sengaja ringan (tanpa membaca sesi atau jaringan) agar layar
/// yang hanya menampilkan status tidak menyeret ketergantungan itu.
class SyncController extends Notifier<SyncState> {
  DateTime? _pausedUntil;
  Timer? _debounce;

  @override
  SyncState build() {
    ref.onDispose(() => _debounce?.cancel());
    return const SyncState();
  }

  bool get _canSync {
    final SessionState session = ref.read(sessionControllerProvider);
    return session is SignedIn && session.isVerified;
  }

  /// Menjadwalkan sinkron setelah mutasi, ditunda agar beberapa perubahan
  /// beruntun digabung (6.1 langkah 2).
  void scheduleAfterMutation() {
    _debounce?.cancel();
    _debounce = Timer(
      AppConstants.syncDebounce,
      () => unawaited(request(SyncTrigger.mutation)),
    );
  }

  /// Tarik untuk menyegarkan (pemicu pengguna). Mengembalikan hasilnya
  /// agar layar dapat memberi tahu dengan ramah; `null` bila tidak
  /// dijalankan (belum masuk, atau sedang dalam jeda 429).
  Future<SyncReport?> refresh() => request(SyncTrigger.manual);

  /// Mencoba sinkron sebelum keluar akun (Architecture 6.5). Menunggu
  /// paling lama [AppConstants.signOutSyncWait]; setelah itu pemanggil
  /// memeriksa apakah antrean masih berisi.
  Future<void> syncBeforeSignOut() async {
    await request(SyncTrigger.manual)
        .timeout(AppConstants.signOutSyncWait, onTimeout: () => null);
  }

  /// Satu putaran sinkron. `null` bila tidak dijalankan.
  ///
  /// Versi yang wajib diperbarui tidak menyinkronkan apa pun: antrean tetap di
  /// perangkat sampai aplikasi diperbarui, supaya server tidak menolak (lalu
  /// klien membuang) perubahan dari versi lama.
  Future<SyncReport?> request(SyncTrigger trigger) async {
    if (!_canSync) {
      return null;
    }
    final UpdateGateController gate = ref.read(updateGateProvider.notifier);
    final bool outdated = trigger == SyncTrigger.resume
        ? await gate.check()
        : await gate.resolve();
    // Sesi bisa berakhir selama menunggu.
    if (outdated || !ref.mounted || !_canSync) {
      return null;
    }
    final DateTime now = ref.read(clockProvider)();
    final DateTime? pausedUntil = _pausedUntil;
    if (pausedUntil != null && now.isBefore(pausedUntil)) {
      return null;
    }
    _pausedUntil = null;

    state = state.copyWith(isSyncing: true);
    SyncReport report;
    try {
      report = await ref.read(syncEngineProvider).sync();
    } on Exception {
      // Galat tak terduga (mis. basis data): antrean tetap, tidak ada data
      // pribadi di pesan (RULE-P040).
      report = const SyncReport(outcome: SyncOutcome.failed);
    }
    if (!ref.mounted) {
      return report;
    }

    switch (report.outcome) {
      case SyncOutcome.synced:
        state = state.copyWith(
          status: SyncStatus.synced,
          isSyncing: false,
          recoveredCount: state.recoveredCount + report.rejected,
        );
      case SyncOutcome.offline:
        state = state.copyWith(status: SyncStatus.offline, isSyncing: false);
      case SyncOutcome.rateLimited:
        _pausedUntil = now.add(
          report.retryAfter ?? AppConstants.syncRateLimitFallbackWait,
        );
        state = state.copyWith(status: SyncStatus.pending, isSyncing: false);
      case SyncOutcome.sessionEnded:
        // `SessionController` sudah menanggapi sinyal 401.
        state = state.copyWith(status: SyncStatus.pending, isSyncing: false);
      case SyncOutcome.blocked:
        state = state.copyWith(status: SyncStatus.failed, isSyncing: false);
        if (report.error?.kind == ApiErrorKind.accountInactive) {
          await ref
              .read(sessionControllerProvider.notifier)
              .handleInactiveAccount(report.error?.message ?? '');
        }
      case SyncOutcome.failed:
        state = state.copyWith(status: SyncStatus.failed, isSyncing: false);
    }
    return report;
  }

  /// Pesan "dipulihkan" sudah ditampilkan.
  void acknowledgeRecovered() {
    if (state.recoveredCount != 0) {
      state = state.copyWith(recoveredCount: 0);
    }
  }
}

final NotifierProvider<SyncController, SyncState> syncControllerProvider =
    NotifierProvider<SyncController, SyncState>(SyncController.new);

/// Memasang pemicu otomatis: masuk (sesi terverifikasi) dan mutasi lokal.
/// Dibaca sekali oleh `SyncLifecycleGate`, bukan oleh layar.
final Provider<void> syncTriggersProvider = Provider<void>((ref) {
  ref.listen<SessionState>(sessionControllerProvider, (previous, next) {
    final bool wasReady = previous is SignedIn && previous.isVerified;
    if (next is SignedIn && next.isVerified && !wasReady) {
      unawaited(
        ref.read(syncControllerProvider.notifier).request(SyncTrigger.signedIn),
      );
    }
  }, fireImmediately: true);

  ref.listen<AsyncValue<int>>(pendingMutationCountProvider, (previous, next) {
    final int? count = next.value;
    if (count != null && count > 0 && count != previous?.value) {
      ref.read(syncControllerProvider.notifier).scheduleAfterMutation();
    }
  });
});
