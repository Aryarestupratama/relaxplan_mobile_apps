import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/features/sleep/data/sleep_log_values.dart';

void main() {
  group('durationMinutes', () {
    test('lewat tengah malam', () {
      expect(SleepLogValues.durationMinutes('22:30', '06:00'), 450);
    });

    test('setelah tengah malam di hari yang sama', () {
      expect(SleepLogValues.durationMinutes('00:30', '07:30'), 420);
    });

    test('menerima HH:mm:ss', () {
      expect(SleepLogValues.durationMinutes('22:30:00', '06:00:00'), 450);
    });

    test('jam sama atau tidak valid: null', () {
      expect(SleepLogValues.durationMinutes('22:30', '22:30'), isNull);
      expect(SleepLogValues.durationMinutes('25:00', '06:00'), isNull);
      expect(SleepLogValues.durationMinutes('22:30', 'pagi'), isNull);
    });
  });

  group('isValidDuration', () {
    test('batas 1 sampai 16 jam', () {
      expect(SleepLogValues.isValidDuration('22:00', '23:00'), isTrue);
      expect(SleepLogValues.isValidDuration('22:00', '22:30'), isFalse);
      expect(SleepLogValues.isValidDuration('22:00', '14:00'), isTrue);
      expect(SleepLogValues.isValidDuration('22:00', '15:00'), isFalse);
    });
  });

  test('clockOfMinute', () {
    expect(SleepLogValues.clockOfMinute(0), '00:00');
    expect(SleepLogValues.clockOfMinute(375), '06:15');
    expect(SleepLogValues.clockOfMinute(1350), '22:30');
  });

  group('format', () {
    test('normalizeTime', () {
      expect(SleepLogValues.normalizeTime('06:05:00'), '06:05');
      expect(SleepLogValues.normalizeTime('6:05'), isNull);
      expect(SleepLogValues.normalizeTime('24:00'), isNull);
    });

    test('isDate menolak tanggal yang tidak ada', () {
      expect(SleepLogValues.isDate('2026-12-18'), isTrue);
      expect(SleepLogValues.isDate('2026-02-30'), isFalse);
      expect(SleepLogValues.isDate('18-12-2026'), isFalse);
    });
  });
}
