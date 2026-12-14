import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';

/// Panel lavender di dasar layar siap mulai (mockup 17): jeda hanya
/// mengingatkan, tidak memaksa. Informasi saja, tanpa aksi.
class FocusJedaHint extends StatelessWidget {
  const FocusJedaHint({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    return Container(
      key: const Key('focus_jeda_hint'),
      padding: EdgeInsets.all(space.md),
      decoration: BoxDecoration(
        color: colors.softLavender,
        borderRadius: RbRadius.card,
      ),
      child: Row(
        children: <Widget>[
          Icon(RbIcons.ai, color: colors.primary),
          SizedBox(width: space.sm),
          Expanded(
            child: Text(AppTexts.focusJedaHint, style: context.rbText.small),
          ),
        ],
      ),
    );
  }
}
