import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';

/// Keterangan waktu di sheet Pengingat (mockup 28), mis. "Hari ini 16.00 ·
/// 30 menit lagi". Fungsi murni. Sisa waktu hanya tampil bila jamnya belum
/// lewat dan kurang dari satu hari; yang sudah lewat tidak diberi keterangan
/// (RULE-P046).
abstract final class ReminderSheetLabels {
  static const int _minutesPerDay = 24 * 60;

  /// Kosong bila tugas tanpa tanggal.
  static String when({
    required Task task,
    required DayClock clock,
    required DateTime now,
  }) {
    final String? date = task.dueDate;
    if (date == null) {
      return '';
    }
    final String day = TaskLabels.due(dueDate: date, clock: clock, now: now);
    final String? time = task.startTime ?? task.dueTime;
    if (time == null) {
      return day;
    }
    final String head = '$day ${TaskLabels.time(time)}';
    final String? left = _remaining(date, time, now);
    return left == null ? head : '$head · $left';
  }

  static String? _remaining(String date, String time, DateTime now) {
    final DateTime? day = FloatingTime.parseDate(date);
    final ({int hour, int minute})? at = FloatingTime.parseTime(time);
    if (day == null || at == null) {
      return null;
    }
    final int minutes = DateTime(
      day.year,
      day.month,
      day.day,
      at.hour,
      at.minute,
    ).difference(now).inMinutes;
    if (minutes <= 0 || minutes >= _minutesPerDay) {
      return null;
    }
    return AppTexts.reminderSheetIn(minutes);
  }
}
