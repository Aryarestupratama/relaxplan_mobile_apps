import 'package:flutter/material.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/planner/ui/split_labels.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';

/// Ringkasan di atas pratinjau (mockup 15): satu banner "Tersisa n hari ·
/// rata-rata X per hari" dengan penanda "Padat" bila rata-rata per hari
/// mencapai [AppConstants.splitDenseMinutes] (`[Assumption]`, OQ-P98a).
///
/// Chip "Saran AI" tetap tampil di atas banner bila judul bagian memang
/// dari AI ([aiText], RULE-P081); bila tidak, ada catatan teks cadangan.
class SplitSummaryPanel extends StatelessWidget {
  const SplitSummaryPanel({
    required this.days,
    required this.perDayMinutes,
    required this.aiText,
    super.key,
  });

  /// Jumlah hari yang berisi bagian (`[Assumption]`: "Tersisa" = hari belajar).
  final int days;
  final int perDayMinutes;
  final bool aiText;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final bool dense = perDayMinutes >= AppConstants.splitDenseMinutes;
    final Color ink = dense ? colors.danger : colors.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (aiText) ...<Widget>[
          AppChip(
            label: AppTexts.splitAiLabel,
            icon: RbIcons.ai,
            background: colors.softLavender,
          ),
          SizedBox(height: space.sm),
        ],
        Container(
          key: const Key('split_summary'),
          padding: EdgeInsets.all(space.md),
          decoration: BoxDecoration(
            color: dense
                ? colors.danger.withValues(alpha: 0.08)
                : colors.softLavender,
            borderRadius: RbRadius.card,
            border: Border.all(
              color: dense
                  ? colors.danger.withValues(alpha: 0.3)
                  : colors.softLavender,
              width: RbSize.borderWidth,
            ),
          ),
          child: Row(
            children: <Widget>[
              Icon(RbIcons.clock, size: RbSize.iconSmall, color: ink),
              SizedBox(width: space.sm),
              Expanded(
                child: Text(
                  AppTexts.splitPreviewMeta(
                    days,
                    SplitLabels.approx(perDayMinutes),
                  ),
                  key: const Key('split_summary_meta'),
                  style: text.small.copyWith(
                    color: ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (dense) ...<Widget>[
                SizedBox(width: space.sm),
                AppChip(
                  label: AppTexts.splitDense,
                  background: colors.card,
                  foreground: colors.danger,
                  dense: true,
                ),
              ],
            ],
          ),
        ),
        if (!aiText) ...<Widget>[
          SizedBox(height: space.sm),
          Text(AppTexts.splitFallbackNote, style: text.small),
        ],
      ],
    );
  }
}
