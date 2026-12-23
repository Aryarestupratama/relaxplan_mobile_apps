import 'package:relaxplan/core/notifications/reminder_channel.dart';
import 'package:relaxplan/core/notifications/repeat_rule.dart';

/// Tugas belum selesai yang punya tenggat; masukan [ReminderPlanner].
class ReminderTask {
  const ReminderTask({
    required this.id,
    required this.title,
    required this.dueDate,
    this.dueTime,
    this.reminderOffsets,
  });

  final String id;
  final String title;

  /// `YYYY-MM-DD` mengambang (ADR-P05).
  final String dueDate;

  /// `HH:mm` mengambang; null bila tenggat hanya tanggal.
  final String? dueTime;

  /// `reminder_offsets` milik tugas ini; null mengikuti pengaturan global.
  final String? reminderOffsets;
}

/// Acara (FR-P055); masukan [ReminderPlanner].
class ReminderEvent {
  const ReminderEvent({
    required this.id,
    required this.title,
    required this.startsOn,
    this.startsAt,
    this.reminderOffsets,
    this.repeatRule,
  });

  final String id;
  final String title;

  /// `YYYY-MM-DD` mengambang.
  final String startsOn;

  /// JSON aturan pengulangan ([RepeatRule]); null berarti sekali.
  final String? repeatRule;

  /// `HH:mm` mengambang; null berarti seharian.
  final String? startsAt;

  /// Null memakai bawaan acara.
  final String? reminderOffsets;
}

/// Satu pengingat yang harus ada di jadwal.
class PlannedReminder {
  const PlannedReminder({
    required this.key,
    required this.fireAt,
    required this.channel,
    required this.title,
    required this.body,
    required this.payload,
    this.taskId,
    this.repeat,
  });

  /// Terisi: satu alarm yang diulang sistem (mode bawaan plugin, ADR-P21);
  /// [fireAt] adalah bunyi berikutnya.
  final RepeatFreq? repeat;

  /// Kunci stabil, mis. `task:<id>:offset:60` atau `sleep:bedtime:<tanggal>`
  /// (Schema ENT-L03).
  final String key;

  /// Waktu tembak, tanggal dan jam lokal mengambang (RULE-P033).
  final DateTime fireAt;
  final ReminderChannel channel;

  /// Null untuk pengingat tidur (tidak terkait tugas).
  final String? taskId;
  final String title;
  final String body;

  /// Hanya ID (RULE-P045).
  final String payload;
}
