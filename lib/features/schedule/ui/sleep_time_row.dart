import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Blok "Waktu tidur" pada timeline (CMP-P20, mockup 18).
class SleepTimeRow extends StatelessWidget {
  const SleepTimeRow({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    return Container(
      key: const Key('sleep_time_row'),
      constraints: const BoxConstraints(minHeight: RbSize.sleepBlockHeight),
      padding: EdgeInsets.symmetric(horizontal: space.md, vertical: space.sm),
      decoration: BoxDecoration(
        color: colors.tint,
        borderRadius: RbRadius.card,
      ),
      alignment: Alignment.topLeft,
      child: Row(
        children: <Widget>[
          Icon(RbIcons.sleep, size: RbSize.iconSmall, color: colors.primary),
          SizedBox(width: space.sm),
          Expanded(
            child: Text(AppTexts.scheduleSleepRow, style: context.rbText.small),
          ),
        ],
      ),
    );
  }
}
