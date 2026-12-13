import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/features/inbox/data/snooze_option.dart';

void main() {
  final DateTime now = DateTime(2026, 12, 13, 10, 17, 45);

  test('pilihan menit dibulatkan ke menit penuh', () {
    expect(
      SnoozeOption.shortWhile.resolve(now),
      DateTime(2026, 12, 13, 10, 27),
    );
    expect(SnoozeOption.longWhile.resolve(now), DateTime(2026, 12, 13, 11, 17));
  });

  test('melewati tengah malam dan akhir tahun', () {
    expect(
      SnoozeOption.shortWhile.resolve(DateTime(2026, 12, 31, 23, 55)),
      DateTime(2027, 1, 1, 0, 5),
    );
  });

  test('besok pagi: pukul 09.00 hari kalender berikutnya', () {
    expect(
      SnoozeOption.tomorrowMorning.resolve(now),
      DateTime(2026, 12, 14, 9),
    );
    expect(
      SnoozeOption.tomorrowMorning.resolve(DateTime(2026, 12, 31, 23, 59)),
      DateTime(2027, 1, 1, 9),
    );
    // Dini hari tetap "besok", bukan pagi yang sama.
    expect(
      SnoozeOption.tomorrowMorning.resolve(DateTime(2026, 12, 13, 1)),
      DateTime(2026, 12, 14, 9),
    );
  });

  test('hasil selalu setelah sekarang', () {
    for (final SnoozeOption option in SnoozeOption.values) {
      expect(option.resolve(now).isAfter(now), isTrue);
    }
  });
}
