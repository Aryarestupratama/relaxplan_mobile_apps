import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/core/time/sleep_window.dart';
import 'package:relaxplan/features/schedule/state/day_agenda.dart';

/// Satu hari pada strip minggu: tanggal dan jumlah tugasnya.
class WeekDay {
  const WeekDay({
    required this.date,
    required this.dateText,
    required this.taskCount,
  });

  /// Tanggal kalender pukul 00.00.
  final DateTime date;

  /// `YYYY-MM-DD`.
  final String dateText;
  final int taskCount;
}

/// Data layar Jadwal minggu (SCR-P24): tujuh hari Senin sampai Minggu pada
/// minggu yang memuat [selected], dan agenda hari terpilih. Fungsi murni;
/// "hari ini" ditentukan layar lewat `DayClock` (RULE-P033).
class WeekData {
  const WeekData({
    required this.days,
    required this.selected,
    required this.agenda,
  });

  /// [selected] adalah tanggal kalender (jamnya diabaikan). [sleep] bila
  /// ada menandai blok yang melewati jam tidur pada agenda (FR-P022).
  factory WeekData.from({
    required List<Task> tasks,
    required DateTime selected,
    SleepWindow? sleep,
  }) {
    final DateTime day = DateTime(selected.year, selected.month, selected.day);
    final DateTime start = FloatingTime.weekStart(day);
    final Map<String, int> counts = <String, int>{};
    for (final Task task in tasks) {
      final String? due = task.dueDate;
      if (due != null) {
        counts[due] = (counts[due] ?? 0) + 1;
      }
    }
    final List<WeekDay> days = <WeekDay>[
      for (int i = 0; i < DateTime.daysPerWeek; i++)
        _dayOf(FloatingTime.addDays(start, i), counts),
    ];
    return WeekData(
      days: days,
      selected: day,
      agenda: DayAgenda.from(tasks, FloatingTime.formatDate(day), sleep: sleep),
    );
  }

  final List<WeekDay> days;
  final DateTime selected;
  final DayAgenda agenda;

  static WeekDay _dayOf(DateTime date, Map<String, int> counts) {
    final String text = FloatingTime.formatDate(date);
    return WeekDay(date: date, dateText: text, taskCount: counts[text] ?? 0);
  }
}
