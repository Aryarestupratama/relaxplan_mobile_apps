import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_shadow.dart';

/// Kartu putih radius 12 dengan garis dan bayangan lembut.
/// [color] mengganti latar (mis. pastel); teks di atas pastel tetap navy.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({super.key, required this.child, this.color});

  final Widget child;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    return Container(
      padding: EdgeInsets.all(context.rbSpace.cardPadding),
      decoration: BoxDecoration(
        color: color ?? colors.card,
        borderRadius: RbRadius.card,
        border: Border.all(color: colors.border),
        boxShadow: RbShadow.card(colors),
      ),
      child: child,
    );
  }
}
