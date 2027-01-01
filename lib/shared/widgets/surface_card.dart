import 'package:flutter/material.dart';
import 'package:relaxplan/shared/widgets/press_scale.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_shadow.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Kartu putih radius 12 dengan garis dan bayangan lembut.
/// [color] mengganti latar (mis. pastel); teks di atas pastel tetap navy.
/// Bila [onTap] diberikan, seluruh kartu dapat disentuh dengan riak.
/// [padding] mengganti jarak dalam (mis. nol untuk daftar baris).
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.color,
    this.onTap,
    this.padding,
    this.borderColor,
    this.borderWidth,
  });

  final Widget child;
  final Color? color;
  final VoidCallback? onTap;

  /// Mengganti jarak dalam kartu (bawaan `cardPadding`).
  final EdgeInsetsGeometry? padding;

  /// Mengganti warna dan tebal garis tepi (mis. kartu yang sedang dibuka);
  /// bawaan `border` dan [RbSize.borderWidth].
  final Color? borderColor;
  final double? borderWidth;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final VoidCallback? tap = onTap;
    final Widget content = Padding(
      padding: padding ?? EdgeInsets.all(context.rbSpace.cardPadding),
      child: child,
    );

    Widget card(ValueChanged<bool>? onPressed) => Container(
      decoration: BoxDecoration(
        borderRadius: RbRadius.card,
        border: Border.all(
          color: borderColor ?? colors.border,
          width: borderWidth ?? RbSize.borderWidth,
        ),
        boxShadow: RbShadow.card(colors),
      ),
      child: Material(
        color: color ?? colors.card,
        borderRadius: RbRadius.card,
        clipBehavior: Clip.antiAlias,
        child: tap == null
            ? content
            : Semantics(
                button: true,
                child: InkWell(
                  onTap: tap,
                  onHighlightChanged: onPressed,
                  child: content,
                ),
              ),
      ),
    );

    return tap == null
        ? card(null)
        : PressScale(builder: (_, ValueChanged<bool> set) => card(set));
  }
}
