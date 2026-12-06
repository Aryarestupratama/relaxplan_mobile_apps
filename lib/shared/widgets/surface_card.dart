import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_shadow.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Kartu putih radius 12 dengan garis dan bayangan lembut.
/// [color] mengganti latar (mis. pastel); teks di atas pastel tetap navy.
/// Bila [onTap] diberikan, seluruh kartu dapat disentuh dengan riak.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({super.key, required this.child, this.color, this.onTap});

  final Widget child;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final VoidCallback? tap = onTap;
    final Widget content = Padding(
      padding: EdgeInsets.all(context.rbSpace.cardPadding),
      child: child,
    );

    return Container(
      decoration: BoxDecoration(
        borderRadius: RbRadius.card,
        border: Border.all(color: colors.border, width: RbSize.borderWidth),
        boxShadow: RbShadow.card(colors),
      ),
      child: Material(
        color: color ?? colors.card,
        borderRadius: RbRadius.card,
        clipBehavior: Clip.antiAlias,
        child: tap == null ? content : InkWell(onTap: tap, child: content),
      ),
    );
  }
}
