import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';

/// [showDialog] dengan isi yang membesar halus saat muncul (pudarnya sudah
/// bawaan). Tanpa gerak bila pengguna meminta pengurangan gerak.
Future<T?> showAppDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  AnimationStyle? animationStyle,
  Color? barrierColor,
}) => showDialog<T>(
  context: context,
  barrierColor: barrierColor,
  animationStyle: RbMotion.reduced(context)
      ? AnimationStyle.noAnimation
      : animationStyle,
  builder: (BuildContext dialogContext) {
    final Animation<double>? route = ModalRoute.of(dialogContext)?.animation;
    final Widget dialog = builder(dialogContext);
    if (route == null) {
      return dialog;
    }
    return ScaleTransition(
      scale: Tween<double>(
        begin: 0.92,
        end: 1,
      ).animate(CurvedAnimation(parent: route, curve: RbMotion.appear)),
      child: dialog,
    );
  },
);

/// Gerak menu titik tiga: singkat, mengembang dari tombolnya.
AnimationStyle appMenuMotion(BuildContext context) => RbMotion.reduced(context)
    ? AnimationStyle.noAnimation
    : const AnimationStyle(
        duration: Duration(milliseconds: 200),
        reverseDuration: RbMotion.feedback,
        curve: RbMotion.appear,
      );
