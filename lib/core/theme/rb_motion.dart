import 'package:flutter/widgets.dart';

/// Token gerak (Design bagian 2, RULE-P055).
abstract final class RbMotion {
  /// Umpan balik singkat.
  static const Duration feedback = Duration(milliseconds: 150);

  /// Transisi layar.
  static const Duration screen = Duration(milliseconds: 250);

  /// Animasi centang tugas (di bawah 300 ms).
  static const Duration check = Duration(milliseconds: 250);

  /// Animasi isian donat dan cincin ringkasan (di bawah 400 ms; mockup 44).
  static const Duration fill = Duration(milliseconds: 350);

  /// Lama Snack tampil.
  static const Duration snack = Duration(seconds: 4);

  static const Curve curve = Curves.easeOut;

  /// Mengembalikan [Duration.zero] bila pengguna meminta pengurangan gerak.
  static Duration resolve(BuildContext context, Duration duration) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
  }
}
