import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/notifications/planned_reminder.dart';
import 'package:relaxplan/core/notifications/reminder_planner.dart';
import 'package:relaxplan/core/notifications/repeat_rule.dart';

List<String> _dates(String rule, DateTime start, [int take = 4]) =>
    RepeatRule.parse(rule)!
        .occurrences(start)
        .take(take)
        .map((d) => d.toIso8601String().substring(0, 10))
        .toList();

List<PlannedReminder> _plan(
  String rule, {
  String? offsets,
  String startsOn = '2026-12-23',
}) => ReminderPlanner.build(
  tasks: const <ReminderTask>[],
  events: <ReminderEvent>[
    ReminderEvent(
      id: 'a',
      title: 'Kuliah',
      startsOn: startsOn,
      startsAt: '10:00',
      reminderOffsets: offsets,
      repeatRule: rule,
    ),
  ],
  reminderOffsets: '',
  now: DateTime(2026, 12, 23, 8),
);

void main() {
  test('bulanan tanggal 31 memakai hari terakhir lalu kembali ke 31', () {
    expect(_dates('{"freq":"monthly"}', DateTime(2027, 1, 31)), <String>[
      '2027-01-31',
      '2027-02-28',
      '2027-03-31',
      '2027-04-30',
    ]);
  });

  test('tahunan 29 Februari dan mingguan dengan pilihan hari', () {
    expect(_dates('{"freq":"yearly"}', DateTime(2028, 2, 29), 2), <String>[
      '2028-02-29',
      '2029-02-28',
    ]);
    expect(
      _dates('{"freq":"weekly","weekdays":[1,3]}', DateTime(2026, 12, 23), 3),
      <String>['2026-12-23', '2026-12-28', '2026-12-30'],
    );
  });

  test('akhir menurut tanggal dan jumlah; aturan rusak diabaikan', () {
    final DateTime start = DateTime(2026, 12, 23);
    expect(
      _dates('{"freq":"daily","until":"2026-12-24"}', start),
      hasLength(2),
    );
    expect(_dates('{"freq":"daily","count":3}', start), hasLength(3));
    expect(RepeatRule.parse('bukan json'), isNull);
    expect(RepeatRule.parse('{"freq":"hourly"}'), isNull);
  });

  test('seri tanpa akhir yang mulai nanti: 7 kemunculan, dua selisih', () {
    final List<PlannedReminder> list = _plan(
      '{"freq":"daily"}',
      offsets: '1440,60,0',
      startsOn: '2026-12-30',
    );
    expect(list, hasLength(14));
    expect(list.first.fireAt, DateTime(2026, 12, 30, 9));
    expect(list.first.key, 'event:a:2026-12-30:offset:60');
  });

  test('seri berakhir dijadwalkan seluruhnya', () {
    expect(_plan('{"freq":"weekly","count":16}'), hasLength(32));
  });
}
