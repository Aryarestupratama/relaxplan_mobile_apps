import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/time/sleep_window.dart';
import 'package:relaxplan/features/sleep/state/sleep_conflict.dart';

void main() {
  final SleepWindow window = SleepWindow.from(
    bedtime: '21:00',
    targetMinutes: 480,
  )!;

  group('SleepConflictCheck.passesBedtime', () {
    test('blok malam melewati jam tidur', () {
      expect(
        SleepConflictCheck.passesBedtime(
          window: window,
          startTime: '22:00',
          endTime: '23:00',
        ),
        isTrue,
      );
    });

    test('blok siang tidak', () {
      expect(
        SleepConflictCheck.passesBedtime(
          window: window,
          startTime: '09:00',
          endTime: '10:00',
        ),
        isFalse,
      );
    });

    test('tanpa jam mulai tidak pernah melewati', () {
      expect(
        SleepConflictCheck.passesBedtime(
          window: window,
          startTime: null,
          endTime: '23:00',
        ),
        isFalse,
      );
    });

    test('tanpa jam selesai dihitung 60 menit (OQ-P42a)', () {
      // 20.30 + 60 menit = 21.30: melewati jam tidur 21.00.
      expect(
        SleepConflictCheck.passesBedtime(
          window: window,
          startTime: '20:30',
          endTime: null,
        ),
        isTrue,
      );
      // 19.30 + 60 menit = 20.30: belum.
      expect(
        SleepConflictCheck.passesBedtime(
          window: window,
          startTime: '19:30',
          endTime: null,
        ),
        isFalse,
      );
    });

    test('jam selesai yang tidak setelah jam mulai diperlakukan kosong', () {
      expect(
        SleepConflictCheck.passesBedtime(
          window: window,
          startTime: '19:00',
          endTime: '18:00',
        ),
        isFalse,
      );
    });
  });

  group('SleepConflictCheck.find', () {
    test('blok yang tidak melewati jam tidur: null', () {
      expect(
        SleepConflictCheck.find(
          window: window,
          startTime: '09:00',
          endTime: '10:00',
        ),
        isNull,
      );
    });

    test('geser ke jam bangun dengan lama blok yang sama', () {
      final SleepConflict? c = SleepConflictCheck.find(
        window: window,
        startTime: '22:00',
        endTime: '23:30',
      );
      expect(c, isNotNull);
      expect(c!.canShift, isTrue);
      expect(c.shiftedStart, '05:00');
      expect(c.shiftedEnd, '06:30');
    });

    test('tanpa jam selesai: hanya jam mulai yang digeser', () {
      final SleepConflict? c = SleepConflictCheck.find(
        window: window,
        startTime: '22:00',
        endTime: null,
      );
      expect(c!.shiftedStart, '05:00');
      expect(c.shiftedEnd, isNull);
    });

    test('blok dini hari digeser ke jam bangun yang sama', () {
      final SleepConflict? c = SleepConflictCheck.find(
        window: window,
        startTime: '02:00',
        endTime: '03:00',
      );
      expect(c!.shiftedStart, '05:00');
      expect(c.shiftedEnd, '06:00');
    });

    test('blok yang tidak muat setelah bangun: geser tidak ditawarkan', () {
      // 21.00 + 8 jam; blok 16 jam dari 05.00 berakhir 21.00 (tepat jam
      // tidur, muat), blok 17 jam tidak muat.
      final SleepConflict? fits = SleepConflictCheck.find(
        window: window,
        startTime: '20:00',
        endTime: '23:00',
      );
      expect(fits!.canShift, isTrue);
      final SleepConflict? tooLong = SleepConflictCheck.find(
        window: window,
        startTime: '00:00',
        endTime: '23:59',
      );
      expect(tooLong, isNotNull);
      expect(tooLong!.canShift, isFalse);
      expect(tooLong.shiftedStart, isNull);
      expect(tooLong.shiftedEnd, isNull);
    });

    test('hasil geser yang melewati 23.59 tidak ditawarkan', () {
      final SleepWindow late = SleepWindow.from(
        bedtime: '02:00',
        targetMinutes: 480,
      )!;
      // Bangun 10.00; blok 14 jam dari 10.00 berakhir 24.00: tidak sah.
      final SleepConflict? c = SleepConflictCheck.find(
        window: late,
        startTime: '01:00',
        endTime: '15:00',
      );
      expect(c, isNotNull);
      expect(c!.canShift, isFalse);
    });
  });

  group('SleepConflictCheck.blockChanged', () {
    const ({String? dueDate, String? startTime, String? endTime}) saved = (
      dueDate: '2026-12-07',
      startTime: '22:00',
      endTime: '23:00',
    );

    test('tugas baru selalu dianggap berubah', () {
      expect(
        SleepConflictCheck.blockChanged(
          saved: null,
          dueDate: '2026-12-07',
          startTime: '22:00',
          endTime: '23:00',
        ),
        isTrue,
      );
    });

    test('blok sama dengan yang tersimpan: tidak berubah', () {
      expect(
        SleepConflictCheck.blockChanged(
          saved: saved,
          dueDate: '2026-12-07',
          startTime: '22:00',
          endTime: '23:00',
        ),
        isFalse,
      );
    });

    test('tanggal, jam mulai, atau jam selesai berbeda: berubah', () {
      expect(
        SleepConflictCheck.blockChanged(
          saved: saved,
          dueDate: '2026-12-08',
          startTime: '22:00',
          endTime: '23:00',
        ),
        isTrue,
      );
      expect(
        SleepConflictCheck.blockChanged(
          saved: saved,
          dueDate: '2026-12-07',
          startTime: '22:30',
          endTime: '23:00',
        ),
        isTrue,
      );
      expect(
        SleepConflictCheck.blockChanged(
          saved: saved,
          dueDate: '2026-12-07',
          startTime: '22:00',
          endTime: null,
        ),
        isTrue,
      );
    });
  });
}
