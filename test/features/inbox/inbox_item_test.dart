import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/notifications/reminder_channel.dart';
import 'package:relaxplan/features/inbox/data/inbox_item.dart';

InboxItem _item(
  String id,
  DateTime firedAt, {
  bool isRead = false,
  DateTime? snoozedUntil,
  String kind = 'deadline',
  String payload = 'task:t1',
}) {
  return InboxItem(
    id: id,
    reminderKey: 'k-$id',
    kind: kind,
    title: 'Judul $id',
    body: 'Isi $id',
    payload: payload,
    firedAt: firedAt,
    isRead: isRead,
    snoozedUntil: snoozedUntil,
  );
}

void main() {
  final DateTime now = DateTime(2026, 12, 13, 12);

  group('InboxItem.visible', () {
    test('menyembunyikan pengingat yang belum waktunya', () {
      final List<InboxItem> shown = InboxItem.visible(<InboxItem>[
        _item('lewat', DateTime(2026, 12, 13, 9)),
        _item('tepat', DateTime(2026, 12, 13, 12)),
        _item('nanti', DateTime(2026, 12, 13, 12, 1)),
      ], now);
      expect(shown.map((InboxItem i) => i.id).toList(), <String>[
        'tepat',
        'lewat',
      ]);
    });

    test('terbaru lebih dulu; waktu sama diurutkan menurut ID', () {
      final List<InboxItem> shown = InboxItem.visible(<InboxItem>[
        _item('b', DateTime(2026, 12, 12, 9)),
        _item('c', DateTime(2026, 12, 13, 9)),
        _item('a', DateTime(2026, 12, 12, 9)),
      ], now);
      expect(shown.map((InboxItem i) => i.id).toList(), <String>[
        'c',
        'a',
        'b',
      ]);
    });

    test('penundaan yang sudah lewat naik ke waktu berbunyi lagi', () {
      final List<InboxItem> shown = InboxItem.visible(<InboxItem>[
        _item('baru', DateTime(2026, 12, 13, 8)),
        _item(
          'lama',
          DateTime(2026, 12, 10, 8),
          snoozedUntil: DateTime(2026, 12, 13, 10),
        ),
      ], now);
      expect(shown.first.id, 'lama');
    });

    test('penundaan yang belum lewat tetap di urutan asal', () {
      final List<InboxItem> shown = InboxItem.visible(<InboxItem>[
        _item('baru', DateTime(2026, 12, 13, 8)),
        _item(
          'lama',
          DateTime(2026, 12, 10, 8),
          snoozedUntil: DateTime(2026, 12, 13, 15),
        ),
      ], now);
      expect(shown.first.id, 'baru');
    });
  });

  group('status', () {
    test('isSnoozed hanya sebelum waktu berbunyi lagi', () {
      final InboxItem item = _item(
        'a',
        DateTime(2026, 12, 13, 9),
        snoozedUntil: DateTime(2026, 12, 13, 13),
      );
      expect(item.isSnoozed(now), isTrue);
      expect(item.isSnoozed(DateTime(2026, 12, 13, 13)), isFalse);
      expect(_item('b', DateTime(2026, 12, 13, 9)).isSnoozed(now), isFalse);
    });

    test('isUnread: belum dibaca dan tidak sedang ditunda', () {
      final DateTime fired = DateTime(2026, 12, 13, 9);
      expect(_item('a', fired).isUnread(now), isTrue);
      expect(_item('a', fired, isRead: true).isUnread(now), isFalse);
      expect(
        _item(
          'a',
          fired,
          snoozedUntil: DateTime(2026, 12, 13, 13),
        ).isUnread(now),
        isFalse,
      );
      expect(
        _item(
          'a',
          fired,
          snoozedUntil: DateTime(2026, 12, 13, 11),
        ).isUnread(now),
        isTrue,
      );
    });

    test('unreadCount tidak menghitung yang belum waktunya atau dibaca', () {
      final int count = InboxItem.unreadCount(<InboxItem>[
        _item('a', DateTime(2026, 12, 13, 9)),
        _item('b', DateTime(2026, 12, 13, 9), isRead: true),
        _item('c', DateTime(2026, 12, 13, 14)),
        _item(
          'd',
          DateTime(2026, 12, 13, 9),
          snoozedUntil: DateTime(2026, 12, 13, 13),
        ),
        _item('e', DateTime(2026, 12, 12, 9)),
      ], now);
      expect(count, 2);
    });
  });

  group('turunan payload dan saluran', () {
    test('taskId dan isSleep', () {
      final DateTime fired = DateTime(2026, 12, 13, 9);
      final InboxItem task = _item('a', fired);
      expect(task.taskId, 't1');
      expect(task.isSleep, isFalse);
      expect(task.channel, ReminderChannel.deadline);

      final InboxItem sleep = _item(
        's',
        fired,
        kind: 'sleep',
        payload: 'sleep',
      );
      expect(sleep.taskId, isNull);
      expect(sleep.isSleep, isTrue);
      expect(
        _item('m', fired, kind: 'sleep_affirmation', payload: 'sleep').isSleep,
        isTrue,
      );
      expect(_item('x', fired, kind: 'asing').channel, isNull);
    });

    test('copyWith mengubah status baca dan penundaan saja', () {
      final InboxItem item = _item('a', DateTime(2026, 12, 13, 9));
      final InboxItem read = item.copyWith(isRead: true);
      expect(read.isRead, isTrue);
      expect(read.id, 'a');
      expect(read.title, item.title);
      final InboxItem snoozed = item.copyWith(
        snoozedUntil: DateTime(2026, 12, 13, 13),
      );
      expect(snoozed.snoozedUntil, DateTime(2026, 12, 13, 13));
      expect(snoozed.isRead, isFalse);
    });
  });
}
