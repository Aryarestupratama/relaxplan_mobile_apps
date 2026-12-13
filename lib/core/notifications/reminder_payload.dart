/// Muatan notifikasi: hanya ID (RULE-P045). Judul dan isi tugas tidak
/// pernah masuk ke payload.
abstract final class ReminderPayload {
  static const String _taskPrefix = 'task:';

  /// Notifikasi akhir sesi fokus: membuka layar Fokus (TASK-P075).
  static const String focus = 'focus';

  static bool isFocus(String? payload) => payload == focus;

  /// Pengingat tidur dan pesan tengah tidur (TASK-P077). Hanya membuka
  /// aplikasi; tidak ada layar tujuan (RULE-P045: payload hanya ID).
  static const String sleep = 'sleep';

  static String forTask(String taskId) => '$_taskPrefix$taskId';

  /// ID tugas dari [payload]; null bila bukan payload tugas atau kosong.
  static String? taskIdOf(String? payload) {
    if (payload == null || !payload.startsWith(_taskPrefix)) {
      return null;
    }
    final String id = payload.substring(_taskPrefix.length);
    return id.isEmpty ? null : id;
  }
}
