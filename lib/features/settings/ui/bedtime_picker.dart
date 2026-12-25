import 'package:flutter/material.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/shared/widgets/time_wheel_dialog.dart';

/// Pemilih jam tidur sistem, dipakai bersama oleh kartu jam tidur
/// (SCR-P31) dan baris jam tidur di Penyiapan (SCR-P07).
abstract final class BedtimePicker {
  /// Membuka pemilih jam dengan [current] (`HH:mm`) sebagai nilai awal.
  /// Mengembalikan jam terpilih (`HH:mm`), atau null bila dibatalkan atau
  /// tidak berubah.
  static Future<String?> pick(BuildContext context, String current) async {
    final ({int hour, int minute})? parsed = FloatingTime.parseTime(current);
    final TimeOfDay? picked = await showTimeWheel(
      context: context,
      initialTime: parsed == null
          ? const TimeOfDay(hour: 21, minute: 0)
          : TimeOfDay(hour: parsed.hour, minute: parsed.minute),
    );
    if (picked == null) {
      return null;
    }
    final String chosen = FloatingTime.formatTime(picked.hour, picked.minute);
    return chosen == current ? null : chosen;
  }
}
