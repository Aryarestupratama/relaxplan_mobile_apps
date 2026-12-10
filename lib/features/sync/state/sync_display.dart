import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/sync/sync_providers.dart';
import 'package:relaxplan/features/sync/state/sync_controller.dart';
import 'package:relaxplan/features/sync/state/sync_state.dart';

/// Tiga keadaan yang ditampilkan `SyncStatusChip` (CMP-P15). Galat server
/// tampil sebagai "Menunggu sinkron": perubahan tetap aman dan dicoba lagi
/// pada pemicu berikutnya, jadi tidak perlu tampil sebagai galat merah
/// (RULE-P052).
enum SyncDisplay { saved, pending, offline }

/// Fungsi murni: status putaran sinkron terakhir dan jumlah mutasi yang
/// masih di antrean menjadi satu keadaan tampilan.
SyncDisplay syncDisplayOf(SyncStatus status, int pendingCount) {
  if (status == SyncStatus.offline) {
    return SyncDisplay.offline;
  }
  if (pendingCount > 0 ||
      status == SyncStatus.pending ||
      status == SyncStatus.failed) {
    return SyncDisplay.pending;
  }
  return SyncDisplay.saved;
}

final Provider<SyncDisplay> syncDisplayProvider = Provider<SyncDisplay>((ref) {
  final SyncStatus status = ref.watch(
    syncControllerProvider.select((SyncState state) => state.status),
  );
  final int pending = ref.watch(pendingMutationCountProvider).value ?? 0;
  return syncDisplayOf(status, pending);
});

/// Banner offline ditutup ("Mengerti"). Terbuka lagi bila status sempat
/// keluar dari offline lalu offline kembali.
class OfflineBannerDismissed extends Notifier<bool> {
  @override
  bool build() {
    ref.listen<SyncStatus>(
      syncControllerProvider.select((SyncState state) => state.status),
      (SyncStatus? previous, SyncStatus next) {
        if (next != SyncStatus.offline && state) {
          state = false;
        }
      },
    );
    return false;
  }

  void dismiss() => state = true;
}

final NotifierProvider<OfflineBannerDismissed, bool>
offlineBannerDismissedProvider = NotifierProvider<OfflineBannerDismissed, bool>(
  OfflineBannerDismissed.new,
);

/// `OfflineBanner` (CMP-P16) tampil selama putaran sinkron terakhir tidak
/// menjangkau server dan banner belum ditutup.
final Provider<bool> offlineBannerVisibleProvider = Provider<bool>((ref) {
  final bool offline =
      ref.watch(
        syncControllerProvider.select((SyncState state) => state.status),
      ) ==
      SyncStatus.offline;
  if (!offline) {
    return false;
  }
  return !ref.watch(offlineBannerDismissedProvider);
});
