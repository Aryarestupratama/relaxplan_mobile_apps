/// Saluran notifikasi Android (ADR-P13, RULE-P071).
///
/// Fase 1 hanya memakai `deadline`; `focus` ditambahkan di TASK-P075;
/// `sleep` dan `sleep_affirmation` di TASK-P077. Tingkat penting saluran
/// tidak bisa diubah setelah dibuat (Android), jadi tiap saluran baru dibuat
/// hanya ketika task yang memakainya dikerjakan.
///
/// `sleep_affirmation` berbunyi tanpa suara, tanpa getar, tanpa heads-up
/// (RULE-P071, FR-P025).
enum ReminderChannel {
  deadline('deadline'),
  focus('focus'),
  sleep('sleep'),
  sleepAffirmation('sleep_affirmation'),

  /// Pengingat acara (TASK-P159, FR-P055).
  event('event');

  const ReminderChannel(this.id);

  /// ID saluran di sistem dan nilai kolom `channel` (Schema ENT-L03).
  final String id;

  /// Saluran dari [id] (kolom `channel` atau `kind`); null bila tak dikenal.
  static ReminderChannel? fromId(String id) {
    for (final ReminderChannel channel in ReminderChannel.values) {
      if (channel.id == id) {
        return channel;
      }
    }
    return null;
  }
}
