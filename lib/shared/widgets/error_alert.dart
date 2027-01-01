import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/shared/widgets/staggered.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Galat sistem (Design bagian 4): kartu netral dengan ikon, pesan, dan
/// "Coba lagi" bila [onRetry] diberikan. Tidak memakai warna merah
/// (RULE-P052); input pengguna tidak disentuh.
class ErrorAlert extends StatelessWidget {
  const ErrorAlert({
    super.key,
    required this.icon,
    required this.message,
    this.onRetry,
  });

  final IconData icon;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final VoidCallback? retry = onRetry;

    return Staggered(
      duration: RbMotion.normal,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          liveRegion: true,
          container: true,
          child: Container(
            padding: EdgeInsets.all(space.cardPadding),
            decoration: BoxDecoration(
              color: colors.surfaceAlt,
              borderRadius: RbRadius.card,
            ),
            child: Row(
              children: <Widget>[
                Icon(icon, size: RbSize.icon, color: colors.primary),
                SizedBox(width: space.md),
                Expanded(child: Text(message, style: context.rbText.body)),
                if (retry != null)
                  TextButton(
                    onPressed: retry,
                    child: const Text(AppTexts.retry),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
