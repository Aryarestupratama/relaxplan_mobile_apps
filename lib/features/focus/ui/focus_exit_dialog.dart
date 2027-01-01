import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/shared/widgets/app_motion.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Dialog keluar dari sesi fokus (mockup 25): "Lanjut fokus" (utama) dan
/// "Keluar" (teks). Mengembalikan true hanya bila pengguna memilih keluar.
abstract final class FocusExitDialog {
  static Future<bool> show(BuildContext context) async {
    final bool? leave = await showAppDialog<bool>(
      context: context,
      barrierColor: context.rbColors.primary.withValues(alpha: 0.4),
      // Pengurangan gerak: dialog langsung tampil (RULE-P055).
      animationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      builder: (BuildContext dialogContext) {
        final colors = dialogContext.rbColors;
        final text = dialogContext.rbText;
        final space = dialogContext.rbSpace;
        return Dialog(
          backgroundColor: colors.card,
          elevation: 8,
          shape: const RoundedRectangleBorder(borderRadius: RbRadius.panel),
          child: Padding(
            padding: EdgeInsets.all(space.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(AppTexts.focusExitTitle, style: text.h3),
                ),
                SizedBox(height: space.xs),
                Text(
                  AppTexts.focusExitMessage,
                  style: text.small.copyWith(color: colors.textSecondary),
                ),
                SizedBox(height: space.lg),
                TapShrink(
                  child: FilledButton(
                    key: const Key('focus_exit_continue'),
                    autofocus: true,
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                    child: const Text(AppTexts.focusExitContinue),
                  ),
                ),
                SizedBox(height: space.xs),
                TextButton(
                  key: const Key('focus_exit_confirm'),
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: const Text(
                    AppTexts.focusExitLeave,
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    return leave ?? false;
  }
}
