import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_list_model.dart';

import 'task_fixtures.dart';

void main() {
  test('memisahkan tugas selesai dari yang belum', () {
    final TaskListModel model = TaskListModel.from([
      makeTask(id: 'a'),
      makeTask(id: 'b', status: TaskStatus.doing),
      makeTask(id: 'c', status: TaskStatus.done),
    ]);
    expect(model.active.map((t) => t.id), ['a', 'b']);
    expect(model.done.map((t) => t.id), ['c']);
    expect(model.isEmpty, isFalse);
    expect(TaskListModel.from([]).isEmpty, isTrue);
  });

  test('belum selesai: tenggat terdekat dulu, tanpa tenggat di bawah', () {
    final TaskListModel model = TaskListModel.from([
      makeTask(id: 'none'),
      makeTask(id: 'late', dueDate: '2026-12-10'),
      makeTask(id: 'soon', dueDate: '2026-12-07'),
    ]);
    expect(model.active.map((t) => t.id), ['soon', 'late', 'none']);
  });

  test('tenggat sama: yang berjam dulu, lalu prioritas, lalu waktu dibuat', () {
    final TaskListModel model = TaskListModel.from([
      makeTask(id: 'dateOnly', dueDate: '2026-12-07'),
      makeTask(id: 'timed', dueDate: '2026-12-07', dueTime: '09:00'),
      makeTask(
        id: 'lowFirst',
        dueDate: '2026-12-08',
        priority: TaskPriority.low,
        createdAt: '2026-12-01T00:00:00.000Z',
      ),
      makeTask(
        id: 'high',
        dueDate: '2026-12-08',
        priority: TaskPriority.high,
        createdAt: '2026-12-02T00:00:00.000Z',
      ),
    ]);
    expect(model.active.map((t) => t.id), [
      'timed',
      'dateOnly',
      'high',
      'lowFirst',
    ]);
  });

  test('selesai: yang terakhir diselesaikan dulu', () {
    final TaskListModel model = TaskListModel.from([
      makeTask(
        id: 'old',
        status: TaskStatus.done,
        completedAt: '2026-12-01T00:00:00.000Z',
      ),
      makeTask(
        id: 'new',
        status: TaskStatus.done,
        completedAt: '2026-12-05T00:00:00.000Z',
      ),
      makeTask(id: 'unknown', status: TaskStatus.done),
    ]);
    expect(model.done.map((t) => t.id), ['new', 'old', 'unknown']);
  });
}
