import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/notifications/planned_reminder.dart';
import 'package:relaxplan/core/notifications/reminder_channel.dart';
import 'package:relaxplan/core/notifications/reminder_payload.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/time/floating_time.dart';

/// Pengaturan tidur yang dibutuhkan untuk menyusun pengingat (Schema
/// ENT-P05): jam tidur `HH:mm`, target tidur dalam menit, dan dua saklar
/// yang dapat dimatikan terpisah (FR-P025).
class SleepPlan {
  const SleepPlan({
    required this.bedtime,
    required this.targetMinutes,
    required this.bedtimeEnabled,
    required this.affirmationEnabled,
  });

  final String bedtime;
  final int targetMinutes;

  /// Pengingat pada jam tidur (saluran `sleep`).
  final bool bedtimeEnabled;

  /// Pesan tanpa suara di titik tengah tidur (saluran `sleep_affirmation`).
  final bool affirmationEnabled;
}

/// Menyusun pengingat tidur harian (FR-P025, RULE-P070, RULE-P073).
/// Fungsi murni: tidak membaca jam, basis data, atau platform.
///
/// Per hari paling banyak dua pengingat: pada jam tidur (`sleep:bedtime:<h>`)
/// dan pada titik tengah tidur, yaitu jam tidur + setengah target
/// (`sleep:mid:<h>`), dengan `<h>` tanggal jam tidur itu. Titik tengah dapat
/// jatuh setelah tengah malam; karena itu hari kemarin ikut dihitung (jam
/// tidur kemarin 23.00 berarti pesan tengah tidur pukul 03.00 hari ini).
///
/// Jendela [AppConstants.sleepReminderWindowDays] lebih pendek dari jendela
/// tugas supaya jatah alarm tidak habis (OQ-AP5, Architecture 6.29).
abstract final class SleepReminderPlanner {
  static List<PlannedReminder> build({
    required SleepPlan plan,
    required DateTime now,
    int windowDays = AppConstants.sleepReminderWindowDays,
  }) {
    final ({int hour, int minute})? time = FloatingTime.parseTime(plan.bedtime);
    if (time == null || (!plan.bedtimeEnabled && !plan.affirmationEnabled)) {
      return const <PlannedReminder>[];
    }
    final DateTime horizon = now.add(Duration(days: windowDays));
    final DateTime today = DateTime.utc(now.year, now.month, now.day);
    final List<PlannedReminder> result = <PlannedReminder>[];
    for (int offset = -1; offset <= windowDays; offset++) {
      final DateTime day = today.add(Duration(days: offset));
      final String dayText = FloatingTime.formatDate(day);
      // UTC supaya hitungan menit tidak terpengaruh pergantian jam musim;
      // hasilnya dibaca kembali sebagai waktu dinding mengambang.
      final DateTime bed = DateTime.utc(
        day.year,
        day.month,
        day.day,
        time.hour,
        time.minute,
      );
      if (plan.bedtimeEnabled) {
        _add(
          result,
          now: now,
          horizon: horizon,
          fireAt: _floating(bed),
          reminder: PlannedReminder(
            key: 'sleep:bedtime:$dayText',
            fireAt: _floating(bed),
            channel: ReminderChannel.sleep,
            title: AppTexts.sleepReminderTitle,
            body: AppTexts.sleepReminderBody,
            payload: ReminderPayload.sleep,
          ),
        );
      }
      if (plan.affirmationEnabled) {
        final DateTime mid = _floating(
          bed.add(Duration(minutes: plan.targetMinutes ~/ 2)),
        );
        _add(
          result,
          now: now,
          horizon: horizon,
          fireAt: mid,
          reminder: PlannedReminder(
            key: 'sleep:mid:$dayText',
            fireAt: mid,
            channel: ReminderChannel.sleepAffirmation,
            title: AppTexts.sleepAffirmationTitle,
            body: AppTexts.sleepAffirmationBody,
            payload: ReminderPayload.sleep,
          ),
        );
      }
    }
    result.sort((a, b) {
      final int byTime = a.fireAt.compareTo(b.fireAt);
      return byTime != 0 ? byTime : a.key.compareTo(b.key);
    });
    return result;
  }

  static void _add(
    List<PlannedReminder> into, {
    required DateTime now,
    required DateTime horizon,
    required DateTime fireAt,
    required PlannedReminder reminder,
  }) {
    if (fireAt.isAfter(now) && !fireAt.isAfter(horizon)) {
      into.add(reminder);
    }
  }

  static DateTime _floating(DateTime utc) {
    return DateTime(utc.year, utc.month, utc.day, utc.hour, utc.minute);
  }
}
