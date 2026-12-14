import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/features/home/state/today_model.dart';
import 'package:relaxplan/features/home/ui/home_labels.dart';
import 'package:relaxplan/shared/widgets/progress_ring.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Kartu progres harian: "n/m tugas hari ini", satu kalimat hangat, dan
/// cincin di sisi kanan (FR-P007, mockup B). Hanya ditampilkan bila ada
/// tugas bertenggat hari ini.
class ProgressCard extends StatelessWidget {
  const ProgressCard({super.key, required this.model});

  final TodayModel model;

  @override
  Widget build(BuildContext context) {
    final text = context.rbText;
    final space = context.rbSpace;
    final int done = model.dueTodayDone;
    final int total = model.dueTodayTotal;

    return SurfaceCard(
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(AppTexts.homeProgress(done, total), style: text.h3),
                SizedBox(height: space.xs),
                Text(
                  HomeLabels.affirmation(done: done, total: total),
                  style: text.small,
                ),
              ],
            ),
          ),
          SizedBox(width: space.lg),
          ProgressRing(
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
    );
  }
}
