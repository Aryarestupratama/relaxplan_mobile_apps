/// Satu baris pengingat yang tercatat sudah dijadwalkan (Schema ENT-L03).
class StoredReminder {
  const StoredReminder({
    required this.key,
    required this.notifId,
    required this.fireAt,
    required this.channel,
    required this.signature,
    this.taskId,
  });

  final String key;
  final int notifId;

  /// ISO-8601 tanpa zona.
  final String fireAt;
  final String channel;
  final String signature;
  final String? taskId;
}

/// Catatan lokal pengingat yang sudah dijadwalkan. Implementasi produksi:
/// `ScheduledReminderRepository` (Drift).
abstract interface class ReminderStore {
  Future<Map<String, StoredReminder>> readAll();

  /// Menghapus [deleteKeys] lalu menyimpan [upserts], dalam satu transaksi.
  Future<void> apply({
    required List<StoredReminder> upserts,
    required List<String> deleteKeys,
  });

  Future<void> clear();
}
