import 'package:flutter/material.dart';

/// Token jarak, basis 4 (Design bagian 2).
class RbSpace extends ThemeExtension<RbSpace> {
  const RbSpace({
    this.xs = 4,
    this.sm = 8,
    this.md = 12,
    this.lg = 16,
    this.xl = 24,
    this.xxl = 32,
    this.xxxl = 48,
    this.screenPadding = 16,
    this.guestPadding = 24,
    this.sectionGap = 24,
    this.cardGap = 12,
    this.cardPadding = 16,
  });

  static const RbSpace standard = RbSpace();

  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double xxl;
  final double xxxl;

  /// Padding sisi layar (24 untuk Onboarding dan layar tamu: [guestPadding]).
  final double screenPadding;
  final double guestPadding;

  /// Jarak antar bagian, antar kartu, dan di dalam kartu.
  final double sectionGap;
  final double cardGap;
  final double cardPadding;

  @override
  RbSpace copyWith() => this;

  @override
  RbSpace lerp(ThemeExtension<RbSpace>? other, double t) {
    if (other is! RbSpace) {
      return this;
    }
    return t < 0.5 ? this : other;
  }
}
