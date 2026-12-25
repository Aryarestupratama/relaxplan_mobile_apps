import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/shared/widgets/app_motion.dart';

/// Pilihan di dialog izin simpan yang ditolak (OQ-P152c).
enum SharePermissionChoice { openSettings, shareInstead }

/// Pesan tenang saat izin simpan ke galeri ditolak: buka pengaturan atau
/// bagikan saja. `null` bila ditutup.
Future<SharePermissionChoice?> showSharePermissionDialog(BuildContext context) {
  return showAppDialog<SharePermissionChoice>(
    context: context,
    // Pengurangan gerak: dialog langsung tampil (RULE-P055).
    animationStyle: MediaQuery.disableAnimationsOf(context)
        ? AnimationStyle.noAnimation
        : null,
    builder: (BuildContext dialogContext) {
      final colors = dialogContext.rbColors;
      return AlertDialog(
        key: const Key('share_permission_dialog'),
        backgroundColor: colors.card,
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: RbRadius.panel),
        title: Text(
          AppTexts.sharePermissionTitle,
          style: dialogContext.rbText.h2,
        ),
        content: Text(
          AppTexts.sharePermissionBody,
          style: dialogContext.rbText.small,
        ),
        actions: <Widget>[
          TextButton(
            key: const Key('share_permission_settings'),
            onPressed: () =>
                Navigator.of(dialogContext)
                    .pop(SharePermissionChoice.openSettings),
            child: const Text(AppTexts.sharePermissionSettings),
          ),
          TextButton(
            key: const Key('share_permission_share'),
            autofocus: true,
            onPressed: () =>
                Navigator.of(dialogContext)
                    .pop(SharePermissionChoice.shareInstead),
            child: const Text(AppTexts.sharePermissionShareInstead),
          ),
        ],
      );
    },
  );
}
