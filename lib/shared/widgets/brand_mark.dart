import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Logo dan nama aplikasi (kotak lavender berikon kalender bercentang,
/// lalu nama). Ikonnya dekoratif; pembaca layar hanya membaca nama.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ExcludeSemantics(
          child: Container(
            width: RbSize.brandMark,
            height: RbSize.brandMark,
            decoration: BoxDecoration(
              color: colors.softLavender,
              borderRadius: RbRadius.card,
            ),
            child: Icon(
              RbIcons.brand,
              size: RbSize.iconSmall,
              color: colors.primary,
            ),
          ),
        ),
        SizedBox(width: space.sm),
        Text(AppTexts.appName, style: text.h3),
      ],
    );
  }
}
