import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_list_model.dart';

/// Data Beranda yang dihitung dari semua tugas (FR-P007, FR-P009).
///
/// "Hari ini" mengikuti jam awal hari ([DayClock]). Daftar tugas hari ini
/// berisi tugas bertenggat hari ini (semua status) ditambah tugas belum
/// selesai yang tenggatnya sudah lewat hari (terlambat), supaya tidak
/// hilang dari pandangan. Progres harian hanya menghitung tugas bertenggat
/// hari ini, jadi tumpukan tugas terlambat tidak menekan persentase
/// (RULE-P046: tidak menghakimi). Kelas ini murni dan mudah diuji.
class TodayModel {
  const TodayModel({
    required this.todo,
    required this.doing,
    required this.done,
    required this.inProgress,
    required this.dueTodayTotal,
    required this.dueTodayDone,
  });

  /// Mengelompokkan [tasks] menurut hari tampilan pada [now].
  factory TodayModel.from(
    List<Task> tasks, {
    required DayClock clock,
    required DateTime now,
  }) {
    final String today = clock.displayDate(now);
    final List<Task> dueToday = <Task>[];
    final List<Task> overdue = <Task>[];

    for (final Task task in tasks) {
      final String? dueDate = task.dueDate;
      if (dueDate == null) {
        continue;
      }
      final int? daysUntil = FloatingTime.daysBetween(today, dueDate);
      if (daysUntil == null) {
        continue;
      }
      if (daysUntil == 0) {
        dueToday.add(task);
      } else if (daysUntil < 0 && task.status != TaskStatus.done) {
        overdue.add(task);
      }
    }

    final List<Task> listed = <Task>[...dueToday, ...overdue];
    List<Task> byStatus(int status) =>
        listed.where((Task t) => t.status == status).toList();

    // Pengurutan memakai aturan daftar tugas yang sama (TaskListModel).
    final List<Task> todo = TaskListModel.from(byStatus(TaskStatus.todo))
        .active;
    final List<Task> doing = TaskListModel.from(byStatus(TaskStatus.doing))
        .active;
    final List<Task> done = TaskListModel.from(byStatus(TaskStatus.done)).done;

    // "Sedang dikerjakan" memuat semua tugas berstatus Dikerjakan, apa pun
    // tenggatnya.
    final List<Task> inProgress = TaskListModel.from(
      tasks.where((Task t) => t.status == TaskStatus.doing).toList(),
    ).active;

    return TodayModel(
      todo: todo,
      doing: doing,
      done: done,
      inProgress: inProgress,
      dueTodayTotal: dueToday.length,
      dueTodayDone: dueToday
          .where((Task t) => t.status == TaskStatus.done)
          .length,
    );
  }

  /// Daftar hari ini per status, sudah berurutan.
  final List<Task> todo;
  final List<Task> doing;
  final List<Task> done;

  /// Semua tugas berstatus Dikerjakan (carousel "Sedang dikerjakan").
  final List<Task> inProgress;

  /// Jumlah tugas bertenggat hari ini dan yang sudah selesai.
  final int dueTodayTotal;
  final int dueTodayDone;

  bool get hasDueToday => dueTodayTotal > 0;

  /// Daftar "Tugas hari ini" kosong di semua status.
  bool get listIsEmpty => todo.isEmpty && doing.isEmpty && done.isEmpty;

  /// Bagian terisi progres harian, 0..1 (0 bila tak ada tugas hari ini).
  double get fraction => dueTodayTotal == 0 ? 0 : dueTodayDone / dueTodayTotal;

  /// Persentase bulat 0..100.
  int get percent => (fraction * 100).round();

  /// Tugas belum selesai bertenggat [today] yang paling dekat: yang jamnya
  /// belum lewat pada [nowTime] (`HH:mm`), kalau tidak ada yang tanpa jam.
  /// Jam sebelum [dayStartHour] dihitung sebagai akhir hari.
  Task? nextTask({
    required String today,
    required String nowTime,
    required int dayStartHour,
  }) {
    int order(String time) {
      final List<String> parts = time.split(':');
      final int minutes =
          (int.tryParse(parts.first) ?? 0) * 60 +
          (int.tryParse(parts.last) ?? 0);
      return (minutes - dayStartHour * 60) % 1440;
    }

    final int now = order(nowTime);
    Task? timed;
    int best = 1440;
    Task? untimed;
    for (final Task task in <Task>[...todo, ...doing]) {
      if (task.dueDate != today) {
        continue;
      }
      final String? time = task.startTime ?? task.dueTime;
      if (time == null) {
        untimed ??= task;
      } else if (order(time) >= now && order(time) < best) {
        timed = task;
        best = order(time);
      }
    }
    return timed ?? untimed;
  }

  /// Daftar hari ini untuk beberapa status sekaligus (filter Beranda):
  /// belum selesai (Belum dan Dikerjakan) diurutkan bersama, lalu selesai.
  List<Task> forStatuses(Set<int> statuses) {
    final List<Task> open = TaskListModel.from(<Task>[
      if (statuses.contains(TaskStatus.todo)) ...todo,
      if (statuses.contains(TaskStatus.doing)) ...doing,
    ]).active;
    return <Task>[...open, if (statuses.contains(TaskStatus.done)) ...done];
  }

  /// Daftar hari ini untuk satu [status]; status tak dikenal menghasilkan
  /// daftar kosong.
  List<Task> forStatus(int status) {
    switch (status) {
      case TaskStatus.todo:
        return todo;
      case TaskStatus.doing:
        return doing;
      case TaskStatus.done:
        return done;
      default:
        return const <Task>[];
    }
  }
}
