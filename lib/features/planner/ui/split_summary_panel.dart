import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';

/// Panel ringkasan di atas pratinjau (mockup 11): chip "Saran AI", nama
/// tugas, dan satu baris ringkas (hari, bagian, waktu per hari).
///
/// Chip hanya tampil bila judul bagian memang dari AI ([aiText]); bila
/// tidak, panel memuat catatan teks cadangan (RULE-P081).
class SplitSummaryPanel extends StatelessWidget {
  const SplitSummaryPanel({
    required this.title,
    required this.meta,
    required this.aiText,
    super.key,
  });

  final String title;
  final String meta;
  final bool aiText;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Container(
      key: const Key('split_summary'),
      padding: EdgeInsets.all(space.md),
      decoration: BoxDecoration(
        color: colors.softLavender,
        borderRadius: RbRadius.panel,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (aiText)
            AppChip(
              label: AppTexts.splitAiLabel,
              icon: RbIcons.ai,
              background: colors.card,
            ),
          if (aiText) SizedBox(height: space.sm),
          Semantics(header: true, child: Text(title, style: text.h3)),
          SizedBox(height: space.xs),
          Text(
            meta,
            key: const Key('split_summary_meta'),
            style: text.small.copyWith(color: colors.textSecondary),
          ),
          if (!aiText) ...<Widget>[
            SizedBox(height: space.sm),
            Text(AppTexts.splitFallbackNote, style: text.small),
          ],
        ],
      ),
    );
  }
}
