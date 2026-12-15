import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/inbox/data/inbox_group.dart';
import 'package:relaxplan/features/inbox/data/inbox_item.dart';

InboxItem _item(String id, DateTime firedAt, {DateTime? snoozedUntil}) {
  return InboxItem(
    id: id,
    reminderKey: 'k-$id',
    kind: 'deadline',
    title: 'Judul $id',
    body: 'Isi $id',
    payload: 'task:t1',
    firedAt: firedAt,
    isRead: false,
    snoozedUntil: snoozedUntil,
  );
}

void main() {
  final DateTime now = DateTime(2026, 12, 13, 12);
  const DayClock clock = DayClock(dayStartHour: 4);

  test('kosong menghasilkan tanpa kelompok', () {
    expect(InboxGroup.build(<InboxItem>[], now, clock), isEmpty);
  });

  test('mengelompokkan per hari tampilan, urutan tetap', () {
    final List<InboxGroup> groups = InboxGroup.build(
      <InboxItem>[
        _item('a', DateTime(2026, 12, 13, 11)),
        _item('b', DateTime(2026, 12, 13, 5)),
        _item('c', DateTime(2026, 12, 12, 21)),
        _item('d', DateTime(2026, 12, 6, 9)),
      ],
      now,
      clock,
    );

    expect(groups.map((InboxGroup g) => g.daysAgo).toList(), <int>[0, 1, 7]);
    expect(
      groups.map((InboxGroup g) => g.items.map((InboxItem i) => i.id).toList()),
      <List<String>>[
        <String>['a', 'b'],
        <String>['c'],
        <String>['d'],
      ],
    );
    expect(groups[2].date, DateTime(2026, 12, 6));
  });

  test('pukul 01.00 masih hari sebelumnya (jam awal hari 04.00)', () {
    final List<InboxGroup> groups = InboxGroup.build(
      <InboxItem>[_item('a', DateTime(2026, 12, 13, 1))],
      now,
      clock,
    );
    expect(groups.single.daysAgo, 1);
  });

  test('jam awal hari 00.00: pukul 01.00 adalah hari ini', () {
    final List<InboxGroup> groups = InboxGroup.build(
      <InboxItem>[_item('a', DateTime(2026, 12, 13, 1))],
      now,
      const DayClock(dayStartHour: 0),
    );
    expect(groups.single.daysAgo, 0);
  });

  test('item yang penundaannya sudah lewat ikut hari waktu berbunyi lagi', () {
    final List<InboxGroup> groups = InboxGroup.build(
      <InboxItem>[
        _item(
          'a',
          DateTime(2026, 12, 12, 9),
          snoozedUntil: DateTime(2026, 12, 13, 9),
        ),
      ],
      now,
      clock,
    );
    expect(groups.single.daysAgo, 0);
  });
}
