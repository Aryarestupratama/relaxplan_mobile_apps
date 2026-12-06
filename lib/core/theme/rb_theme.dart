import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_colors.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/core/theme/rb_space.dart';
import 'package:relaxplan/core/theme/rb_text.dart';

/// Tema aplikasi. Hanya tema terang.
abstract final class RbTheme {
  static ThemeData light() {
    const RbColors c = RbColors.light;
    final RbText t = RbText.fromColors(c);
    const RbSpace s = RbSpace.standard;

    final ColorScheme scheme = ColorScheme.light(
      primary: c.primary,
      onPrimary: c.onPrimary,
      secondary: c.softLavender,
      onSecondary: c.primary,
      error: c.danger,
      onError: c.onPrimary,
      surface: c.card,
      onSurface: c.primary,
      outline: c.inputBorder,
      outlineVariant: c.border,
    );

    const WidgetStateProperty<Size?> minSize = WidgetStatePropertyAll<Size?>(
      Size(RbSize.touchTarget, RbSize.touchTarget),
    );
    const WidgetStateProperty<OutlinedBorder?> pill =
        WidgetStatePropertyAll<OutlinedBorder?>(StadiumBorder());
    final WidgetStateProperty<EdgeInsetsGeometry?> padding =
        WidgetStatePropertyAll<EdgeInsetsGeometry?>(
          EdgeInsets.symmetric(horizontal: s.xl),
        );
    final WidgetStateProperty<TextStyle?> buttonText =
        WidgetStatePropertyAll<TextStyle?>(t.button);

    final ButtonStyle filled = ButtonStyle(
      minimumSize: minSize,
      shape: pill,
      padding: padding,
      textStyle: buttonText,
      backgroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.disabled)) {
          return c.surfaceAlt;
        }
        if (states.contains(WidgetState.pressed)) {
          return c.navHover;
        }
        return c.primary;
      }),
      foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
        return states.contains(WidgetState.disabled)
            ? c.textMuted
            : c.onPrimary;
      }),
    );

    final ButtonStyle outlined = ButtonStyle(
      minimumSize: minSize,
      shape: pill,
      padding: padding,
      textStyle: buttonText,
      foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
        return states.contains(WidgetState.disabled) ? c.textMuted : c.primary;
      }),
      side: WidgetStateProperty.resolveWith<BorderSide?>((states) {
        return BorderSide(
          color: states.contains(WidgetState.disabled) ? c.border : c.primary,
          width: 1.5,
        );
      }),
    );

    final ButtonStyle text = ButtonStyle(
      minimumSize: minSize,
      shape: pill,
      textStyle: buttonText,
      foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
        return states.contains(WidgetState.disabled) ? c.textMuted : c.primary;
      }),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.pageBg,
      fontFamily: RbText.fontFamily,
      // Pemetaan peran ke TextTheme Material dicatat di Design bagian 2.
      textTheme: TextTheme(
        headlineMedium: t.h1,
        titleLarge: t.h2,
        titleMedium: t.h3,
        bodyLarge: t.body,
        bodyMedium: t.small,
        bodySmall: t.caption,
        labelLarge: t.button,
      ),
      filledButtonTheme: FilledButtonThemeData(style: filled),
      outlinedButtonTheme: OutlinedButtonThemeData(style: outlined),
      textButtonTheme: TextButtonThemeData(style: text),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.primary,
        contentTextStyle: t.body.copyWith(color: c.onPrimary),
        actionTextColor: c.softLavender,
        shape: const RoundedRectangleBorder(borderRadius: RbRadius.card),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.pageBg,
        foregroundColor: c.primary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: t.h2,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.card,
        modalBackgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: c.border,
        dragHandleSize: const Size(
          RbSize.dragHandleWidth,
          RbSize.dragHandleHeight,
        ),
        shape: const RoundedRectangleBorder(borderRadius: RbRadius.sheet),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: c.primary,
        foregroundColor: c.onPrimary,
        extendedTextStyle: t.button,
        shape: const StadiumBorder(),
      ),
      // Satu tema; ThemeExtension<dynamic> dipaksa oleh API Flutter.
      extensions: <ThemeExtension<dynamic>>[c, t, s],
    );
  }
}
