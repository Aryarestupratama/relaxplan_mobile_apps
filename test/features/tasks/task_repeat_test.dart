import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/data/task_repository.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';

void main() {
  test(
    'selesai membuat kemunculan berikutnya sekali; batal membuangnya',
    () async {
      final AppDatabase db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      int counter = 0;
      String newId() => 'id-${++counter}';
      DateTime clock() => DateTime(2026, 12, 23, 9);
      final TaskRepository tasks = TaskRepository(
        db,
        Outbox(db, newId: newId, clock: clock),
        newId: newId,
        clock: clock,
      );
      final String id = await tasks.create(
        const TaskDraft(title: 'Laporan', dueDate: '2026-12-23'),
      );
      await (db.update(db.tasks)..where((t) => t.id.equals(id))).write(
        const TasksCompanion(repeatRule: Value('{"freq":"weekly","count":2}')),
      );
      Future<List<Task>> live() =>
          (db.select(db.tasks)..where((t) => t.isDeleted.equals(false))).get();

      await tasks.setStatus(id, TaskStatus.done);
      await tasks.setStatus(id, TaskStatus.done);
      final List<Task> after = await live();
      expect(after, hasLength(2));
      final Task next = after.singleWhere((t) => t.id != id);
      expect(next.dueDate, '2026-12-30');
      expect(next.status, TaskStatus.todo);

      await tasks.setStatus(id, TaskStatus.todo);
      expect(await live(), hasLength(1));

      // Kemunculan kedua adalah yang terakhir (`count` 2).
      await tasks.setStatus(id, TaskStatus.done);
      final Task last = (await live()).singleWhere((t) => t.id != id);
      await tasks.setStatus(last.id, TaskStatus.done);
      expect(await live(), hasLength(2));
    },
  );
}
