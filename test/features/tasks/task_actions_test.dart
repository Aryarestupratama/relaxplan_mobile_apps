import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/data/task_repository.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_actions.dart';

void main() {
  late AppDatabase db;
  late TaskActions actions;
  int counter = 0;

  setUp(() {
    counter = 0;
    db = AppDatabase(NativeDatabase.memory());
    String newId() => 'id-${++counter}';
    DateTime clock() => DateTime.utc(2026, 12, 6, 9);
    final Outbox outbox = Outbox(db, newId: newId, clock: clock);
    actions = TaskActions(
      TaskRepository(db, outbox, newId: newId, clock: clock),
    );
  });
  tearDown(() => db.close());

  Future<List<Task>> tasks() => db.select(db.tasks).get();

  test('create menyimpan tugas dan mengantre mutasi', () async {
    expect(await actions.create(const TaskDraft(title: ' Laporan ')), isTrue);
    final List<Task> rows = await tasks();
    expect(rows.single.title, 'Laporan');
    expect(await db.select(db.outboxEntries).get(), hasLength(1));
  });

  test('update mengubah isian dan status sekaligus', () async {
    await actions.create(const TaskDraft(title: 'Awal'));
    final String id = (await tasks()).single.id;

    final bool ok = await actions.update(
      id,
      const TaskDraft(title: 'Baru', priority: TaskPriority.high),
      status: TaskStatus.doing,
    );

    expect(ok, isTrue);
    final Task row = (await tasks()).single;
    expect(row.title, 'Baru');
    expect(row.priority, TaskPriority.high);
    expect(row.status, TaskStatus.doing);
  });

  test('setStatus selesai lalu kembali mengosongkan completed_at', () async {
    await actions.create(const TaskDraft(title: 'Awal'));
    final String id = (await tasks()).single.id;

    await actions.setStatus(id, TaskStatus.done);
    expect((await tasks()).single.completedAt, isNotNull);

    await actions.setStatus(id, TaskStatus.todo);
    expect((await tasks()).single.completedAt, isNull);
  });

  test('delete menandai tugas terhapus', () async {
    await actions.create(const TaskDraft(title: 'Awal'));
    final String id = (await tasks()).single.id;

    expect(await actions.delete(id), isTrue);
    expect((await tasks()).single.isDeleted, isTrue);
  });

  test('kegagalan menghasilkan false, bukan pengecualian', () async {
    expect(await actions.setStatus('tidak-ada', TaskStatus.done), isFalse);
    expect(await actions.delete('tidak-ada'), isFalse);
    expect(
      await actions.update('tidak-ada', const TaskDraft(title: 'x')),
      isFalse,
    );
  });
}
