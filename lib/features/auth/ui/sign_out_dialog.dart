import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/shared/widgets/app_motion.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Dialog Keluar dari akun (mockup Dialog Keluar): ikon di lingkaran
/// lavender, "Batal" sebagai aksi utama (fokus awal) dan "Keluar" sebagai
/// tombol bergaris. Keluar bukan aksi merusak, jadi tidak berwarna merah.
/// Mengembalikan true hanya bila pengguna menekan "Keluar".
abstract final class SignOutDialog {
  static Future<bool> show(
    BuildContext context, {
    required bool unsynced,
  }) async {
    final bool? result = await showAppDialog<bool>(
      context: context,
      // Pengurangan gerak: dialog langsung tampil (RULE-P055).
      animationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      builder: (BuildContext dialogContext) {
        final colors = dialogContext.rbColors;
        final text = dialogContext.rbText;
        final space = dialogContext.rbSpace;
        return AlertDialog(
          backgroundColor: colors.card,
          elevation: 0,
          shape: const RoundedRectangleBorder(borderRadius: RbRadius.panel),
          insetPadding: EdgeInsets.all(space.xl),
          contentPadding: EdgeInsets.all(space.lg),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Semantics(
                header: true,
                child: Text(AppTexts.signOutTitle, style: text.h3),
              ),
              SizedBox(height: space.sm),
              Text(
                unsynced ? AppTexts.signOutUnsyncedBody : AppTexts.signOutBody,
                style: text.small.copyWith(color: colors.textSecondary),
              ),
              SizedBox(height: space.lg),
              SizedBox(
                width: double.infinity,
                child: TapShrink(
                  child: FilledButton(
                    key: const Key('signout_cancel'),
                    autofocus: true,
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                    child: const Text(AppTexts.cancel),
                  ),
                ),
              ),
              SizedBox(height: space.sm),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  key: const Key('signout_confirm'),
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: const Text(AppTexts.signOutAction),
                ),
              ),
            ],
          ),
        );
      },
    );
    return result ?? false;
  }
}
