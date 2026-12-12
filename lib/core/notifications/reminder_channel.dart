/// Saluran notifikasi Android (ADR-P13, RULE-P071).
///
/// Fase 1 hanya memakai `deadline`; `focus` ditambahkan di TASK-P075.
/// Saluran `sleep` dan `sleep_affirmation` ditambahkan pada task Fase 2 yang
/// memakainya; tingkat penting saluran tidak bisa diubah setelah dibuat,
/// jadi tidak dibuat dulu.
enum ReminderChannel {
  deadline('deadline'),
  focus('focus');

  const ReminderChannel(this.id);

  /// ID saluran di sistem dan nilai kolom `channel` (Schema ENT-L03).
  final String id;
}
