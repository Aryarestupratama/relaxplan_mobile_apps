import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/notifications/planned_reminder.dart';
import 'package:relaxplan/core/notifications/reminder_channel.dart';
import 'package:relaxplan/core/notifications/reminder_offsets.dart';
import 'package:relaxplan/core/notifications/reminder_payload.dart';
import 'package:relaxplan/core/notifications/repeat_rule.dart';
import 'package:relaxplan/core/notifications/sleep_reminder_planner.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/time/floating_time.dart';

/// Menyusun daftar pengingat tenggat dari data lokal (RULE-P070,
/// Architecture 6.3). Fungsi murni: tidak membaca jam, basis data, atau
/// platform; jam diberikan pemanggil.
///
/// Aturan:
/// - Acara (FR-P055): selisih milik acara, atau bawaan acara. Acara tidak
///   dibatasi jendela hari; bila melewati batas jumlah, yang terdekat
///   didahulukan. Seri mengikuti [RepeatRule]
///   (TASK-P161a). Seri sederhana memakai satu alarm berulang per hari dan
///   selisih (TASK-P161c, ADR-P21 butir 1).
/// - Tugas dengan jam: satu pengingat per selisih menit pada
///   `reminder_offsets` tugas itu, atau pada pengaturan global bila kosong
///   (bawaan 1 hari sebelum, 1 jam sebelum, saat tenggat).
/// - Tugas hanya bertanggal: selisih dibulatkan ke hari (`menit ~/ 1440`) dan
///   pengingat berbunyi pada [AppConstants.reminderDateOnlyHour] di hari itu;
///   selisih yang jatuh di hari yang sama digabung menjadi satu (`[Assumption]`
///   OQ-P24).
/// - Pengingat yang waktunya sudah lewat, atau lebih jauh dari jendela, tidak
///   dibuat. Hasil diurutkan menurut waktu lalu kunci dan dipotong pada
///   batas maksimum (jendela bergulir, ADR-P06).
/// - [sleep] (TASK-P077) menambah pengingat tidur harian
///   ([SleepReminderPlanner]); jatahnya dihitung lebih dulu dari batas
///   [maxReminders], sisanya untuk tugas. Tanpa [sleep], hasilnya sama
///   dengan sebelum Fase 2.
/// - Bila [hideTitle] aktif, judul notifikasi diganti teks netral
///   ([AppTexts.reminderTitleHidden]); judul tugas tidak muncul di judul,
///   isi, maupun payload (RULE-P045, OQ-P30). Isi pengingat hanya memuat
///   waktu.
abstract final class ReminderPlanner {
  static List<PlannedReminder> build({
    required Iterable<ReminderTask> tasks,
    required String reminderOffsets,
    required DateTime now,
    bool hideTitle = false,
    SleepPlan? sleep,
    Iterable<ReminderEvent> events = const <ReminderEvent>[],
    int windowDays = AppConstants.reminderWindowDays,
    int maxReminders = AppConstants.maxScheduledReminders,
  }) {
    if (maxReminders <= 0) {
      return const <PlannedReminder>[];
    }
    // Pengingat tidur memakai jatahnya lebih dulu (dua alarm per hari dalam
    // jendela sendiri); tugas mengisi sisa batas (OQ-AP5, Architecture 6.29).
    final List<PlannedReminder> sleepReminders = sleep == null
        ? const <PlannedReminder>[]
        : _first(
            SleepReminderPlanner.build(plan: sleep, now: now),
            maxReminders,
          );
    final List<PlannedReminder> taskReminders = _taskReminders(
      tasks: tasks,
      reminderOffsets: reminderOffsets,
      now: now,
      hideTitle: hideTitle,
      windowDays: windowDays,
      maxReminders: maxReminders - sleepReminders.length,
    );
    // Tugas dan acara berbagi sisa jatah menurut waktu terdekat.
    final List<PlannedReminder> shared = <PlannedReminder>[
      ...taskReminders,
      ..._eventReminders(events: events, now: now, hideTitle: hideTitle),
    ]..sort(_byTimeThenKey);
    return <PlannedReminder>[
      ..._first(shared, maxReminders - sleepReminders.length),
      ...sleepReminders,
    ]..sort(_byTimeThenKey);
  }

  static List<PlannedReminder> _eventReminders({
    required Iterable<ReminderEvent> events,
    required DateTime now,
    required bool hideTitle,
  }) {
    final List<PlannedReminder> result = <PlannedReminder>[];
    for (final ReminderEvent event in events) {
      final DateTime? start = FloatingTime.parseDate(event.startsOn);
      if (start == null) {
        continue;
      }
      final ({int hour, int minute})? time = FloatingTime.parseTime(
        event.startsAt,
      );
      final String? own = event.reminderOffsets;
      List<int> offsets = own != null
          ? ReminderOffsets.parse(own)
          : time == null
          ? AppConstants.eventAllDayOffsets
          : AppConstants.eventTimedOffsets;
      final RepeatRule? rule = RepeatRule.parse(event.repeatRule);
      if (rule?.freq == RepeatFreq.daily &&
          offsets.length > AppConstants.dailyRepeatMaxOffsets) {
        // Urut dari terbesar: simpan yang paling dekat dengan acara.
        offsets = offsets.sublist(
          offsets.length - AppConstants.dailyRepeatMaxOffsets,
        );
      }
      if (rule != null) {
        final List<PlannedReminder>? native = _nativeSeries(
          event,
          rule,
          start,
          time,
          offsets,
          now: now,
          hideTitle: hideTitle,
        );
        if (native != null) {
          result.addAll(native);
          continue;
        }
      }
      // Seri berakhir dijadwalkan seluruhnya (dibatasi jatah total); seri
      // tanpa akhir hanya beberapa kemunculan berikutnya (ADR-P21).
      final int? ahead = rule == null || rule.isBounded
          ? null
          : AppConstants.repeatAhead[rule.freq.index];
      int taken = 0;
      int added = 0;
      for (final DateTime date
          in rule?.occurrences(start) ?? <DateTime>[start]) {
        final List<PlannedReminder> reminders = _occurrence(
          event,
          date,
          time,
          offsets,
          repeating: rule != null,
          now: now,
          hideTitle: hideTitle,
        );
        if (reminders.isEmpty) {
          continue;
        }
        result.addAll(reminders);
        taken++;
        added += reminders.length;
        // Satu seri tidak pernah butuh lebih dari jatah total.
        if (taken == ahead || added >= AppConstants.maxScheduledReminders) {
          break;
        }
      }
    }
    return result;
  }

  /// Kunci pengingat yang alarmnya diulang sistem. Alarm seperti ini tetap
  /// terdaftar walau waktu tembak tercatatnya sudah lewat.
  static bool isRepeatingKey(String key) =>
      key.startsWith('event:') && key.contains(':rep:');

  /// Waktu pada periode sebelum ([step] -1) atau sesudah ([step] 1) [at].
  /// Aman untuk bulanan karena mode bawaan hanya dipakai sampai tanggal 28.
  static DateTime shiftPeriod(DateTime at, RepeatFreq freq, int step) {
    return DateTime(
      at.year + (freq == RepeatFreq.yearly ? step : 0),
      at.month + (freq == RepeatFreq.monthly ? step : 0),
      at.day +
          switch (freq) {
            RepeatFreq.daily => step,
            RepeatFreq.weekly => 7 * step,
            RepeatFreq.monthly || RepeatFreq.yearly => 0,
          },
      at.hour,
      at.minute,
    );
  }

  /// Seri sebagai alarm berulang, atau null bila harus diperluas. Syarat
  /// (ADR-P21 butir 1): tanpa akhir; bulanan tanggal 1 s.d. 28; bukan 29
  /// Februari; selisih tidak menyeberang bulan (bulanan dan tahunan). Plugin
  /// berbunyi pada waktu cocok pertama setelah sekarang, jadi bunyi pertama
  /// setiap alarm tidak boleh punya waktu cocok yang lebih awal.
  static List<PlannedReminder>? _nativeSeries(
    ReminderEvent event,
    RepeatRule rule,
    DateTime start,
    ({int hour, int minute})? time,
    List<int> offsets, {
    required DateTime now,
    required bool hideTitle,
  }) {
    final RepeatFreq freq = rule.freq;
    if (rule.isBounded ||
        (freq == RepeatFreq.monthly && start.day > 28) ||
        (freq == RepeatFreq.yearly && start.month == 2 && start.day == 29)) {
      return null;
    }
    final Set<int> distinct = <int>{
      for (final int offset in offsets)
        time == null ? offset ~/ AppConstants.minutesPerDay : offset,
    };
    final bool weekly = freq == RepeatFreq.weekly;
    final int days = weekly && rule.weekdays.isNotEmpty
        ? rule.weekdays.length
        : 1;
    final int wanted = days * distinct.length;
    final Map<String, PlannedReminder> slots = <String, PlannedReminder>{};
    if (wanted == 0) {
      return const <PlannedReminder>[];
    }
    // Beberapa kemunculan pertama cukup untuk mengisi semua slot.
    for (final DateTime date in rule.occurrences(start).take(60)) {
      for (final PlannedReminder r in _occurrence(
        event,
        date,
        time,
        offsets,
        repeating: true,
        now: now,
        hideTitle: hideTitle,
      )) {
        // Akhiran kunci kemunculan: `offset:<menit>` atau `day:<hari>`.
        final String suffix = r.key
            .split(':')
            .reversed
            .take(2)
            .toList()
            .reversed
            .join(':');
        final String key =
            'event:${event.id}:rep:${weekly ? date.weekday : 0}:$suffix';
        if (slots.containsKey(key)) {
          continue;
        }
        final bool crossesMonth =
            (freq == RepeatFreq.monthly || freq == RepeatFreq.yearly) &&
            r.fireAt.month != date.month;
        if (crossesMonth || shiftPeriod(r.fireAt, freq, -1).isAfter(now)) {
          return null;
        }
        slots[key] = PlannedReminder(
          key: key,
          fireAt: r.fireAt,
          channel: r.channel,
          title: r.title,
          body: r.body,
          payload: r.payload,
          repeat: freq,
        );
      }
      if (slots.length >= wanted) {
        return slots.values.toList();
      }
    }
    return null;
  }

  static List<PlannedReminder> _occurrence(
    ReminderEvent event,
    DateTime date,
    ({int hour, int minute})? time,
    List<int> offsets, {
    required bool repeating,
    required DateTime now,
    required bool hideTitle,
  }) {
    final String day = FloatingTime.formatDate(date);
    // Kunci acara sekali tetap sama dengan sebelumnya.
    final String base = repeating
        ? 'event:${event.id}:$day'
        : 'event:${event.id}';
    final Set<String> seen = <String>{};
    final List<PlannedReminder> result = <PlannedReminder>[];
    for (final int offset in offsets) {
      final DateTime fireAt;
      final String key;
      if (time == null) {
        final int days = offset ~/ AppConstants.minutesPerDay;
        final DateTime fireDay = DateTime.utc(
          date.year,
          date.month,
          date.day,
        ).subtract(Duration(days: days));
        fireAt = DateTime(
          fireDay.year,
          fireDay.month,
          fireDay.day,
          AppConstants.reminderDateOnlyHour,
        );
        key = '$base:day:$days';
      } else {
        fireAt = _floating(
          DateTime.utc(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          ).subtract(Duration(minutes: offset)),
        );
        key = '$base:offset:$offset';
      }
      if (!fireAt.isAfter(now) || !seen.add(key)) {
        continue;
      }
      final int daysLeft =
          FloatingTime.daysBetween(FloatingTime.formatDate(fireAt), day) ?? 0;
      result.add(
        PlannedReminder(
          key: key,
          fireAt: fireAt,
          channel: ReminderChannel.event,
          title: hideTitle ? AppTexts.reminderEventTitleHidden : event.title,
          body: AppTexts.reminderBody(
            when: _when(daysLeft),
            time: time == null ? null : event.startsAt?.replaceAll(':', '.'),
          ),
          payload: ReminderPayload.forEvent(event.id),
        ),
      );
    }
    return result;
  }

  static List<PlannedReminder> _first(List<PlannedReminder> list, int count) {
    return list.length <= count ? list : list.sublist(0, count);
  }

  static int _byTimeThenKey(PlannedReminder a, PlannedReminder b) {
    final int byTime = a.fireAt.compareTo(b.fireAt);
    return byTime != 0 ? byTime : a.key.compareTo(b.key);
  }

  static List<PlannedReminder> _taskReminders({
    required Iterable<ReminderTask> tasks,
    required String reminderOffsets,
    required DateTime now,
    required bool hideTitle,
    required int windowDays,
    required int maxReminders,
  }) {
    final List<int> globalOffsets = ReminderOffsets.parse(reminderOffsets);
    if (maxReminders <= 0) {
      return const <PlannedReminder>[];
    }
    final DateTime horizon = now.add(Duration(days: windowDays));
    final List<PlannedReminder> all = <PlannedReminder>[];
    for (final ReminderTask task in tasks) {
      final DateTime? date = FloatingTime.parseDate(task.dueDate);
      if (date == null) {
        continue;
      }
      // Pilihan tugas menang atas pengaturan global (OQ-P77).
      final String? own = task.reminderOffsets;
      final List<int> offsets = own == null
          ? globalOffsets
          : ReminderOffsets.parse(own);
      if (offsets.isEmpty) {
        continue;
      }
      final ({int hour, int minute})? time = FloatingTime.parseTime(
        task.dueTime,
      );
      all.addAll(
        time == null
            ? _dateOnly(task, date, offsets, hideTitle: hideTitle)
            : _timed(task, date, time, offsets, hideTitle: hideTitle),
      );
    }
    final List<PlannedReminder> inWindow =
        all
            .where((r) => r.fireAt.isAfter(now) && !r.fireAt.isAfter(horizon))
            .toList()
          ..sort(_byTimeThenKey);
    return _first(inWindow, maxReminders);
  }

  static List<PlannedReminder> _timed(
    ReminderTask task,
    DateTime date,
    ({int hour, int minute}) time,
    List<int> offsets, {
    required bool hideTitle,
  }) {
    // Dihitung di UTC agar selisih menit tidak terpengaruh pergantian jam
    // musim; hasilnya dibaca kembali sebagai waktu dinding mengambang.
    final DateTime due = DateTime.utc(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    final String? dueTime = task.dueTime;
    final String shownTime = (dueTime ?? '').replaceAll(':', '.');
    return <PlannedReminder>[
      for (final int offset in offsets)
        _reminder(
          task: task,
          key: 'task:${task.id}:offset:$offset',
          fireAt: _floating(due.subtract(Duration(minutes: offset))),
          time: shownTime,
          hideTitle: hideTitle,
        ),
    ];
  }

  static List<PlannedReminder> _dateOnly(
    ReminderTask task,
    DateTime date,
    List<int> offsets, {
    required bool hideTitle,
  }) {
    final DateTime dueDay = DateTime.utc(date.year, date.month, date.day);
    final Set<int> seenDays = <int>{};
    final List<PlannedReminder> result = <PlannedReminder>[];
    for (final int offset in offsets) {
      final int days = offset ~/ AppConstants.minutesPerDay;
      if (!seenDays.add(days)) {
        continue;
      }
      final DateTime day = dueDay.subtract(Duration(days: days));
      result.add(
        _reminder(
          task: task,
          key: 'task:${task.id}:day:$days',
          fireAt: DateTime(
            day.year,
            day.month,
            day.day,
            AppConstants.reminderDateOnlyHour,
          ),
          hideTitle: hideTitle,
        ),
      );
    }
    return result;
  }

  static PlannedReminder _reminder({
    required ReminderTask task,
    required String key,
    required DateTime fireAt,
    required bool hideTitle,
    String? time,
  }) {
    final int days =
        FloatingTime.daysBetween(
          FloatingTime.formatDate(fireAt),
          task.dueDate,
        ) ??
        0;
    return PlannedReminder(
      key: key,
      fireAt: fireAt,
      channel: ReminderChannel.deadline,
      taskId: task.id,
      title: hideTitle ? AppTexts.reminderTitleHidden : task.title,
      body: AppTexts.reminderBody(when: _when(days), time: time),
      payload: ReminderPayload.forTask(task.id),
    );
  }

  static String _when(int days) {
    if (days <= 0) {
      return AppTexts.reminderDueToday;
    }
    if (days == 1) {
      return AppTexts.reminderDueTomorrow;
    }
    return AppTexts.reminderDueInDays(days);
  }

  static DateTime _floating(DateTime utc) {
    return DateTime(utc.year, utc.month, utc.day, utc.hour, utc.minute);
  }
}
