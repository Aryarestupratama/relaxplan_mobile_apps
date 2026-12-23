import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/notifications/planned_reminder.dart';
import 'package:relaxplan/core/notifications/reminder_channel.dart';
import 'package:relaxplan/core/notifications/reminder_planner.dart';

void main() {
  final DateTime now = DateTime(2026, 12, 23, 8);

  List<PlannedReminder> build(ReminderEvent event, {int max = 200}) {
    return ReminderPlanner.build(
      tasks: const <ReminderTask>[],
      events: <ReminderEvent>[event],
      reminderOffsets: '60',
      now: now,
      maxReminders: max,
    );
  }

  test('acara berjam: 30 menit sebelum dan saat acara', () {
    final List<PlannedReminder> list = build(
      const ReminderEvent(
        id: 'a',
        title: 'Rapat',
        startsOn: '2026-12-24',
        startsAt: '10:00',
      ),
    );
    expect(list.map((r) => r.fireAt), <DateTime>[
      DateTime(2026, 12, 24, 9, 30),
      DateTime(2026, 12, 24, 10),
    ]);
    expect(list.every((r) => r.channel == ReminderChannel.event), isTrue);
    expect(list.first.payload, 'event:a');
    expect(list.first.taskId, isNull);
  });

  test('acara seharian jauh di depan: H-1 dan hari H pukul 09.00', () {
    final List<PlannedReminder> list = build(
      const ReminderEvent(id: 'b', title: 'Ujian', startsOn: '2027-06-10'),
    );
    expect(list.map((r) => r.fireAt), <DateTime>[
      DateTime(2027, 6, 9, 9),
      DateTime(2027, 6, 10, 9),
    ]);
  });

  test('waktu lewat dibuang dan batas jumlah mengambil yang terdekat', () {
    const ReminderEvent event = ReminderEvent(
      id: 'c',
      title: 'Kuliah',
      startsOn: '2026-12-23',
      startsAt: '10:00',
      reminderOffsets: '180,30,0',
    );
    expect(build(event, max: 1).single.fireAt, DateTime(2026, 12, 23, 9, 30));
  });
}
