import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/time/sleep_clock.dart';

/// Jendela tidur harian: dari jam tidur sampai jam tidur + target tidur
/// (FR-P025, FR-P026). Fungsi murni atas jam dinding mengambang (RULE-P033):
/// tanpa jam sistem, zona waktu, atau basis data.
///
/// Jendela dapat melewati tengah malam (21.00 + 8 jam = 05.00). Pada satu
/// hari kalender ia menjadi satu atau dua potongan menit sejak 00.00:
/// potongan malam (jam tidur sampai tengah malam) dan, bila melewati tengah
/// malam, potongan dini hari (00.00 sampai jam bangun).
class SleepWindow {
  const SleepWindow._({
    required this.bedtimeMinutes,
    required this.targetMinutes,
  });

  /// Jendela dari [bedtime] (`HH:mm`) dan [targetMinutes]; null bila jam
  /// tidur tidak sah atau target tidak positif.
  static SleepWindow? from({
    required String? bedtime,
    required int targetMinutes,
  }) {
    final int? start = SleepClock.minutesOf(bedtime);
    if (start == null || targetMinutes <= 0) {
      return null;
    }
    // Target di atas satu hari tidak berarti; dibatasi agar potongan
    // tetap masuk akal.
    final int target = targetMinutes > AppConstants.minutesPerDay
        ? AppConstants.minutesPerDay
        : targetMinutes;
    return SleepWindow._(bedtimeMinutes: start, targetMinutes: target);
  }

  /// Menit sejak 00.00 saat jam tidur.
  final int bedtimeMinutes;
  final int targetMinutes;

  /// Menit sejak 00.00 (0..1439) saat bangun: jam tidur + target.
  int get wakeMinutes =>
      (bedtimeMinutes + targetMinutes) % AppConstants.minutesPerDay;

  /// Potongan jendela pada satu hari kalender, `[start, end)` dalam menit
  /// sejak 00.00. Paling banyak dua potongan.
  List<({int start, int end})> get segments {
    final int end = bedtimeMinutes + targetMinutes;
    if (end <= AppConstants.minutesPerDay) {
      return <({int start, int end})>[(start: bedtimeMinutes, end: end)];
    }
    return <({int start, int end})>[
      (start: bedtimeMinutes, end: AppConstants.minutesPerDay),
      (start: 0, end: end - AppConstants.minutesPerDay),
    ];
  }

  /// True bila blok `[start, end)` (menit sejak 00.00 pada hari yang sama)
  /// beririsan dengan jendela tidur. Blok yang hanya bersentuhan dengan
  /// batas jendela (selesai tepat saat jam tidur, atau mulai tepat saat
  /// bangun) tidak dihitung melewati jam tidur.
  bool overlaps({required int start, required int end}) {
    for (final ({int start, int end}) segment in segments) {
      if (start < segment.end && segment.start < end) {
        return true;
      }
    }
    return false;
  }

  @override
  bool operator ==(Object other) =>
      other is SleepWindow &&
      other.bedtimeMinutes == bedtimeMinutes &&
      other.targetMinutes == targetMinutes;

  @override
  int get hashCode => Object.hash(bedtimeMinutes, targetMinutes);
}
