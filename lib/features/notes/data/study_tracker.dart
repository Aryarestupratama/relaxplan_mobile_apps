import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/focus/data/focus_values.dart';
import 'package:relaxplan/features/tasks/data/subtask_progress.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';

/// Satu hari pada strip minggu tracker. Tidak ada penanda untuk hari yang
/// tidak dipakai belajar (FR-P031, RULE-P046).
class StudyDay {
  const StudyDay({
    required this.date,
    required this.studied,
    required this.isToday,
  });

  /// Tanggal mengambang `YYYY-MM-DD`.
  final String date;
  final bool studied;
  final bool isToday;
}

/// Kemajuan belajar satu tugas yang punya catatan.
class StudyTaskProgress {
  const StudyTaskProgress({
    required this.taskId,
    required this.title,
    required this.categoryId,
    required this.noteCount,
    required this.fraction,
  });

  final String taskId;
  final String title;
  final String? categoryId;
  final int noteCount;

  /// 0..1 dari subtugas selesai; 1 untuk tugas selesai tanpa subtugas; null
  /// bila belum bisa dihitung (tanpa subtugas dan belum selesai).
  final double? fraction;
}

/// Ringkasan minggu berjalan untuk tracker belajar (FR-P031). Murni: tanpa
/// akses basis data; tanpa streak dan tanpa perbandingan.
class StudyTracker {
  const StudyTracker({
    required this.weekStart,
    required this.days,
    required this.noteCount,
    required this.focusSeconds,
    required this.topicCount,
    required this.tasks,
    required this.recentTopics,
  });

  final DateTime weekStart;
  final List<StudyDay> days;
  final int noteCount;
  final int focusSeconds;
  final int topicCount;
  final List<StudyTaskProgress> tasks;
  final List<String> recentTopics;

  DateTime get weekEnd => FloatingTime.addDays(weekStart, 6);
  int get studiedDays => days.where((d) => d.studied).length;

  static const int recentTopicsMax = 6;

  /// [today] adalah tanggal hari tampilan (`YYYY-MM-DD`); [dateOfSession]
  /// mengubah cap waktu mulai sesi (UTC) menjadi tanggal hari tampilan.
  /// Hari belajar = ada catatan pada tanggal itu atau ada sesi fokus.
  static StudyTracker build({
    required String today,
    required Iterable<Note> notes,
    required Iterable<FocusSession> sessions,
    required Iterable<Task> tasks,
    required Iterable<Subtask> subtasks,
    required String Function(String startedAt) dateOfSession,
  }) {
    final DateTime base = FloatingTime.parseDate(today) ?? DateTime.now();
    final DateTime start = FloatingTime.weekStart(base);
    final List<String> dates = <String>[
      for (int i = 0; i < 7; i++)
        FloatingTime.formatDate(FloatingTime.addDays(start, i)),
    ];
    final Set<String> week = dates.toSet();
    final List<Note> live = notes.where((n) => !n.isDeleted).toList();
    final List<Note> weekNotes = live
        .where((n) => week.contains(n.noteDate))
        .toList();

    final Set<String> studied = <String>{
      for (final Note n in weekNotes) n.noteDate,
    };
    int focusSeconds = 0;
    for (final FocusSession s in sessions) {
      if (s.isDeleted || s.kind != FocusKind.focus) {
        continue;
      }
      final String date = dateOfSession(s.startedAt);
      if (week.contains(date)) {
        studied.add(date);
        focusSeconds += s.actualSeconds;
      }
    }

    final Set<String> topics = <String>{
      for (final Note n in weekNotes) _topicKey(n.topic),
    };

    final List<Note> byRecent = live.toList()
      ..sort((a, b) {
        final int byDate = b.noteDate.compareTo(a.noteDate);
        return byDate != 0 ? byDate : b.updatedAt.compareTo(a.updatedAt);
      });
    final Set<String> seen = <String>{};
    final List<String> recent = <String>[];
    for (final Note n in byRecent) {
      if (recent.length == recentTopicsMax) {
        break;
      }
      if (seen.add(_topicKey(n.topic))) {
        recent.add(n.topic.trim());
      }
    }

    final Map<String, int> counts = <String, int>{};
    for (final Note n in live) {
      final String? taskId = n.taskId;
      if (taskId != null) {
        counts.update(taskId, (int c) => c + 1, ifAbsent: () => 1);
      }
    }
    final Map<String, SubtaskProgress> progress = SubtaskProgress.byTask(
      subtasks,
    );
    final List<StudyTaskProgress> perTask =
        <StudyTaskProgress>[
          for (final Task t in tasks)
            if (counts.containsKey(t.id))
              StudyTaskProgress(
                taskId: t.id,
                title: t.title,
                categoryId: t.categoryId,
                noteCount: counts[t.id] ?? 0,
                fraction:
                    progress[t.id]?.fraction ??
                    (t.status == TaskStatus.done ? 1.0 : null),
              ),
        ]..sort((a, b) {
          final int byCount = b.noteCount.compareTo(a.noteCount);
          return byCount != 0 ? byCount : a.title.compareTo(b.title);
        });

    return StudyTracker(
      weekStart: start,
      days: <StudyDay>[
        for (final String d in dates)
          StudyDay(date: d, studied: studied.contains(d), isToday: d == today),
      ],
      noteCount: weekNotes.length,
      focusSeconds: focusSeconds,
      topicCount: topics.length,
      tasks: perTask,
      recentTopics: recent,
    );
  }

  static String _topicKey(String topic) => topic.trim().toLowerCase();
}
