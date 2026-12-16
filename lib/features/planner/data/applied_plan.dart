/// Satu tugas yang baru dibuat, untuk ringkasan di layar sukses (mockup 12).
class AppliedPart {
  const AppliedPart({
    required this.date,
    required this.title,
    this.startTime,
    this.endTime,
  });

  /// `YYYY-MM-DD` mengambang (ADR-P05).
  final String date;
  final String title;

  /// `HH:mm`; kosong bila bagian tanpa jam.
  final String? startTime;
  final String? endTime;
}

/// Hasil Terapkan: rencana dan tugas yang baru dibuat. Dasar tombol
/// "Batalkan" selama `AppConstants.undoWindow`.
class AppliedPlan {
  const AppliedPlan({
    required this.planId,
    required this.taskIds,
    required this.appliedAt,
    this.parts = const <AppliedPart>[],
  });

  final String planId;
  final List<String> taskIds;

  /// Tanggal dan judul tiap tugas, terurut menurut tanggal; kosong bila
  /// pemanggil tidak mengisinya (ringkasan tidak ditampilkan).
  final List<AppliedPart> parts;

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
