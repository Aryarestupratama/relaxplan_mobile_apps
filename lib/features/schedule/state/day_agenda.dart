import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/core/time/sleep_window.dart';
import 'package:relaxplan/features/schedule/state/block_conflicts.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_list_model.dart';

/// Blok waktu pada timeline satu hari (FR-P021): tugas dengan jam mulai.
class TimeBlock {
  const TimeBlock({
    required this.task,
    required this.start,
    required this.end,
    required this.startMinutes,
  });

  final Task task;

  /// `HH:mm` mengambang.
  final String start;

  /// `HH:mm`; null bila tugas hanya punya jam mulai atau jam selesainya
  /// tidak sah (tidak setelah jam mulai).
  final String? end;

  /// Menit sejak pukul 00.00, untuk mengurutkan.
  final int startMinutes;

  /// Menit sejak pukul 00.00 saat blok berakhir. Tanpa jam selesai sah, blok
  /// dianggap berlangsung [AppConstants.defaultBlockMinutes] (OQ-P42).
  int get endMinutes {
    final ({int hour, int minute})? parsed = FloatingTime.parseTime(end);
    if (parsed == null) {
      return startMinutes + AppConstants.defaultBlockMinutes;
    }
    return parsed.hour * 60 + parsed.minute;
  }
}

/// Isi satu hari pada Jadwal minggu: blok waktu berurutan dan tugas lain
/// pada tanggal itu yang tidak punya jam mulai. Fungsi murni.
class DayAgenda {
  const DayAgenda({
    required this.date,
    required this.blocks,
    required this.untimed,
    this.conflictGroups = const <List<String>>[],
    this.pastBedtimeIds = const <String>{},
  });

  /// Tugas yang tenggatnya [date] (`YYYY-MM-DD`) dari [tasks]. Blok diurutkan
  /// menurut jam mulai, lalu jam selesai (tanpa jam selesai paling akhir),
  /// lalu judul. Tugas tanpa blok memakai urutan daftar tugas: belum
  /// selesai dulu, selesai di bawahnya. Bila [sleep] diberikan, blok yang
  /// melewati jendela tidur ditandai di [pastBedtimeIds] (FR-P022).
  factory DayAgenda.from(List<Task> tasks, String date, {SleepWindow? sleep}) {
    final List<TimeBlock> blocks = <TimeBlock>[];
    final List<Task> rest = <Task>[];
    for (final Task task in tasks) {
      if (task.dueDate != date) {
        continue;
      }
      final TimeBlock? block = _blockOf(task);
      if (block == null) {
        rest.add(task);
      } else {
        blocks.add(block);
      }
    }
    blocks.sort(_compareBlocks);
    final TaskListModel ordered = TaskListModel.from(rest);
    return DayAgenda(
      date: date,
      blocks: blocks,
      untimed: <Task>[...ordered.active, ...ordered.done],
      conflictGroups: _conflictsOf(blocks),
      pastBedtimeIds: _pastBedtimeOf(blocks, sleep),
    );
  }

  final String date;
  final List<TimeBlock> blocks;
  final List<Task> untimed;

  /// Kelompok ID tugas yang blok waktunya saling bertumpuk pada hari ini
  /// (FR-P022), berurutan menurut jam mulai. Tugas selesai tidak dihitung.
  final List<List<String>> conflictGroups;

  /// ID tugas yang blok waktunya melewati jam tidur (FR-P022, bagian
  /// kedua; OQ-P42d). Kosong bila jendela tidur tidak diberikan. Tugas
  /// selesai tidak dihitung.
  final Set<String> pastBedtimeIds;

  /// Semua ID pada [conflictGroups].
  Set<String> get conflictIds => <String>{
    for (final List<String> group in conflictGroups) ...group,
  };

  bool get hasConflict => conflictGroups.isNotEmpty;

  bool isConflict(Task task) =>
      conflictGroups.any((List<String> group) => group.contains(task.id));

  bool isPastBedtime(Task task) => pastBedtimeIds.contains(task.id);

  bool get isEmpty => blocks.isEmpty && untimed.isEmpty;

  int get taskCount => blocks.length + untimed.length;

  static List<List<String>> _conflictsOf(List<TimeBlock> blocks) {
    return BlockConflicts.groups(<BlockSpan>[
      for (final TimeBlock block in blocks)
        if (block.task.status != TaskStatus.done)
          BlockSpan(
            id: block.task.id,
            start: block.startMinutes,
            end: block.endMinutes,
          ),
    ]);
  }

  static Set<String> _pastBedtimeOf(
    List<TimeBlock> blocks,
    SleepWindow? sleep,
  ) {
    if (sleep == null) {
      return const <String>{};
    }
    return <String>{
      for (final TimeBlock block in blocks)
        if (block.task.status != TaskStatus.done &&
            sleep.overlaps(start: block.startMinutes, end: block.endMinutes))
          block.task.id,
    };
  }

  static TimeBlock? _blockOf(Task task) {
    final String? start = task.startTime;
    final ({int hour, int minute})? parsedStart = FloatingTime.parseTime(start);
    if (start == null || parsedStart == null) {
      return null;
    }
    final int startMinutes = parsedStart.hour * 60 + parsedStart.minute;
    final String? end = task.endTime;
    final ({int hour, int minute})? parsedEnd = FloatingTime.parseTime(end);
    final bool endOk =
        parsedEnd != null &&
        parsedEnd.hour * 60 + parsedEnd.minute > startMinutes;
    return TimeBlock(
      task: task,
      start: start,
      end: endOk ? end : null,
      startMinutes: startMinutes,
    );
  }

  static int _compareBlocks(TimeBlock a, TimeBlock b) {
    final int byStart = a.startMinutes.compareTo(b.startMinutes);
    if (byStart != 0) {
      return byStart;
    }
    final String? endA = a.end;
    final String? endB = b.end;
    if (endA != null && endB != null) {
      final int byEnd = endA.compareTo(endB);
      if (byEnd != 0) {
        return byEnd;
      }
    } else if (endA != null) {
      return -1;
    } else if (endB != null) {
      return 1;
    }
    return a.task.title.compareTo(b.task.title);
  }
}
