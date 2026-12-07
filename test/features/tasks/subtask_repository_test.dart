import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/features/tasks/data/subtask_repository.dart';

void main() {
  late AppDatabase db;
  late SubtaskRepository repository;
  int counter = 0;

  setUp(() {
    counter = 0;
    db = AppDatabase(NativeDatabase.memory());
    String newId() => 'id-${++counter}';
    DateTime clock() => DateTime.utc(2026, 12, 6, 9);
    repository = SubtaskRepository(
      db,
      Outbox(db, newId: newId, clock: clock),
      newId: newId,
      clock: clock,
    );
  });
  tearDown(() => db.close());

  test('countForTask hanya menghitung subtugas hidup tugas itu', () async {
    final String a1 = await repository.add('a', 'satu');
    await repository.add('a', 'dua');
    await repository.add('b', 'lain');
    await repository.delete(a1);

    expect(await repository.countForTask('a'), 1);
    expect(await repository.countForTask('b'), 1);
    expect(await repository.countForTask('tidak-ada'), 0);
  });

  test('watchAll memuat semua tugas dan melewati yang terhapus', () async {
    await repository.add('a', 'satu');
    final String b1 = await repository.add('b', 'dua');
    await repository.delete(b1);

    final List<Subtask> all = await repository.watchAll().first;

    expect(all.map((Subtask s) => s.title), <String>['satu']);
  });
}
