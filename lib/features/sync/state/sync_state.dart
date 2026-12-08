/// Status sinkron untuk tampilan (Architecture 6.1 langkah 4).
enum SyncStatus {
  /// Semua perubahan lokal sudah di server.
  synced,

  /// Ada perubahan yang menunggu dikirim.
  pending,

  /// Tidak ada koneksi; perubahan aman di perangkat.
  offline,

  /// Sinkron gagal di sisi server; akan dicoba lagi pada pemicu berikutnya.
  failed,
}

/// Apa yang memicu sinkron (Architecture 6.1 langkah 2). Tidak ada proses
/// latar belakang.
enum SyncTrigger { signedIn, resume, mutation, manual }

class SyncState {
  const SyncState({
    this.status = SyncStatus.synced,
    this.isSyncing = false,
    this.recoveredCount = 0,
  });

  final SyncStatus status;
  final bool isSyncing;

  /// Mutasi ditolak server yang barusan dipulihkan dan belum diberitahukan
  /// ke pengguna (pesan ramah satu kali).
  final int recoveredCount;

  SyncState copyWith({
    SyncStatus? status,
    bool? isSyncing,
    int? recoveredCount,
  }) {
    return SyncState(
      status: status ?? this.status,
      isSyncing: isSyncing ?? this.isSyncing,
      recoveredCount: recoveredCount ?? this.recoveredCount,
    );
  }
}
