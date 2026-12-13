import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/time/sleep_window.dart';

void main() {
  group('SleepWindow (FR-P025, FR-P026)', () {
    test('jam tidur salah atau target tidak positif menjadi null', () {
      expect(SleepWindow.from(bedtime: 'abc', targetMinutes: 480), isNull);
      expect(SleepWindow.from(bedtime: null, targetMinutes: 480), isNull);
      expect(SleepWindow.from(bedtime: '21:00', targetMinutes: 0), isNull);
    });

    test('21.00 + 8 jam: potongan malam dan potongan dini hari', () {
      final SleepWindow w = SleepWindow.from(
        bedtime: '21:00',
        targetMinutes: 480,
      )!;
      expect(w.bedtimeMinutes, 1260);
      expect(w.wakeMinutes, 300);
      expect(w.segments, <({int start, int end})>[
        (start: 1260, end: 1440),
        (start: 0, end: 300),
      ]);
    });

    test('jendela yang tidak melewati tengah malam satu potongan', () {
      final SleepWindow w = SleepWindow.from(
        bedtime: '00:30',
        targetMinutes: 480,
      )!;
      expect(w.segments, <({int start, int end})>[(start: 30, end: 510)]);
      expect(w.wakeMinutes, 510);
    });

    test('jendela berakhir tepat tengah malam: bangun pukul 00.00', () {
      final SleepWindow w = SleepWindow.from(
        bedtime: '16:00',
        targetMinutes: 480,
      )!;
      expect(w.segments, <({int start, int end})>[(start: 960, end: 1440)]);
      expect(w.wakeMinutes, 0);
    });

    test('blok malam dan blok dini hari melewati jam tidur', () {
      final SleepWindow w = SleepWindow.from(
        bedtime: '21:00',
        targetMinutes: 480,
      )!;
      expect(w.overlaps(start: 22 * 60, end: 23 * 60), isTrue);
      expect(w.overlaps(start: 3 * 60, end: 4 * 60), isTrue);
      expect(w.overlaps(start: 20 * 60 + 30, end: 21 * 60 + 30), isTrue);
      expect(w.overlaps(start: 4 * 60 + 30, end: 5 * 60 + 30), isTrue);
    });

    test('blok siang tidak melewati jam tidur', () {
      final SleepWindow w = SleepWindow.from(
        bedtime: '21:00',
        targetMinutes: 480,
      )!;
      expect(w.overlaps(start: 9 * 60, end: 10 * 60), isFalse);
      expect(w.overlaps(start: 19 * 60, end: 20 * 60), isFalse);
    });

    test('yang hanya bersentuhan dengan batas jendela tidak dihitung', () {
      final SleepWindow w = SleepWindow.from(
        bedtime: '21:00',
        targetMinutes: 480,
      )!;
      // Selesai tepat saat jam tidur.
      expect(w.overlaps(start: 20 * 60, end: 21 * 60), isFalse);
      // Mulai tepat saat bangun.
      expect(w.overlaps(start: 5 * 60, end: 6 * 60), isFalse);
    });

    test('blok yang melewati 24.00 (tanpa jam selesai) tetap terdeteksi', () {
      final SleepWindow w = SleepWindow.from(
        bedtime: '23:45',
        targetMinutes: 480,
      )!;
      expect(w.overlaps(start: 23 * 60 + 30, end: 24 * 60 + 30), isTrue);
    });

    test('target di atas sehari dibatasi satu hari', () {
      final SleepWindow w = SleepWindow.from(
        bedtime: '21:00',
        targetMinutes: 5000,
      )!;
      expect(w.targetMinutes, 1440);
      expect(w.overlaps(start: 12 * 60, end: 13 * 60), isTrue);
    });

    test('sama bila jam tidur dan target sama', () {
      final SleepWindow a = SleepWindow.from(
        bedtime: '21:00',
        targetMinutes: 480,
      )!;
      final SleepWindow b = SleepWindow.from(
        bedtime: '21:00',
        targetMinutes: 480,
      )!;
      final SleepWindow c = SleepWindow.from(
        bedtime: '22:00',
        targetMinutes: 480,
      )!;
      expect(a == b, isTrue);
      expect(a.hashCode, b.hashCode);
      expect(a == c, isFalse);
    });
  });
}
