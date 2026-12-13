import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/features/search/data/task_search.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_list_model.dart';

import '../tasks/task_fixtures.dart';

List<String> _ids(List<Task> tasks) => <String>[for (final t in tasks) t.id];

TaskListModel _search(
  String query,
  List<Task> tasks, [
  List<Subtask> subtasks = const <Subtask>[],
]) => TaskSearch.filter(tasks: tasks, subtasks: subtasks, query: query);

void main() {
  test('terms: huruf kecil, spasi berlebih dibuang', () {
    expect(TaskSearch.terms('  Laporan \t KIMIA '), <String>[
      'laporan',
      'kimia',
    ]);
    expect(TaskSearch.terms('   '), isEmpty);
  });

  test('kueri kosong tidak menghasilkan apa pun', () {
    expect(_search('  ', <Task>[makeTask()]).isEmpty, isTrue);
  });

  test('cocok di judul tanpa membedakan huruf besar, termasuk sebagian', () {
    final TaskListModel result = _search('LAPOR', <Task>[
      makeTask(id: 'a', title: 'Laporan kimia'),
      makeTask(id: 'b', title: 'Belanja'),
    ]);
    expect(_ids(result.active), <String>['a']);
  });

  test('cocok di deskripsi', () {
    final Task task = makeTask(id: 'a', description: 'Bab tiga');
    expect(_ids(_search('bab', <Task>[task]).active), <String>['a']);
  });

  test('cocok di subtugas; subtugas terhapus dan milik tugas lain tidak', () {
    final List<Task> tasks = <Task>[makeTask(id: 'a'), makeTask(id: 'b')];
    final TaskListModel result = _search('grafik', tasks, <Subtask>[
      makeSubtask(id: 's1', taskId: 'a', title: 'Buat grafik'),
      makeSubtask(id: 's2', taskId: 'b', title: 'Grafik', isDeleted: true),
      makeSubtask(id: 's3', taskId: 'x', title: 'Grafik'),
    ]);
    expect(_ids(result.active), <String>['a']);
  });

  test('semua kata harus ada, boleh di isian berbeda', () {
    final List<Task> tasks = <Task>[
      makeTask(id: 'a', title: 'Laporan kimia'),
      makeTask(id: 'b', title: 'Laporan fisika'),
    ];
    final List<Subtask> subtasks = <Subtask>[
      makeSubtask(taskId: 'b', title: 'Data praktikum'),
    ];
    expect(_ids(_search('kimia laporan', tasks).active), <String>['a']);
    expect(_ids(_search('fisika data', tasks, subtasks).active), <String>['b']);
    expect(_search('kimia data', tasks, subtasks).isEmpty, isTrue);
  });

  test('satu kata tidak cocok lintas isian', () {
    final TaskListModel result = _search(
      'abcd',
      <Task>[makeTask(id: 't1', title: 'ab')],
      <Subtask>[makeSubtask(title: 'cd')],
    );
    expect(result.isEmpty, isTrue);
  });

  test('hasil dipisah dan diurutkan seperti layar Tugas', () {
    final TaskListModel result = _search('uji', <Task>[
      makeTask(id: 'nanti', title: 'uji', dueDate: '2026-12-09'),
      makeTask(id: 'beres', title: 'uji', status: TaskStatus.done),
      makeTask(id: 'dekat', title: 'uji', dueDate: '2026-12-07'),
    ]);
    expect(_ids(result.active), <String>['dekat', 'nanti']);
    expect(_ids(result.done), <String>['beres']);
  });
}
