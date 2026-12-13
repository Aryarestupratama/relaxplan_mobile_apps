import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/notifications/reminder_hash.dart';
import 'package:relaxplan/core/notifications/reminder_offsets.dart';
import 'package:relaxplan/core/notifications/reminder_payload.dart';

void main() {
  group('ReminderOffsets', () {
    test('bawaan server terurai', () {
      expect(ReminderOffsets.parse('1440,60,0'), <int>[1440, 60, 0]);
    });

    test('unik dan urut dari terbesar', () {
      expect(ReminderOffsets.parse('0, 60,1440,60'), <int>[1440, 60, 0]);
    });

    test('teks kosong berarti tanpa pengingat', () {
      expect(ReminderOffsets.parse('  '), isEmpty);
    });

    test('teks rusak kembali ke bawaan', () {
      expect(ReminderOffsets.parse('abc,-5'), <int>[1440, 60, 0]);
    });

    test('entri tak valid dibuang, yang valid dipertahankan', () {
      expect(ReminderOffsets.parse('x,30'), <int>[30]);
      expect(ReminderOffsets.parse('99999999,10'), <int>[10]);
    });
  });

  group('ReminderPayload', () {
    test('bolak-balik hanya ID', () {
      expect(ReminderPayload.forTask('abc'), 'task:abc');
      expect(ReminderPayload.taskIdOf('task:abc'), 'abc');
    });

    test('payload asing, kosong, atau null ditolak', () {
      expect(ReminderPayload.taskIdOf('other:1'), isNull);
      expect(ReminderPayload.taskIdOf('task:'), isNull);
      expect(ReminderPayload.taskIdOf(null), isNull);
    });

    test('payload tidur hanya penanda, bukan payload tugas atau Fokus', () {
      expect(ReminderPayload.sleep, 'sleep');
      expect(ReminderPayload.taskIdOf(ReminderPayload.sleep), isNull);
      expect(ReminderPayload.isFocus(ReminderPayload.sleep), isFalse);
    });

    test('payload Fokus dikenali dan bukan payload tugas', () {
      expect(ReminderPayload.isFocus('focus'), isTrue);
      expect(ReminderPayload.isFocus('task:abc'), isFalse);
      expect(ReminderPayload.isFocus(null), isFalse);
      expect(ReminderPayload.taskIdOf(ReminderPayload.focus), isNull);
    });
  });

  group('ReminderHash', () {
    test('ID stabil dan dalam rentang 31 bit', () {
      final int id = ReminderHash.notificationId('task:a:offset:60');
      expect(id, ReminderHash.notificationId('task:a:offset:60'));
      expect(id, inInclusiveRange(0, ReminderHash.maxNotificationId));
      expect(id, isNot(ReminderHash.notificationId('task:b:offset:60')));
    });

    test('ID berikutnya melilit di batas', () {
      expect(
        ReminderHash.nextNotificationId(ReminderHash.maxNotificationId),
        0,
      );
    });

    test('sidik jari 16 heksadesimal, cocok dengan vektor FNV-1a', () {
      expect(ReminderHash.fingerprint('abc'), hasLength(16));
      expect(ReminderHash.fingerprint('a'), startsWith('e40c292c'));
      expect(
        ReminderHash.fingerprint('abc'),
        isNot(ReminderHash.fingerprint('abd')),
      );
    });
  });
}
