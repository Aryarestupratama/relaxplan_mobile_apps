/// Hasil Terapkan: rencana dan tugas yang baru dibuat. Dasar tombol
/// "Batalkan" selama `AppConstants.undoWindow`.
class AppliedPlan {
  const AppliedPlan({
    required this.planId,
    required this.taskIds,
    required this.appliedAt,
  });

  final String planId;
  final List<String> taskIds;

  /// Jam sistem saat diterapkan; acuan jendela batal.
  final DateTime appliedAt;

  int get taskCount => taskIds.length;
}

/// Hasil "Batalkan".
enum PlanUndoResult {
  /// Semua tugas rencana (dan rencananya) sudah dihapus.
  undone,

  /// Ada tugas yang statusnya sudah bukan Belum; tidak ada yang dihapus
  /// (Architecture 6.2 langkah 4).
  blocked,

  /// Tidak ada lagi tugas atau rencana yang hidup.
  nothingToUndo,

  /// Gagal menulis ke basis data (hanya diberikan oleh controller).
  failed,
}
