import 'package:intl/intl.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/notifications/repeat_rule.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';

/// Teks tampilan untuk tugas (tenggat, prioritas, estimasi). Fungsi murni
/// agar mudah diuji; memerlukan data tanggal bahasa Indonesia sudah
/// diinisialisasi (`initializeDateFormatting('id')` di `bootstrap`).
abstract final class TaskLabels {
  static const String _locale = 'id';

  static String priority(int priority) {
    switch (priority) {
      case TaskPriority.high:
        return AppTexts.priorityHigh;
      case TaskPriority.low:
        return AppTexts.priorityLow;
      default:
        return AppTexts.priorityMedium;
    }
  }

  static String status(int status) {
    switch (status) {
      case TaskStatus.doing:
        return AppTexts.statusDoing;
      case TaskStatus.done:
        return AppTexts.statusDone;
      default:
        return AppTexts.statusTodo;
    }
  }

  /// Estimasi dalam menit menjadi teks pendek ("45 mnt", "2 jam", "1 jam 30
  /// mnt").
  static String estimate(int minutes) {
    const int minutesPerHour = 60;
    if (minutes < minutesPerHour) {
      return AppTexts.estimateMinutes(minutes);
    }
    final int hours = minutes ~/ minutesPerHour;
    final int rest = minutes % minutesPerHour;
    return rest == 0
        ? AppTexts.estimateHours(hours)
        : AppTexts.estimateHoursMinutes(hours, rest);
  }

  /// Aturan ulang dalam satu kalimat, mis. "Tiap minggu, Sen dan Kam".
  static String repeat(RepeatRule rule) {
    final String head = switch (rule.freq) {
      RepeatFreq.daily => AppTexts.detailEveryDay,
      RepeatFreq.weekly => AppTexts.detailEveryWeek,
      RepeatFreq.monthly => AppTexts.detailEveryMonth,
      RepeatFreq.yearly => AppTexts.detailEveryYear,
    };
    if (rule.freq != RepeatFreq.weekly || rule.weekdays.isEmpty) {
      return head;
    }
    final List<String> days = <String>[
      for (final int d in rule.weekdays.toList()..sort())
        AppTexts.repeatWeekdayShort[d - 1],
    ];
    final String last = days.removeLast();
    return days.isEmpty
        ? '$head, $last'
        : '$head, ${days.join(', ')} dan $last';
  }

  /// `HH:mm` menjadi `HH.mm` (kebiasaan penulisan Indonesia).
  static String time(String dueTime) => dueTime.replaceFirst(':', '.');

  /// Tenggat singkat: "Hari ini", "Besok", atau "9 Des" (dengan tahun bila
  /// bukan tahun hari ini), ditambah jam bila ada.
  static String due({
    required String dueDate,
    String? dueTime,
    required DayClock clock,
    required DateTime now,
  }) {
    final String today = clock.displayDate(now);
    final int? diff = FloatingTime.daysBetween(today, dueDate);
    final String day;
    if (diff == 0) {
      day = AppTexts.today;
    } else if (diff == 1) {
      day = AppTexts.tomorrow;
    } else {
      final DateTime? date = FloatingTime.parseDate(dueDate);
      final DateTime? current = FloatingTime.parseDate(today);
      if (date == null) {
        day = dueDate;
      } else {
        final bool sameYear = current != null && current.year == date.year;
        day = DateFormat(sameYear ? 'd MMM' : 'd MMM y', _locale).format(date);
      }
    }
    return dueTime == null ? day : '$day, ${time(dueTime)}';
  }

  /// Tanggal lengkap untuk pil tanggal, mis. "Sen, 7 Des 2026".
  static String fullDate(String dueDate) {
    final DateTime? date = FloatingTime.parseDate(dueDate);
    if (date == null) {
      return dueDate;
    }
    return DateFormat('EEE, d MMM y', _locale).format(date);
  }

  /// Tanggal panjang, mis. "Selasa, 15 Desember 2026" (Detail catatan).
  static String longDate(String date) {
    final DateTime? parsed = FloatingTime.parseDate(date);
    if (parsed == null) {
      return date;
    }
    return DateFormat('EEEE, d MMMM y', _locale).format(parsed);
  }

  /// Tanggal di pil formulir (mockup 8): "Jumat, 4 Des", dengan tahun bila
  /// bukan tahun [now].
  static String formDate(String dueDate, {required DateTime now}) {
    final DateTime? date = FloatingTime.parseDate(dueDate);
    if (date == null) {
      return dueDate;
    }
    final String pattern = date.year == now.year
        ? 'EEEE, d MMM'
        : 'EEEE, d MMM y';
    return DateFormat(pattern, _locale).format(date);
  }

  /// Hari dan tanggal tanpa tahun, mis. "Rab, 16 Des".
  static String dayShort(String date) {
    final DateTime? parsed = FloatingTime.parseDate(date);
    return parsed == null
        ? date
        : DateFormat('EEE, d MMM', _locale).format(parsed);
  }

  /// Tanggal ringkas tanpa hari dan tahun, mis. "3 Des" (baris catatan di
  /// Detail tugas).
  static String dayMonth(String date) {
    final DateTime? parsed = FloatingTime.parseDate(date);
    return parsed == null ? date : DateFormat('d MMM', _locale).format(parsed);
  }

  /// Tanggal di pil formulir Bagi dengan AI (mockup 9): "Kam, 3 Des", dengan
  /// tahun bila bukan tahun [now].
  static String shortFormDate(String date, {required DateTime now}) {
    final DateTime? parsed = FloatingTime.parseDate(date);
    if (parsed == null) {
      return date;
    }
    final String pattern = parsed.year == now.year
        ? 'EEE, d MMM'
        : 'EEE, d MMM y';
    return DateFormat(pattern, _locale).format(parsed);
  }

  /// Teks keterlambatan, atau null bila tenggat belum lewat. Nadanya
  /// netral dan tidak memakai kata seru (Design bagian 8).
  static String? overdue({
    required String dueDate,
    String? dueTime,
    required DayClock clock,
    required DateTime now,
  }) {
    if (!clock.isOverdue(dueDate: dueDate, dueTime: dueTime, now: now)) {
      return null;
    }
    final int days = clock.daysLate(dueDate: dueDate, now: now);
    return days >= 1 ? AppTexts.overdueDays(days) : AppTexts.overdueSameDay;
  }

  /// Teks keterlambatan untuk [task], atau null bila tugas sudah selesai,
  /// tanpa tenggat, atau belum lewat tenggat.
  static String? taskOverdue(
    Task task, {
    required DayClock clock,
    required DateTime now,
  }) {
    final String? dueDate = task.dueDate;
    if (task.status == TaskStatus.done || dueDate == null) {
      return null;
    }
    return overdue(
      dueDate: dueDate,
      dueTime: task.dueTime,
      clock: clock,
      now: now,
    );
  }
}
