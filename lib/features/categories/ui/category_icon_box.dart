import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Kotak pastel berisi ikon kategori (mockup 40 dan 41).
class CategoryIconBox extends StatelessWidget {
  const CategoryIconBox({
    super.key,
    required this.colorKey,
    required this.iconKey,
    this.tinted = false,
  });

  final String colorKey;
  final String iconKey;

  /// Ikon mengikuti warna kategori (daftar mockup 40).
  final bool tinted;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    return Container(
      width: RbSize.settingsIconBox,
      height: RbSize.settingsIconBox,
      decoration: BoxDecoration(
        color: colors.categoryBackground(colorKey),
        borderRadius: RbRadius.input,
      ),
      child: Icon(
        RbIcons.category(iconKey),
        size: RbSize.iconSmall,
        color: tinted ? colors.categoryDot(colorKey) : colors.primary,
      ),
    );
  }
}
