import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/core/db/app_database.dart';

/// Bentuk `data` mutasi `event_reminder` (Schema ENT-P13).
JsonMap eventReminderSyncData(EventReminder event) {
  return <String, Object?>{
    'title': event.title,
    'note': event.note,
    'starts_on': event.startsOn,
    'starts_at': event.startsAt,
    'reminder_offsets': event.reminderOffsets,
    'repeat_rule': event.repeatRule,
    'client_updated_at': event.updatedAt,
  };
}
