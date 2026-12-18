import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Dialog Keluar dari akun (mockup Dialog Keluar): ikon di lingkaran
/// lavender, "Batal" sebagai aksi utama (fokus awal) dan "Keluar" sebagai
/// tombol bergaris. Keluar bukan aksi merusak, jadi tidak berwarna merah.
/// Mengembalikan true hanya bila pengguna menekan "Keluar".
abstract final class SignOutDialog {
  static Future<bool> show(
    BuildContext context, {
    required bool unsynced,
  }) async {
    final bool? result = await showDialog<bool>(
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
          contentPadding: EdgeInsets.all(space.xl),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colors.softLavender,
                  shape: BoxShape.circle,
                ),
                child: ExcludeSemantics(
                  child: Icon(
                    RbIcons.signOut,
                    size: RbSize.iconSmall,
                    color: colors.primary,
                  ),
                ),
              ),
              SizedBox(height: space.lg),
              Semantics(
                header: true,
                child: Text(AppTexts.signOutTitle, style: text.h2),
              ),
              SizedBox(height: space.sm),
              Text(
                unsynced ? AppTexts.signOutUnsyncedBody : AppTexts.signOutBody,
                style: text.small,
              ),
              SizedBox(height: space.xl),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('signout_cancel'),
                  autofocus: true,
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text(AppTexts.cancel),
                ),
              ),
              SizedBox(height: space.md),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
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
