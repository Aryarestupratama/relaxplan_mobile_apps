import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/notifications/repeat_rule.dart';
import 'package:relaxplan/core/time/floating_time.dart';

/// Menit mulai acara sejak 00.00; null bila seharian.
int? eventStartMinutes(EventReminder event) {
  final ({int hour, int minute})? time = FloatingTime.parseTime(event.startsAt);
  return time == null ? null : time.hour * 60 + time.minute;
}

/// Acara yang jatuh pada [date] (`YYYY-MM-DD`), termasuk kemunculan seri
/// berulang. Fungsi murni.
List<EventReminder> eventsOn(List<EventReminder> all, String date) {
  bool occurs(EventReminder event) {
    final RepeatRule? rule = RepeatRule.parse(event.repeatRule);
    final DateTime? start = FloatingTime.parseDate(event.startsOn);
    if (rule == null || start == null) {
      return event.startsOn == date;
    }
    for (final DateTime occurrence in rule.occurrences(start)) {
      final int order = FloatingTime.formatDate(occurrence).compareTo(date);
      if (order >= 0) {
        return order == 0;
      }
    }
    return false;
  }

  return <EventReminder>[
    for (final EventReminder event in all)
      if (occurs(event)) event,
  ];
}
