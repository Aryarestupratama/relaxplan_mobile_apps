/// Sesi fokus atau jeda yang sudah berakhir atau dihentikan, siap dicatat.
///
/// Hanya angka, cap waktu, dan ID tugas opsional; tidak memuat judul atau isi
/// tugas (RULE-P040).
class FocusSessionDraft {
  const FocusSessionDraft({
    required this.kind,
    required this.plannedSeconds,
    required this.actualSeconds,
    required this.startedAt,
    required this.endedAt,
    this.taskId,
    this.completed = false,
  });

  /// Salah satu nilai `FocusKind`.
  final String kind;
  final int plannedSeconds;
  final int actualSeconds;
  final DateTime startedAt;
  final DateTime endedAt;
  final String? taskId;

  /// `true` bila selesai penuh, `false` bila dihentikan lebih awal.
  final bool completed;
}
