import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/core/time/sleep_window.dart';

/// Tugas dengan blok waktu yang melewati jam tidur beserta usulan geser ke
/// pagi (FR-P026). Hanya saran; keputusan tetap di pengguna.
class SleepConflict {
  const SleepConflict({this.shiftedStart, this.shiftedEnd});

  /// Jam mulai usulan (`HH:mm`, jam bangun); null bila blok tidak muat
  /// setelah bangun sehingga pilihan geser tidak ditawarkan.
  final String? shiftedStart;

  /// Jam selesai usulan; null bila blok semula tanpa jam selesai.
  final String? shiftedEnd;

  bool get canShift => shiftedStart != null;
}

/// Pemeriksaan blok waktu terhadap jam tidur (FR-P022 bagian kedua dan
/// FR-P026). Fungsi murni.
abstract final class SleepConflictCheck {
  /// Menit blok `[start, end)` pada hari tanggalnya, atau null bila [start]
  /// kosong atau tidak sah. [end] yang tidak sah atau tidak setelah [start]
  /// diperlakukan kosong, lalu blok dianggap berlangsung
  /// [AppConstants.defaultBlockMinutes] (sama dengan deteksi bentrok,
  /// OQ-P42a).
  static ({int start, int end, bool hasEnd})? spanOf({
    required String? startTime,
    required String? endTime,
  }) {
    final ({int hour, int minute})? start = FloatingTime.parseTime(startTime);
    if (start == null) {
      return null;
    }
    final int startMinutes = start.hour * 60 + start.minute;
    final ({int hour, int minute})? end = FloatingTime.parseTime(endTime);
    final int? endMinutes = end == null ? null : end.hour * 60 + end.minute;
    final bool endOk = endMinutes != null && endMinutes > startMinutes;
    return (
      start: startMinutes,
      end: endOk ? endMinutes : startMinutes + AppConstants.defaultBlockMinutes,
      hasEnd: endOk,
    );
  }

  /// True bila blok [startTime]..[endTime] melewati jendela tidur.
  static bool passesBedtime({
    required SleepWindow window,
    required String? startTime,
    required String? endTime,
  }) {
    final ({int start, int end, bool hasEnd})? span = spanOf(
      startTime: startTime,
      endTime: endTime,
    );
    if (span == null) {
      return false;
    }
    return window.overlaps(start: span.start, end: span.end);
  }

  /// Usulan untuk blok yang melewati jam tidur; null bila blok tidak
  /// melewatinya (tidak ada yang perlu ditanyakan).
  ///
  /// Geser ke pagi = mulai pada jam bangun di tanggal yang sama dengan
  /// lama blok yang sama `[Assumption, OQ-P43]`. Tanggal tidak berubah
  /// supaya tenggat tidak terlewat. Bila blok hasil geser masih
  /// beririsan dengan jendela tidur atau melewati 23.59, pilihan geser
  /// tidak ditawarkan ([SleepConflict.canShift] false).
  static SleepConflict? find({
    required SleepWindow window,
    required String? startTime,
    required String? endTime,
  }) {
    final ({int start, int end, bool hasEnd})? span = spanOf(
      startTime: startTime,
      endTime: endTime,
    );
    if (span == null || !window.overlaps(start: span.start, end: span.end)) {
      return null;
    }
    final int duration = span.end - span.start;
    final int newStart = window.wakeMinutes;
    final int newEnd = newStart + duration;
    final bool fits =
        newEnd < AppConstants.minutesPerDay &&
        !window.overlaps(start: newStart, end: newEnd);
    if (!fits) {
      return const SleepConflict();
    }
    return SleepConflict(
      shiftedStart: _format(newStart),
      shiftedEnd: span.hasEnd ? _format(newEnd) : null,
    );
  }

  /// True bila tanggal atau blok waktu pada formulir berbeda dari yang
  /// [saved] (null untuk tugas baru, selalu true). Dialog hanya muncul saat
  /// pengguna mengubah jadwalnya, bukan setiap kali tugas disunting.
  static bool blockChanged({
    required ({String? dueDate, String? startTime, String? endTime})? saved,
    required String? dueDate,
    required String? startTime,
    required String? endTime,
  }) {
    if (saved == null) {
      return true;
    }
    return saved.dueDate != dueDate ||
        saved.startTime != startTime ||
        saved.endTime != endTime;
  }

  static String _format(int minutes) =>
      FloatingTime.formatTime(minutes ~/ 60, minutes % 60);
}
