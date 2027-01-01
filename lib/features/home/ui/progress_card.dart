import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/home/state/today_model.dart';
import 'package:relaxplan/shared/widgets/progress_ring.dart';

/// Kartu "Hari ini" (FR-P007, mockup 8 dan 9): "n dari m" tugas selesai,
/// cincin, lalu satu baris keterangan (tugas berikutnya atau kalimat
/// penyemangat).
class ProgressCard extends StatelessWidget {
  const ProgressCard({super.key, required this.model, required this.footer});

  final TodayModel model;
  final String footer;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final int done = model.dueTodayDone;
    final int total = model.dueTodayTotal;

    final bool allDone = total > 0 && done >= total;

    return AnimatedContainer(
      duration: RbMotion.resolve(context, RbMotion.slow),
      curve: RbMotion.appear,
      padding: EdgeInsets.all(space.cardPadding),
      decoration: BoxDecoration(
        color: allDone ? colors.softMint : colors.softLavender,
        borderRadius: RbRadius.bubble,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(AppTexts.today, style: text.small),
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(end: done.toDouble()),
                      duration: RbMotion.resolve(context, RbMotion.slow),
                      curve: RbMotion.appear,
                      builder: (BuildContext context, double v, Widget? _) =>
                          Text(
                            AppTexts.homeProgressCount(v.round(), total),
                            style: text.h1,
                          ),
                    ),
                    Text(
                      allDone
                          ? AppTexts.homeAllDone
                          : AppTexts.homeProgressCaption,
                      style: text.small,
                    ),
                  ],
                ),
              ),
              SizedBox(width: space.lg),
              ProgressRing(
                trackColor: colors.card,
                value: model.fraction,
                percent: model.percent,
                semanticsLabel: AppTexts.homeProgressSemantics(
                  done,
                  total,
                  model.percent,
                ),
              ),
            ],
          ),
          SizedBox(height: space.md),
          Container(
            padding: EdgeInsets.all(space.md),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: RbRadius.card,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (total > 0) ...<Widget>[
                  Icon(
                    RbIcons.clock,
                    size: RbSize.iconSmall,
                    color: colors.primary,
                  ),
                  SizedBox(width: space.sm),
                ],
                Expanded(child: Text(footer, style: text.small)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
