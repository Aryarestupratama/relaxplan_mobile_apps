import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/home/state/category_task_counts.dart';
import 'package:relaxplan/features/home/state/today_model.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';

import '../tasks/task_fixtures.dart';

const DayClock _clock = DayClock(dayStartHour: 4);

// 6 Des 2026, pukul 10.00: hari tampilan = 2026-12-06.
final DateTime _now = DateTime(2026, 12, 6, 10);

TodayModel _model(List<Task> tasks, {DateTime? now}) {
  return TodayModel.from(tasks, clock: _clock, now: now ?? _now);
}

void main() {
  test('tanpa tugas: kosong dan progres 0', () {
    final TodayModel model = _model(const <Task>[]);

    expect(model.listIsEmpty, isTrue);
    expect(model.inProgress, isEmpty);
    expect(model.hasDueToday, isFalse);
    expect(model.fraction, 0);
    expect(model.percent, 0);
  });

  test('tugas bertenggat hari ini dikelompokkan per status', () {
    final TodayModel model = _model([
      makeTask(id: 'a', dueDate: '2026-12-06'),
      makeTask(id: 'b', dueDate: '2026-12-06', status: TaskStatus.doing),
      makeTask(id: 'c', dueDate: '2026-12-06', status: TaskStatus.done),
    ]);

    expect(model.todo.map((t) => t.id), <String>['a']);
    expect(model.doing.map((t) => t.id), <String>['b']);
    expect(model.done.map((t) => t.id), <String>['c']);
    expect(model.dueTodayTotal, 3);
    expect(model.dueTodayDone, 1);
    expect(model.percent, 33);
  });

  test('tenggat besok, tanpa tenggat, dan tanggal rusak tidak masuk', () {
    final TodayModel model = _model([
      makeTask(id: 'besok', dueDate: '2026-12-07'),
      makeTask(id: 'tanpa'),
      makeTask(id: 'rusak', dueDate: '2026-02-31'),
    ]);

    expect(model.listIsEmpty, isTrue);
    expect(model.dueTodayTotal, 0);
  });

  test('terlambat belum selesai muncul tetapi tidak menekan progres', () {
    final TodayModel model = _model([
      makeTask(id: 'lalu', dueDate: '2026-12-05'),
      makeTask(id: 'ini', dueDate: '2026-12-06', status: TaskStatus.done),
    ]);

    expect(model.todo.map((t) => t.id), <String>['lalu']);
    expect(model.done.map((t) => t.id), <String>['ini']);
    expect(model.dueTodayTotal, 1);
    expect(model.dueTodayDone, 1);
    expect(model.percent, 100);
  });

  test('terlambat yang sudah selesai tidak masuk daftar hari ini', () {
    final TodayModel model = _model([
      makeTask(id: 'lalu', dueDate: '2026-12-05', status: TaskStatus.done),
    ]);

    expect(model.listIsEmpty, isTrue);
    expect(model.dueTodayTotal, 0);
  });

  test('sebelum jam awal hari masih dihitung hari sebelumnya', () {
    // 01.00 tanggal 6 masih hari 5 (jam awal hari 04.00).
    final TodayModel model = _model([
      makeTask(id: 'kemarin', dueDate: '2026-12-05'),
      makeTask(id: 'ini', dueDate: '2026-12-06'),
    ], now: DateTime(2026, 12, 6, 1));

    expect(model.todo.map((t) => t.id), <String>['kemarin']);
    expect(model.dueTodayTotal, 1);
  });

  test(
    'sedang dikerjakan memuat semua tugas Dikerjakan apa pun tenggatnya',
    () {
      final TodayModel model = _model([
        makeTask(id: 'a', status: TaskStatus.doing),
        makeTask(id: 'b', dueDate: '2026-12-20', status: TaskStatus.doing),
        makeTask(id: 'c', dueDate: '2026-12-06', status: TaskStatus.doing),
        makeTask(id: 'd', dueDate: '2026-12-06'),
      ]);

      expect(model.inProgress.map((t) => t.id), <String>['c', 'b', 'a']);
      expect(model.doing.map((t) => t.id), <String>['c']);
    },
  );

  test('daftar berurutan menurut jam lalu prioritas', () {
    final TodayModel model = _model([
      makeTask(id: 'siang', dueDate: '2026-12-06', dueTime: '13:00'),
      makeTask(id: 'pagi', dueDate: '2026-12-06', dueTime: '08:00'),
      makeTask(id: 'lalu', dueDate: '2026-12-05'),
    ]);

    expect(model.todo.map((t) => t.id), <String>['lalu', 'pagi', 'siang']);
  });

  test('persentase dibulatkan dan forStatus memetakan status', () {
    final TodayModel model = _model([
      makeTask(id: 'a', dueDate: '2026-12-06', status: TaskStatus.done),
      makeTask(id: 'b', dueDate: '2026-12-06', status: TaskStatus.done),
      makeTask(id: 'c', dueDate: '2026-12-06'),
    ]);

    expect(model.percent, 67);
    expect(model.forStatus(TaskStatus.done), hasLength(2));
    expect(model.forStatus(TaskStatus.todo), hasLength(1));
    expect(model.forStatus(TaskStatus.doing), isEmpty);
    expect(model.forStatus(99), isEmpty);
  });

  test('jumlah tugas belum selesai per kategori', () {
    final Map<String, int> counts = CategoryTaskCounts.of([
      makeTask(id: 'a', categoryId: 'k1'),
      makeTask(id: 'b', categoryId: 'k1', status: TaskStatus.doing),
      makeTask(id: 'c', categoryId: 'k1', status: TaskStatus.done),
      makeTask(id: 'd', categoryId: 'k2'),
      makeTask(id: 'e'),
    ]);

    expect(counts, <String, int>{'k1': 2, 'k2': 1});
  });

  test('tugas berikutnya: jam terdekat yang belum lewat, lalu tanpa jam', () {
    final TodayModel model = _model([
      makeTask(id: 'lewat', dueDate: '2026-12-06', dueTime: '08:00'),
      makeTask(id: 'bebas', dueDate: '2026-12-06'),
      makeTask(id: 'sore', dueDate: '2026-12-06', dueTime: '16:00'),
      makeTask(id: 'siang', dueDate: '2026-12-06', startTime: '10:30'),
    ]);
    String? next(String time) => model
        .nextTask(today: '2026-12-06', nowTime: time, dayStartHour: 4)
        ?.id;

    expect(next('10:00'), 'siang');
    expect(next('12:00'), 'sore');
    expect(next('17:00'), 'bebas');
  });
}
