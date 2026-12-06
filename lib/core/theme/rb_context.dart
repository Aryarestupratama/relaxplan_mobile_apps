import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_colors.dart';
import 'package:relaxplan/core/theme/rb_space.dart';
import 'package:relaxplan/core/theme/rb_text.dart';

/// Akses token dari widget: `context.rbColors`, `context.rbText`,
/// `context.rbSpace` (RULE-P050).
extension RbThemeContext on BuildContext {
  RbColors get rbColors =>
      Theme.of(this).extension<RbColors>() ?? RbColors.light;

  RbText get rbText =>
      Theme.of(this).extension<RbText>() ?? RbText.fromColors(RbColors.light);

  RbSpace get rbSpace =>
      Theme.of(this).extension<RbSpace>() ?? RbSpace.standard;
}
