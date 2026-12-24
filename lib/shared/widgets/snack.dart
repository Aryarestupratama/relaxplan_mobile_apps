import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_colors.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Umpan balik sukses singkat (Design bagian 4). Satu Snack pada satu waktu.
abstract final class Snack {
  static void show(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = RbMotion.snack,
    bool success = false,
  }) {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final VoidCallback? action = onAction;
    // Gaya sukses: pil putih dengan centang dalam lingkaran hijau muda.
    final RbColors? colors = success ? context.rbColors : null;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: colors == null
              ? Text(message)
              : Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: colors.softMint,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        RbIcons.check,
                        size: RbSize.iconStatus,
                        color: colors.success,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        message,
                        style: context.rbText.small.copyWith(
                          color: colors.text,
                        ),
                      ),
                    ),
                  ],
                ),
          backgroundColor: colors?.card,
          shape: success ? const StadiumBorder() : null,
          actionOverflowThreshold: success ? 0.5 : null,
          duration: duration,
          action: (actionLabel != null && action != null)
              ? SnackBarAction(
                  label: actionLabel,
                  textColor: colors?.primary,
                  onPressed: action,
                )
              : null,
        ),
      );
  }
}
