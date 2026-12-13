import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/time/sleep_clock.dart';

void main() {
  group('SleepClock', () {
    test('menit sejak tengah malam; bentuk salah menjadi null', () {
      expect(SleepClock.minutesOf('21:00'), 1260);
      expect(SleepClock.minutesOf('00:00'), 0);
      expect(SleepClock.minutesOf('23:59'), 1439);
      expect(SleepClock.minutesOf('24:00'), isNull);
      expect(SleepClock.minutesOf('9:00'), isNull);
      expect(SleepClock.minutesOf(null), isNull);
    });

    test('titik tengah tidur: jam tidur + setengah target (FR-P025)', () {
      expect(SleepClock.midsleepTime('21:00', 480), '01:00');
      expect(SleepClock.midsleepTime('23:30', 480), '03:30');
      expect(SleepClock.midsleepTime('22:00', 360), '01:00');
    });

    test('target ganjil dibulatkan ke bawah per menit', () {
      // 450 menit: setengahnya 225 menit = 3 jam 45 menit.
      expect(SleepClock.midsleepTime('21:00', 450), '00:45');
      expect(SleepClock.midsleepTime('21:00', 241), '23:00');
    });

    test('titik tengah dan jam bangun dapat melewati tengah malam', () {
      expect(SleepClock.midsleepTime('23:00', 720), '05:00');
      expect(SleepClock.wakeTime('21:00', 480), '05:00');
      expect(SleepClock.wakeTime('00:00', 480), '08:00');
    });

    test('jam tidur salah menjadi null', () {
      expect(SleepClock.midsleepTime('abc', 480), isNull);
      expect(SleepClock.wakeTime(null, 480), isNull);
    });
  });
}
