import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/features/notes/data/study_tracker.dart';
import 'package:relaxplan/shared/widgets/progress_bar.dart';

/// Satu baris "Per tugas" (mockup 35): judul, bilah kemajuan dengan persen di
/// kanan, dan jumlah catatan. Tanpa bilah bila kemajuan belum bisa dihitung.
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
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: space.lg, vertical: space.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              progress.title,
              style: text.small.copyWith(
                color: colors.text,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (fraction != null) ...<Widget>[
              SizedBox(height: space.sm),
              Row(
                spacing: space.sm,
                children: <Widget>[
                  Expanded(
                    child: ProgressBar(
                      value: fraction,
                      trackColor: colors.soft,
                      semanticsLabel: AppTexts.trackerPercent(percent ?? 0),
                    ),
                  ),
                  Text(
                    AppTexts.trackerPercent(percent ?? 0),
                    style: text.caption.copyWith(
                      color: colors.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
            SizedBox(height: space.sm),
            Text(
              AppTexts.trackerTaskNotes(progress.noteCount),
              style: text.caption.copyWith(color: colors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
