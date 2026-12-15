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
                // Mockup 8: judul memuat sisa tugas, lalu "n dari m selesai".
                // Keadaan kosong (0/0) tetap memakai bentuk mockup 7.
                Text(
                  total == 0
                      ? AppTexts.homeProgress(done, total)
                      : AppTexts.homeProgressRemaining(total - done),
                  style: text.h3,
                ),
                if (total > 0) ...<Widget>[
                  SizedBox(height: space.xs),
                  Text(
                    AppTexts.homeProgressDoneOf(done, total),
                    style: text.small,
                  ),
                ],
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
