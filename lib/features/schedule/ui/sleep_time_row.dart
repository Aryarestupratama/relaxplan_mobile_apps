import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Penanda "Waktu tidur" pada timeline (CMP-P20, mockup 13). [trailing]
/// dipakai untuk tombol "Hari ini".
class SleepTimeRow extends StatelessWidget {
  const SleepTimeRow({super.key, this.trailing});

  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final Widget? end = trailing;

    return Container(
      key: const Key('sleep_time_row'),
      constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
      padding: EdgeInsets.symmetric(horizontal: space.md, vertical: space.sm),
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        borderRadius: RbRadius.card,
      ),
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: space.sm,
          runSpacing: space.sm,
          children: <Widget>[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  RbIcons.sleep,
                  size: RbSize.iconSmall,
                  color: colors.primary,
                ),
                SizedBox(width: space.sm),
                Flexible(
                  child: Text(
                    AppTexts.scheduleSleepRow,
                    style: context.rbText.small,
                  ),
                ),
              ],
            ),
            ?end,
          ],
        ),
      ),
    );
  }
}
