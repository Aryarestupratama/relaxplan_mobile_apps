import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/core/time/sleep_window.dart';
import 'package:relaxplan/features/schedule/state/day_agenda.dart';

/// Satu sel pada kisi bulan: tanggal, jumlah tugas, dan tanda bentrok.
class MonthDay {
  const MonthDay({
    required this.date,
    required this.dateText,
    required this.inMonth,
    required this.taskCount,
    required this.hasConflict,
  });

  /// Tanggal kalender pukul 00.00.
  final DateTime date;

  /// `YYYY-MM-DD`.
  final String dateText;

  /// False untuk sel pengisi di awal atau akhir kisi (bulan lain).
  final bool inMonth;

  /// Jumlah tugas semua status pada tanggal ini.
  final int taskCount;

  /// Ada blok waktu yang bertumpuk pada tanggal ini (FR-P022).
  final bool hasConflict;
}

/// Data layar Jadwal bulan (SCR-P25): kisi minggu Senin sampai Minggu untuk
/// bulan yang memuat [selected], dan agenda hari terpilih. Fungsi murni;
/// "hari ini" ditentukan layar lewat `DayClock` (RULE-P033).
class MonthData {
  const MonthData({
    required this.month,
    required this.weeks,
    required this.selected,
    required this.agenda,
  });

  /// [selected] adalah tanggal kalender (jamnya diabaikan). [sleep] bila
  /// ada menandai blok yang melewati jam tidur pada agenda hari terpilih
  /// (FR-P022); sel kisi hanya menandai bentrok antarblok.
  factory MonthData.from({
    required List<Task> tasks,
    required DateTime selected,
    SleepWindow? sleep,
  }) {
    final DateTime day = DateTime(selected.year, selected.month, selected.day);
    final DateTime first = DateTime(day.year, day.month, 1);
    final DateTime last = DateTime(day.year, day.month + 1, 0);
    final DateTime gridStart = FloatingTime.weekStart(first);

    final Map<String, List<Task>> byDate = <String, List<Task>>{};
    for (final Task task in tasks) {
      final String? due = task.dueDate;
      if (due != null) {
        byDate.putIfAbsent(due, () => <Task>[]).add(task);
      }
    }

    final List<List<MonthDay>> weeks = <List<MonthDay>>[];
    DateTime cursor = gridStart;
    while (!cursor.isAfter(last)) {
      final List<MonthDay> row = <MonthDay>[];
      for (int i = 0; i < DateTime.daysPerWeek; i++) {
        row.add(_dayOf(FloatingTime.addDays(cursor, i), first, byDate));
      }
      weeks.add(List<MonthDay>.unmodifiable(row));
      cursor = FloatingTime.addDays(cursor, DateTime.daysPerWeek);
    }

    return MonthData(
      month: first,
      weeks: List<List<MonthDay>>.unmodifiable(weeks),
      selected: day,
      agenda: DayAgenda.from(tasks, FloatingTime.formatDate(day), sleep: sleep),
    );
  }

  /// Tanggal 1 bulan yang ditampilkan.
  final DateTime month;

  /// Enam baris paling banyak, masing-masing tujuh hari (Senin dulu).
  final List<List<MonthDay>> weeks;
  final DateTime selected;
  final DayAgenda agenda;

  static MonthDay _dayOf(
    DateTime date,
    DateTime firstOfMonth,
    Map<String, List<Task>> byDate,
  ) {
    final String text = FloatingTime.formatDate(date);
    final List<Task> tasks = byDate[text] ?? const <Task>[];
    final bool inMonth =
        date.year == firstOfMonth.year && date.month == firstOfMonth.month;
    return MonthDay(
      date: date,
      dateText: text,
      inMonth: inMonth,
      taskCount: tasks.length,
      // Hanya sel bulan ini yang dihitung; sel pengisi tidak ditampilkan.
      hasConflict: inMonth && DayAgenda.from(tasks, text).hasConflict,
    );
  }
}
