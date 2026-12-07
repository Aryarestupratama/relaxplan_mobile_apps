import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/features/tasks/data/subtask_repository.dart';
import 'package:relaxplan/features/tasks/state/subtask_actions.dart';

/// Repository yang selalu gagal, untuk menguji pembungkus aksi.
class _ThrowingRepository extends SubtaskRepository {
  _ThrowingRepository(AppDatabase db)
    : super(
        db,
        Outbox(db, newId: () => 'x', clock: DateTime.now),
        newId: () => 'x',
        clock: DateTime.now,
      );

  @override
  Future<int> countForTask(String taskId) => throw StateError('gagal');

  @override
  Future<void> setDone(String id, {required bool done}) =>
      throw StateError('gagal');

  @override
  Future<void> delete(String id) => throw StateError('gagal');
}

void main() {
  late AppDatabase db;
  late SubtaskRepository repository;
  late SubtaskActions actions;
  int counter = 0;

  setUp(() {
    counter = 0;
    db = AppDatabase(NativeDatabase.memory());
    String newId() => 'id-${++counter}';
    DateTime clock() => DateTime.utc(2026, 12, 6, 9);
    final Outbox outbox = Outbox(db, newId: newId, clock: clock);
    repository = SubtaskRepository(db, outbox, newId: newId, clock: clock);
    actions = SubtaskActions(repository);
  });
  tearDown(() => db.close());

  test('add menyimpan subtugas dan mengantre mutasi', () async {
    expect(await actions.add('t1', ' Langkah '), SubtaskAddResult.added);

    final List<Subtask> rows = await db.select(db.subtasks).get();
    expect(rows.single.title, 'Langkah');
    expect(rows.single.taskId, 't1');
    expect(await db.select(db.outboxEntries).get(), hasLength(1));
  });

  test('add menolak subtugas ke-21 tanpa menulis apa pun', () async {
    for (int i = 0; i < 20; i++) {
      expect(await actions.add('t1', 'langkah $i'), SubtaskAddResult.added);
    }
    final int queued = (await db.select(db.outboxEntries).get()).length;

    expect(
      await actions.add('t1', 'terlalu banyak'),
      SubtaskAddResult.limitReached,
    );

    expect(await repository.countForTask('t1'), 20);
    expect(await db.select(db.outboxEntries).get(), hasLength(queued));
  });

  test('batas dihitung per tugas; subtugas terhapus tidak dihitung', () async {
    for (int i = 0; i < 20; i++) {
      await actions.add('t1', 'langkah $i');
    }
    expect(await actions.add('t2', 'tugas lain'), SubtaskAddResult.added);

    final String firstId = (await db.select(db.subtasks).get()).first.id;
    expect(await actions.delete(firstId), isTrue);

    expect(await actions.add('t1', 'pengganti'), SubtaskAddResult.added);
  });

  test('setDone mengubah centang dan delete menandai terhapus', () async {
    await actions.add('t1', 'Langkah');
    final String id = (await db.select(db.subtasks).get()).single.id;

    expect(await actions.setDone(id, done: true), isTrue);
    expect((await db.select(db.subtasks).get()).single.done, isTrue);

    expect(await actions.delete(id), isTrue);
    expect((await db.select(db.subtasks).get()).single.isDeleted, isTrue);
  });

  test('kegagalan menjadi hasil gagal, bukan pengecualian', () async {
    final SubtaskActions failing = SubtaskActions(_ThrowingRepository(db));

    expect(await failing.add('t1', 'Langkah'), SubtaskAddResult.failed);
    expect(await failing.setDone('x', done: true), isFalse);
    expect(await failing.delete('x'), isFalse);
  });
}
