import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/notifications/repeat_rule.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/data/task_repository.dart';

void main() {
  test('aturan bolak-balik lewat encode dan parse', () {
    final String text = RepeatRule(
      freq: RepeatFreq.weekly,
      weekdays: const <int>{3, 1},
      until: DateTime.utc(2027, 6, 30),
    ).encode();
    expect(text, '{"freq":"weekly","weekdays":[1,3],"until":"2027-06-30"}');
    expect(RepeatRule.parse(text)?.weekdays, <int>{1, 3});
  });

  test('isian pengulangan: simpan, biarkan, matikan', () async {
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
    Future<String?> rule() async =>
        (await db.select(db.tasks).getSingle()).repeatRule;

    final String id = await tasks.create(
      const TaskDraft(
        title: 'Laporan',
        dueDate: '2026-12-23',
        repeat: (rule: RepeatRule(freq: RepeatFreq.daily)),
      ),
    );
    expect(await rule(), '{"freq":"daily"}');

    await tasks.update(
      id,
      const TaskDraft(title: 'Laporan 2', dueDate: '2026-12-23'),
    );
    expect(await rule(), '{"freq":"daily"}');

    await tasks.update(
      id,
      const TaskDraft(
        title: 'Laporan',
        dueDate: '2026-12-23',
        repeat: (rule: null),
      ),
    );
    expect(await rule(), isNull);
  });
}
