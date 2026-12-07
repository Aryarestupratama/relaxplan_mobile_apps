import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/features/tasks/data/subtask_progress.dart';

import 'task_fixtures.dart';

void main() {
  test('mengelompokkan per tugas dan menghitung yang selesai', () {
    final Map<String, SubtaskProgress> result = SubtaskProgress.byTask([
      makeSubtask(id: 's1', taskId: 'a', done: true),
      makeSubtask(id: 's2', taskId: 'a'),
      makeSubtask(id: 's3', taskId: 'a', done: true),
      makeSubtask(id: 's4', taskId: 'b'),
    ]);

    expect(result['a']?.done, 2);
    expect(result['a']?.total, 3);
    expect(result['b']?.done, 0);
    expect(result['b']?.total, 1);
  });

  test('subtugas terhapus tidak dihitung dan tugas kosong tanpa entri', () {
    final Map<String, SubtaskProgress> result = SubtaskProgress.byTask([
      makeSubtask(id: 's1', taskId: 'a', done: true, isDeleted: true),
    ]);

    expect(result, isEmpty);
  });

  test('fraction dan isEmpty', () {
    const SubtaskProgress half = SubtaskProgress(done: 1, total: 2);
    const SubtaskProgress none = SubtaskProgress(done: 0, total: 0);

    expect(half.fraction, 0.5);
    expect(half.isEmpty, isFalse);
    expect(none.fraction, 0);
    expect(none.isEmpty, isTrue);
  });
}
