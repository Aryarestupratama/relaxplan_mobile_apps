import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';

/// Dialog konfirmasi radius 24 (CMP-P09). Fokus awal pada aksi aman
/// ([AppTexts.cancel]); aksi merusak berteks `danger`. Mengembalikan true
/// hanya bila pengguna menekan aksi konfirmasi.
abstract final class AppConfirmDialog {
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    bool destructive = false,
  }) async {
    final bool? result = await showDialog<bool>(
      context: context,
      // Pengurangan gerak: dialog langsung tampil (RULE-P055).
      animationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      builder: (dialogContext) {
        final colors = dialogContext.rbColors;
        return AlertDialog(
          backgroundColor: colors.card,
          // Elevasi 0 agar Material 3 tidak menambah tint pada latar putih.
          elevation: 0,
          shape: const RoundedRectangleBorder(borderRadius: RbRadius.panel),
          title: Text(title, style: dialogContext.rbText.h2),
          content: Text(message, style: dialogContext.rbText.small),
          actions: <Widget>[
            TextButton(
              autofocus: true,
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(AppTexts.cancel),
            ),
            TextButton(
              style: destructive
                  ? TextButton.styleFrom(foregroundColor: colors.danger)
                  : null,
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(confirmLabel),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }
}
