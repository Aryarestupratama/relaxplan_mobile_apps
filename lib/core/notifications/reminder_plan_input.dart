import 'package:relaxplan/core/notifications/planned_reminder.dart';
import 'package:relaxplan/core/notifications/sleep_reminder_planner.dart';

/// Data lokal yang dibutuhkan untuk menyusun jadwal pengingat.
class ReminderPlanInput {
  const ReminderPlanInput({
    required this.tasks,
    required this.reminderOffsets,
    required this.hideTitleOnLockscreen,
    this.sleep,
    this.events = const <ReminderEvent>[],
  });

  /// Tugas belum selesai yang punya tenggat.
  final List<ReminderTask> tasks;

  /// Acara yang belum dihapus (FR-P055).
  final List<ReminderEvent> events;

  /// Nilai mentah `reminder_offsets` (Schema ENT-P05).
  final String reminderOffsets;
  final bool hideTitleOnLockscreen;

  /// Pengaturan tidur (TASK-P077); null berarti tanpa pengingat tidur.
  final SleepPlan? sleep;
}
