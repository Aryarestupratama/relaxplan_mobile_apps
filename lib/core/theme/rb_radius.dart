import 'package:flutter/material.dart';

/// Token radius sudut (Design bagian 2).
abstract final class RbRadius {
  /// Input dan kontrol kecil.
  static const BorderRadius input = BorderRadius.all(Radius.circular(8));

  /// Kartu.
  static const BorderRadius card = BorderRadius.all(Radius.circular(12));

  /// Kartu kelompok di formulir tugas.
  static const BorderRadius group = BorderRadius.all(Radius.circular(16));

  /// Gelembung.
  static const BorderRadius bubble = BorderRadius.all(Radius.circular(20));

  /// Panel, sheet, dialog, wadah ilustrasi besar.
  static const BorderRadius panel = BorderRadius.all(Radius.circular(24));

  /// Sudut bawah panel berwarna di kepala layar (radius panel).
  static const BorderRadius panelBottom = BorderRadius.vertical(
    bottom: Radius.circular(24),
  );

  /// Sudut atas sheet bawah (radius panel).
  static const BorderRadius sheet = BorderRadius.vertical(
    top: Radius.circular(24),
  );

  /// Pil penuh: chip, tombol, saklar.
  static const BorderRadius pill = BorderRadius.all(Radius.circular(999));
}
