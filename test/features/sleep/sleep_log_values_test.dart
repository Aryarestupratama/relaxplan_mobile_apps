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

  group('issue', () {
    test('sah: tanpa masalah', () {
      expect(SleepLogValues.issue('22:30', '06:00'), isNull);
    });

    test('jam sama', () {
      expect(SleepLogValues.issue('22:00', '22:00'), SleepTimeIssue.sameTime);
    });

    test('durasi di luar 1 sampai 16 jam', () {
      expect(
        SleepLogValues.issue('08:00', '01:00'),
        SleepTimeIssue.durationOutOfRange,
      );
      expect(
        SleepLogValues.issue('22:00', '22:30'),
        SleepTimeIssue.durationOutOfRange,
      );
    });
  });

  group('defaultWake', () {
    test('jam tidur ditambah target, lewat tengah malam', () {
      expect(SleepLogValues.defaultWake('21:00', 480), '05:00');
      expect(SleepLogValues.defaultWake('23:30', 450), '07:00');
    });

    test('target di luar batas dibatasi agar durasi bawaan sah', () {
      expect(SleepLogValues.defaultWake('21:00', 30), '22:00');
      expect(SleepLogValues.defaultWake('21:00', 2000), '13:00');
    });
  });

  test('recentDates mundur dari hari ini, melewati pergantian bulan', () {
    expect(SleepLogValues.recentDates('2026-12-02', count: 4), <String>[
      '2026-12-02',
      '2026-12-01',
      '2026-11-30',
      '2026-11-29',
    ]);
    expect(SleepLogValues.recentDates('2026-12-14'), hasLength(7));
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
