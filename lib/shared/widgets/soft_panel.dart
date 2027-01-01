import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_shadow.dart';

/// Panel putih tanpa garis tepi, radius 16, berbayang lembut (mockup Catatan
/// 32 sampai 34). Riak sentuhan anak ikut terpotong di sudut.
class SoftPanel extends StatelessWidget {
  const SoftPanel({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: RbRadius.group,
        boxShadow: RbShadow.card(colors),
      ),
      child: Material(
        color: colors.card,
        borderRadius: RbRadius.group,
        clipBehavior: Clip.antiAlias,
        child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
      ),
    );
  }
}
