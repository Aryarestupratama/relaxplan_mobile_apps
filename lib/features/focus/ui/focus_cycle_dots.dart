import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Baris titik sesi dalam satu siklus (mockup 17): titik pertama berupa
/// cincin (sesi yang akan dimulai), sisanya terisi abu, dengan keterangan
/// "n sesi · 1 siklus" di kanan. Penanda saja; teksnya memberi maknanya.
class FocusCycleDots extends StatelessWidget {
  const FocusCycleDots({super.key, required this.sessions});

  /// Jumlah sesi fokus dalam satu siklus.
  final int sessions;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Semantics(
      container: true,
      label: AppTexts.focusDotsSemantics(sessions),
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          for (int i = 0; i < sessions; i++) ...<Widget>[
            Container(
              key: Key('focus_cycle_dot_$i'),
              width: RbSize.focusCycleDot,
              height: RbSize.focusCycleDot,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i == 0 ? colors.card : colors.border,
                border: i == 0
                    ? Border.all(
                        color: colors.primary,
                        width: RbSize.borderWidthSelected,
                      )
                    : null,
              ),
            ),
            SizedBox(width: space.xs),
          ],
          SizedBox(width: space.sm),
          Flexible(
            child: Text(
              AppTexts.focusCycleCaption(sessions),
              style: text.small.copyWith(color: colors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
