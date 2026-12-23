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

  /// Tombol di notifikasi tugas (mockup 30). Nilainya dipakai sebagai ID
  /// aksi Android.
  static const String actionDone = 'done';
  static const String actionSnooze = 'snooze';

  static const String _actionSeparator = '#';

  /// Menggabungkan ID aksi (bila ada) dengan [payload], supaya keduanya
  /// lewat satu aliran ketukan.
  static String withAction(String? actionId, String payload) =>
      actionId == null || actionId.isEmpty
      ? payload
      : '$actionId$_actionSeparator$payload';

  static ({String? action, String? payload}) split(String? value) {
    final int at = value?.indexOf(_actionSeparator) ?? -1;
    if (value == null || at < 0) {
      return (action: null, payload: value);
    }
    return (action: value.substring(0, at), payload: value.substring(at + 1));
  }

  static const String _eventPrefix = 'event:';

  static String forEvent(String eventId) => '$_eventPrefix$eventId';

  /// ID acara dari [payload]; null bila bukan payload acara atau kosong.
  static String? eventIdOf(String? payload) {
    if (payload == null || !payload.startsWith(_eventPrefix)) {
      return null;
    }
    final String id = payload.substring(_eventPrefix.length);
    return id.isEmpty ? null : id;
  }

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
