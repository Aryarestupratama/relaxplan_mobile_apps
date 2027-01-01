import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/land_in.dart';
import 'package:relaxplan/shared/widgets/staggered.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Keadaan kosong: ikon di lingkaran pastel, pesan hangat, dan satu aksi
/// opsional (Design bagian 4). [icon] diberikan pemanggil.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.animateIcon = false,
    this.iconBackground,
    this.titleStyle,
  });

  /// Gaya judul; bawaan `h2`.
  final TextStyle? titleStyle;

  /// Warna lingkaran ikon; bawaan `soft`.
  final Color? iconBackground;

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Ikon mendarat satu kali saat tampil (`LandIn`, P149). Bawaan mati agar
  /// layar lain tidak berubah.
  final bool animateIcon;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String? label = actionLabel;
    final VoidCallback? onTap = onAction;

    final Widget iconCircle = Container(
      width: RbSize.illustration,
      height: RbSize.illustration,
      decoration: BoxDecoration(
        color: iconBackground ?? colors.soft,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: RbSize.icon, color: colors.primary),
    );

    return Padding(
      padding: EdgeInsets.all(space.screenPadding),
      // Ikon dan teks muncul bertahap sekali.
      child: Staggered(
        duration: RbMotion.slow,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          animateIcon ? LandIn(child: iconCircle) : iconCircle,
          SizedBox(height: space.lg),
          Semantics(
            header: true,
            child: Text(
              title,
              style: titleStyle ?? text.h2,
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: space.sm),
          Text(message, style: text.small, textAlign: TextAlign.center),
          if (label != null && onTap != null) ...<Widget>[
            SizedBox(height: space.xl),
            TapShrink(
              child: FilledButton(onPressed: onTap, child: Text(label)),
            ),
          ],
        ],
      ),
    );
  }
}
