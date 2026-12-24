import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/notes/state/note_providers.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/sleep/data/sleep_stats.dart';
import 'package:relaxplan/features/sleep/state/sleep_log_providers.dart';
import 'package:relaxplan/features/stats/state/stats_providers.dart';
import 'package:relaxplan/features/stats/state/week_stats.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';

/// Angka "Ringkasan minggu ini" di Beranda (mockup 8), Senin s.d. Minggu.
class HomeWeekSummary {
  const HomeWeekSummary({
    required this.focusSeconds,
    required this.averageSleepMinutes,
    required this.done,
    required this.notes,
  });

  factory HomeWeekSummary.from({
    required DateTime monday,
    required List<Task> tasks,
    required List<FocusSession> focus,
    required List<SleepLog> sleep,
    required List<Note> notes,
  }) {
    final WeekStats stats = WeekStats.from(
      monday: monday,
      tasks: tasks,
      focus: focus,
    );
    final String first = FloatingTime.formatDate(monday);
    final String last = FloatingTime.formatDate(
      DateTime(monday.year, monday.month, monday.day + 6),
    );
    return HomeWeekSummary(
      focusSeconds: stats.focusSeconds,
      averageSleepMinutes: SleepStats.summarizeWeek(
        sleep,
        monday,
      ).averageMinutes,
      done: stats.done,
      notes: notes
          .where(
            (Note n) =>
                !n.isDeleted &&
                n.noteDate.compareTo(first) >= 0 &&
                n.noteDate.compareTo(last) <= 0,
          )
          .length,
    );
  }

  final int focusSeconds;

  /// Rata-rata durasi tidur yang dicatat; `null` bila belum ada catatan.
  final int? averageSleepMinutes;
  final int done;
  final int notes;
}

final Provider<HomeWeekSummary> homeWeekSummaryProvider =
    Provider<HomeWeekSummary>((ref) {
      final DayClock clock = ref.watch(dayClockProvider);
      final DateTime now = ref.watch(clockProvider)();
      final DateTime today =
          FloatingTime.parseDate(clock.displayDate(now)) ?? now;
      return HomeWeekSummary.from(
        monday: WeekStats.mondayOf(today),
        tasks: ref.watch(tasksProvider).value ?? const <Task>[],
        focus:
            ref.watch(statsFocusProvider).value ?? const <FocusSession>[],
        sleep: ref.watch(sleepLogsProvider).value ?? const <SleepLog>[],
        notes: ref.watch(notesProvider).value ?? const <Note>[],
      );
    });
