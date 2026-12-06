import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_colors.dart';

/// Token tipografi (Design bagian 2): Plus Jakarta Sans, ukuran dalam sp.
class RbText extends ThemeExtension<RbText> {
  const RbText({
    required this.body,
    required this.small,
    required this.caption,
    required this.h3,
    required this.h2,
    required this.h1,
    required this.button,
    required this.timer,
  });

  factory RbText.fromColors(RbColors colors) {
    return RbText(
      body: TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w500,
        height: 1.5,
        color: colors.text,
      ),
      small: TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: colors.textSecondary,
      ),
      caption: TextStyle(
        fontFamily: fontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: colors.textMuted,
      ),
      h3: TextStyle(
        fontFamily: fontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: colors.text,
      ),
      h2: TextStyle(
        fontFamily: fontFamily,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: colors.text,
      ),
      h1: TextStyle(
        fontFamily: fontFamily,
        fontSize: 28,
        fontWeight: FontWeight.w800,
        height: 1.2,
        color: colors.text,
      ),
      // Warna tombol ditentukan oleh gaya tombol.
      button: const TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 1.2,
      ),
      timer: TextStyle(
        fontFamily: fontFamily,
        fontSize: 56,
        fontWeight: FontWeight.w700,
        height: 1.1,
        color: colors.text,
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      ),
    );
  }

  /// Nama keluarga font di `pubspec.yaml`.
  static const String fontFamily = 'PlusJakartaSans';

  final TextStyle body;
  final TextStyle small;
  final TextStyle caption;
  final TextStyle h3;
  final TextStyle h2;
  final TextStyle h1;
  final TextStyle button;

  /// Angka timer Pomodoro (Fase 2).
  final TextStyle timer;

  @override
  RbText copyWith() => this;

  @override
  RbText lerp(ThemeExtension<RbText>? other, double t) {
    if (other is! RbText) {
      return this;
    }
    return t < 0.5 ? this : other;
  }
}
