import 'package:flutter/material.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/notes/data/study_tracker.dart';
import 'package:relaxplan/shared/widgets/progress_bar.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Satu baris "Per tugas" (mockup 24): kotak ikon kategori, judul, jumlah
/// catatan, dan bilah kemajuan dengan persen bila bisa dihitung.
class StudyTaskRow extends StatelessWidget {
  const StudyTaskRow({super.key, required this.progress, this.category});

  final StudyTaskProgress progress;
  final Category? category;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final Category? c = category;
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
        child: Row(
          spacing: space.md,
          children: <Widget>[
            Container(
              width: RbSize.trackerTaskIcon,
              height: RbSize.trackerTaskIcon,
              decoration: BoxDecoration(
                borderRadius: RbRadius.card,
                color: c == null
                    ? colors.surfaceAlt
                    : colors.categoryBackground(c.colorKey),
              ),
              child: Icon(
                c == null ? RbIcons.uncategorized : RbIcons.category(c.iconKey),
                color: colors.primary,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    spacing: space.sm,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          progress.title,
                          style: text.body,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        AppTexts.trackerTaskNotes(progress.noteCount),
                        style: text.caption.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  if (fraction != null) ...<Widget>[
                    SizedBox(height: space.sm),
                    Row(
                      spacing: space.sm,
                      children: <Widget>[
                        Expanded(
                          child: ProgressBar(
                            value: fraction,
                            semanticsLabel: AppTexts.trackerPercent(
                              percent ?? 0,
                            ),
                          ),
                        ),
                        Text(
                          AppTexts.trackerPercent(percent ?? 0),
                          style: text.caption.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
