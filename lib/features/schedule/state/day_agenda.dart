import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/time/floating_time.dart';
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
}

/// Isi satu hari pada Jadwal minggu: blok waktu berurutan dan tugas lain
/// pada tanggal itu yang tidak punya jam mulai. Fungsi murni.
class DayAgenda {
  const DayAgenda({
    required this.date,
    required this.blocks,
    required this.untimed,
  });

  /// Tugas yang tenggatnya [date] (`YYYY-MM-DD`) dari [tasks]. Blok diurutkan
  /// menurut jam mulai, lalu jam selesai (tanpa jam selesai paling akhir),
  /// lalu judul. Tugas tanpa blok memakai urutan daftar tugas: belum
  /// selesai dulu, selesai di bawahnya.
  factory DayAgenda.from(List<Task> tasks, String date) {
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
    );
  }

  final String date;
  final List<TimeBlock> blocks;
  final List<Task> untimed;

  bool get isEmpty => blocks.isEmpty && untimed.isEmpty;

  int get taskCount => blocks.length + untimed.length;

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
