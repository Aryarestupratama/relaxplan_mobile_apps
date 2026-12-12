import 'package:relaxplan/core/texts/app_texts.dart';

/// Teks angka untuk layar Fokus.
abstract final class FocusLabels {
  /// `mm:ss` dari [remaining], dibulatkan ke atas ke detik penuh supaya
  /// "00:00" hanya tampil saat sesi benar-benar habis.
  static String clock(Duration remaining) {
    if (remaining.inMilliseconds <= 0) {
      return '00:00';
    }
    final int total = (remaining.inMilliseconds + 999) ~/ 1000;
    final String minutes = (total ~/ 60).toString().padLeft(2, '0');
    final String seconds = (total % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  /// Lama fokus untuk ringkasan: menit penuh, atau "kurang dari 1 menit".
  static String duration(int seconds) {
    final int minutes = seconds ~/ 60;
    return minutes < 1
        ? AppTexts.focusUnderOneMinute
        : AppTexts.focusMinutes(minutes);
  }
}
