import 'package:flutter/widgets.dart';

/// Token gerak (Design bagian 2, RULE-P055).
abstract final class RbMotion {
  /// Token gerak mikro: cepat, normal, pelan.
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);

  /// Umpan balik singkat.
  static const Duration feedback = Duration(milliseconds: 150);

  /// Transisi layar.
  static const Duration screen = Duration(milliseconds: 250);

  /// Animasi centang tugas (di bawah 300 ms).
  static const Duration check = Duration(milliseconds: 250);

  /// Animasi isian donat dan cincin ringkasan (di bawah 400 ms; mockup 44).
  static const Duration fill = Duration(milliseconds: 350);

  /// Busur timer Fokus bergerak mulus antar ketukan detik (TASK-P147).
  static const Duration dialTick = Duration(seconds: 1);

  /// Lama Snack tampil.
  static const Duration snack = Duration(seconds: 4);

  static const Curve curve = Curves.easeOut;

  /// Kurva animasi tugas P144 (OQ-P144): muncul, berulang, mendarat.
  static const Curve appear = Curves.easeOutCubic;
  static const Curve loop = Curves.easeInOutSine;
  static const Curve land = Curves.easeOutBack;

  /// Lama muncul: 300 sampai 500 ms.
  static const Duration appearShort = Duration(milliseconds: 300);
  static const Duration appearLong = Duration(milliseconds: 500);

  /// Centang tergambar (`DrawnCheck`).
  static const Duration drawnCheck = Duration(milliseconds: 450);

  /// Angka naik dari 0 (`CountUp`).
  static const Duration countUp = Duration(milliseconds: 600);

  /// Geser muncul, 4 sampai 8 dp (dipakai `Staggered` sampai 12 dp).
  static const double shift = 8;

  /// Benar bila pengguna meminta pengurangan gerak: tampilkan keadaan
  /// akhir tanpa gerak (RULE-P055).
  static bool reduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  /// Mengembalikan [Duration.zero] bila pengguna meminta pengurangan gerak.
  static Duration resolve(BuildContext context, Duration duration) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
  }
}
