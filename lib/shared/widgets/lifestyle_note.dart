import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Catatan "saran gaya hidup, bukan layanan medis" (FR-P050, RULE-P046).
/// Wajib dipakai setiap layar yang menyentuh tidur dan istirahat.
class LifestyleNote extends StatelessWidget {
  const LifestyleNote({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    return Container(
      padding: EdgeInsets.all(space.cardPadding),
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        borderRadius: RbRadius.card,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(RbIcons.info, size: RbSize.iconSmall, color: colors.primary),
          SizedBox(width: space.md),
          Expanded(
            child: Text(AppTexts.lifestyleNote, style: context.rbText.small),
          ),
        ],
      ),
    );
  }
}
