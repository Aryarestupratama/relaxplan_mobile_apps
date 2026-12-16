import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Ikon penanda di layar sukses (centang) dan gagal (awan) Bagi dengan AI
/// (mockup 16 dan 17): ikon `primary` di lingkaran `softLavender`.
///
/// Murni hiasan: arti layar sudah ada di judulnya, jadi disembunyikan dari
/// pembaca layar.
class SplitStatusIcon extends StatelessWidget {
  const SplitStatusIcon({required this.icon, super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;

    return ExcludeSemantics(
      child: Container(
        width: RbSize.splitStatusIcon,
        height: RbSize.splitStatusIcon,
        decoration: BoxDecoration(
          color: colors.softLavender,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: RbSize.icon, color: colors.primary),
      ),
    );
  }
}
