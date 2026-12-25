import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/shared/widgets/app_motion.dart';

/// Cakupan ubah atau hapus acara berulang ("hanya yang ini" ditunda, TL-P45).
enum SeriesScope { following, all }

/// Null bila dibatalkan. [allowAll] salah bila tanggal dipindah.
Future<SeriesScope?> showSeriesScopeDialog(
  BuildContext context, {
  required String title,
  required String message,
  bool allowAll = true,
  bool destructive = false,
}) {
  return showAppDialog<SeriesScope>(
    context: context,
    animationStyle: MediaQuery.disableAnimationsOf(context)
        ? AnimationStyle.noAnimation
        : null,
    builder: (BuildContext dialogContext) {
      final colors = dialogContext.rbColors;
      final ButtonStyle? style = destructive
          ? TextButton.styleFrom(foregroundColor: colors.danger)
          : null;
      Widget option(SeriesScope scope, String label) => TextButton(
        key: Key('series_scope_${scope.name}'),
        style: style,
        onPressed: () => Navigator.of(dialogContext).pop(scope),
        child: Text(label),
      );
      return AlertDialog(
        backgroundColor: colors.card,
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: RbRadius.panel),
        title: Text(title, style: dialogContext.rbText.h2),
        content: Text(message, style: dialogContext.rbText.small),
        actions: <Widget>[
          TextButton(
            autofocus: true,
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(AppTexts.cancel),
          ),
          option(SeriesScope.following, AppTexts.seriesFollowing),
          if (allowAll) option(SeriesScope.all, AppTexts.seriesAll),
        ],
      );
    },
  );
}
