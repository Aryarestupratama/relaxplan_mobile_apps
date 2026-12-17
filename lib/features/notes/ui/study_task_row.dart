import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/features/notes/data/study_tracker.dart';
import 'package:relaxplan/shared/widgets/progress_bar.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Satu kartu "Per tugas" (mockup 35): judul, bilah kemajuan penuh, dan
/// "n catatan · p%" di bawahnya (tanpa persen bila belum bisa dihitung).
class StudyTaskRow extends StatelessWidget {
  const StudyTaskRow({super.key, required this.progress});

  final StudyTaskProgress progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final double? fraction = progress.fraction;
    final int? percent = fraction == null ? null : (fraction * 100).round();
    return Semantics(
      container: true,
      label: AppTexts.trackerTaskSemantics(
        progress.title,
        progress.noteCount,
        percent,
      ),
      excludeSemantics: true,
      child: SurfaceCard(
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                progress.title,
                style: text.body.copyWith(fontWeight: FontWeight.w700),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (fraction != null) ...<Widget>[
                SizedBox(height: space.sm),
                ProgressBar(
                  value: fraction,
                  semanticsLabel: AppTexts.trackerPercent(percent ?? 0),
                ),
              ],
              SizedBox(height: space.sm),
              Text(
                AppTexts.trackerTaskMeta(progress.noteCount, percent),
                style: text.caption.copyWith(color: colors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
