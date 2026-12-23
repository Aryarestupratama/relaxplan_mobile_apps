import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/notifications/repeat_rule.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/features/events/data/event_reminder_repository.dart';
import 'package:relaxplan/features/events/data/event_series.dart';
import 'package:relaxplan/features/tasks/data/task_repeat.dart';

void main() {
  test('pecah seri: sisa jumlah kali dan jangkar tanggal 31', () {
    const String old = '{"freq":"monthly","count":5}';
    final String? next = EventSeries.following(
      rule: RepeatRule.parse(old),
      previous: old,
      startsOn: '2027-01-31',
      occurrence: '2027-02-28',
      newStart: '2027-02-28',
    );
    expect(next, '{"freq":"monthly","count":4,"day":31}');
    expect(
      RepeatRule.parse(next)!.occurrences(DateTime.utc(2027, 2, 28)).take(2),
      <DateTime>[DateTime.utc(2027, 2, 28), DateTime.utc(2027, 3, 31)],
    );
  });

  test('hapus ini dan seterusnya memotong seri sehari sebelumnya', () async {
    final AppDatabase db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    int counter = 0;
    String newId() => 'id-${++counter}';
    DateTime clock() => DateTime(2026, 12, 23, 9);
    final EventReminderRepository events = EventReminderRepository(
      db,
      Outbox(db, newId: newId, clock: clock),
      newId: newId,
      clock: clock,
    );
    await events.save(
      title: 'Rapat',
      startsOn: '2026-12-21',
      repeatRule: const Value<String?>('{"freq":"weekly","count":9}'),
    );

    await events.endBefore((await events.listAll()).single, '2027-01-04');

    expect(
      (await events.listAll()).single.repeatRule,
      '{"freq":"weekly","until":"2027-01-03"}',
    );
  });

  test('tenggat dipindah: hanya kemunculan itu yang bergeser', () {
    final String? moved = TaskRepeat.moved(
      previous: '{"freq":"weekly"}',
      previousDueDate: '2026-12-28',
    );
    final next = TaskRepeat.next(
      id: 'a',
      repeatRule: moved,
      dueDate: '2026-12-27',
      today: '2026-12-27',
    );
    expect(next?.date, '2027-01-04');
    expect(next?.rule.contains('slot'), isFalse);
  });
}
