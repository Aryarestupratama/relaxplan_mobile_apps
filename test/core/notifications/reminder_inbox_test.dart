import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/notifications/reminder_channel.dart';
import 'package:relaxplan/core/notifications/reminder_hash.dart';
import 'package:relaxplan/core/notifications/reminder_inbox.dart';
import 'package:relaxplan/core/notifications/reminder_platform.dart';
import 'package:relaxplan/core/texts/app_texts.dart';

PendingSnooze _snooze({
  String id = 'task:a:offset:60@2026-12-09T15:00:00',
  String payload = 'task:a',
  ReminderChannel channel = ReminderChannel.deadline,
}) {
  return PendingSnooze(
    id: id,
    until: DateTime(2026, 12, 9, 11, 30),
    channel: channel,
    title: 'Laporan praktikum',
    body: 'Tenggat hari ini pukul 16.00.',
    payload: payload,
  );
}

void main() {
  group('InboxStamp', () {
    test('format: waktu dinding tanpa zona dan tanpa pecahan detik', () {
      expect(
        InboxStamp.format(DateTime(2026, 12, 9, 9, 5, 7, 123, 456)),
        '2026-12-09T09:05:07',
      );
      expect(
        InboxStamp.format(DateTime(2026, 1, 2, 3, 4)),
        '2026-01-02T03:04:00',
      );
    });

    test('parse: bolak-balik; UTC, teks rusak, dan null ditolak', () {
      final DateTime at = DateTime(2026, 12, 9, 9, 5, 7);
      expect(InboxStamp.parse(InboxStamp.format(at)), at);
      expect(InboxStamp.parse('2026-12-09T09:05:07Z'), isNull);
      expect(InboxStamp.parse('bukan waktu'), isNull);
      expect(InboxStamp.parse(null), isNull);
    });

    test('urutan teks sama dengan urutan waktu', () {
      final List<DateTime> times = <DateTime>[
        DateTime(2026, 12, 9, 9),
        DateTime(2026, 12, 9, 10, 30),
        DateTime(2026, 12, 10, 8),
        DateTime(2027, 1, 1, 0, 1),
      ];
      final List<String> texts = <String>[
        for (final DateTime t in times) InboxStamp.format(t),
      ];
      final List<String> sorted = List<String>.of(texts)..sort();
      expect(sorted, texts);
    });

    test('entryId memuat kunci dan waktu tembak', () {
      expect(
        InboxStamp.entryId('task:a:offset:60', DateTime(2026, 12, 9, 15)),
        'task:a:offset:60@2026-12-09T15:00:00',
      );
    });
  });

  group('InboxEntryDraft', () {
    test('id mengikuti kunci dan waktu tembak', () {
      final InboxEntryDraft draft = InboxEntryDraft(
        reminderKey: 'sleep:bedtime:2026-12-09',
        fireAt: DateTime(2026, 12, 9, 21),
        channel: ReminderChannel.sleep,
        title: 't',
        body: 'b',
        payload: 'sleep',
      );
      expect(draft.id, 'sleep:bedtime:2026-12-09@2026-12-09T21:00:00');
    });
  });

  group('ReminderChannel.fromId', () {
    test('mengenali semua saluran dan menolak yang asing', () {
      for (final ReminderChannel channel in ReminderChannel.values) {
        expect(ReminderChannel.fromId(channel.id), channel);
      }
      expect(ReminderChannel.fromId('lain'), isNull);
    });
  });

  group('PendingSnooze', () {
    test('notifId stabil, tak negatif, dan berbeda per ID', () {
      final PendingSnooze a = _snooze();
      expect(a.notifId, _snooze().notifId);
      expect(a.notifId, ReminderHash.notificationId('snooze:${a.id}'));
      expect(a.notifId >= 0, isTrue);
      expect(a.notifId, isNot(_snooze(id: 'lain@2026-12-09T15:00:00').notifId));
    });

    test('taskId dari payload; null untuk pengingat tidur', () {
      expect(_snooze().taskId, 'a');
      expect(_snooze(payload: 'sleep').taskId, isNull);
    });

    test('toRequest membawa waktu, saluran, payload, dan mode', () {
      final ReminderRequest request = _snooze().toRequest(
        hide: false,
        exact: true,
      );
      expect(request.notifId, _snooze().notifId);
      expect(request.fireAt, DateTime(2026, 12, 9, 11, 30));
      expect(request.channel, ReminderChannel.deadline);
      expect(request.title, 'Laporan praktikum');
      expect(request.body, 'Tenggat hari ini pukul 16.00.');
      expect(request.payload, 'task:a');
      expect(request.hideOnLockscreen, isFalse);
      expect(request.exact, isTrue);
    });

    test('hide mengganti judul tugas dengan teks netral (RULE-P045)', () {
      final ReminderRequest request = _snooze().toRequest(
        hide: true,
        exact: false,
      );
      expect(request.title, AppTexts.reminderTitleHidden);
      expect(request.hideOnLockscreen, isTrue);
      expect(request.payload, 'task:a');
    });

    test('hide tidak mengubah judul pengingat tidur', () {
      final ReminderRequest request = _snooze(
        payload: 'sleep',
        channel: ReminderChannel.sleep,
      ).toRequest(hide: true, exact: false);
      expect(request.title, 'Laporan praktikum');
    });
  });
}
