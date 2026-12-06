import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';

/// Umpan balik sukses singkat (Design bagian 4). Satu Snack pada satu waktu.
abstract final class Snack {
  static void show(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = RbMotion.snack,
  }) {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final VoidCallback? action = onAction;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: duration,
          action: (actionLabel != null && action != null)
              ? SnackBarAction(label: actionLabel, onPressed: action)
              : null,
        ),
      );
  }
}
