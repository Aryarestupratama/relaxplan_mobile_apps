import 'package:flutter/material.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/planner/ui/split_labels.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';

/// Ringkasan di atas pratinjau (mockup 15): satu kartu berisi "Tersisa n
/// hari · rata-rata X per hari" dengan pil status "Longgar", "Padat", atau
/// "Mepet". Bila rencana lebih kecil dari estimasi ([shortfallMinutes]),
/// di bawah garis pemisah tampil peringatan amber dan "Tambah waktu".
/// Peringatan tidak pernah memblokir Terapkan.
///
/// Chip "Saran AI" tetap tampil di atas kartu bila judul bagian memang dari
/// AI ([aiText], RULE-P081); bila tidak, ada catatan teks cadangan.
class SplitSummaryPanel extends StatelessWidget {
  const SplitSummaryPanel({
    required this.days,
    required this.perDayMinutes,
    required this.aiText,
    required this.planMinutes,
    this.shortfallMinutes,
    this.onAddTime,
    super.key,
  });

  /// Jumlah hari yang berisi bagian (`[Assumption]`: "Tersisa" = hari belajar).
  final int days;
  final int perDayMinutes;
  final bool aiText;

  /// Jumlah menit seluruh rencana.
  final int planMinutes;

  /// Kekurangan terhadap estimasi; `null` bila cukup atau tanpa estimasi.
  final int? shortfallMinutes;

  /// "Tambah waktu"; `null` menonaktifkan tombol.
  final VoidCallback? onAddTime;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final bool tight = perDayMinutes >= AppConstants.splitTightMinutes;
    final bool dense = perDayMinutes >= AppConstants.splitDenseMinutes;
    final String status = tight
        ? AppTexts.splitTight
        : dense
        ? AppTexts.splitDense
        : AppTexts.splitRelaxed;
    final int? shortfall = shortfallMinutes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (aiText) ...<Widget>[
          AppChip(
            label: AppTexts.splitAiLabel,
            icon: RbIcons.ai,
            background: colors.soft,
          ),
          SizedBox(height: space.sm),
        ],
        Container(
          key: const Key('split_summary'),
          padding: EdgeInsets.all(space.md),
          decoration: BoxDecoration(
            color: colors.tint,
            borderRadius: RbRadius.card,
            border: Border.all(
              color: colors.hairline,
              width: RbSize.borderWidth,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints box) => Row(
                  children: <Widget>[
                    Icon(
                      RbIcons.clock,
                      size: RbSize.iconSmall,
                      color: colors.primary,
                    ),
                    SizedBox(width: space.sm),
                    Expanded(
                      child: Text(
                        AppTexts.splitPreviewMeta(
                          days,
                          SplitLabels.approx(perDayMinutes),
                        ),
                        key: const Key('split_summary_meta'),
                        style: text.small.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(width: space.sm),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: box.maxWidth * 0.4),
                      child: AppChip(
                        key: const Key('split_status'),
                        label: status,
                        icon: dense ? RbIcons.clock : null,
                        background: colors.card,
                        foreground: dense ? colors.warning : colors.primary,
                        dense: true,
                      ),
                    ),
                  ],
                ),
              ),
              if (shortfall != null) ...<Widget>[
                Divider(height: space.xl, color: colors.hairline),
                Semantics(
                  key: const Key('split_preview_shortfall'),
                  container: true,
                  liveRegion: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          ExcludeSemantics(
                            child: Icon(
                              RbIcons.clock,
                              size: RbSize.iconStatus,
                              color: colors.warning,
                            ),
                          ),
                          SizedBox(width: space.sm),
                          Expanded(
                            child: Text(
                              AppTexts.splitShortfallTitle(
                                planMinutes,
                                planMinutes + shortfall,
                              ),
                              style: text.small.copyWith(
                                color: colors.warning,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: space.xs),
                      Text(AppTexts.splitShortfallHint, style: text.small),
                      TextButton(
                        key: const Key('split_preview_add_time'),
                        style: TextButton.styleFrom(
                          foregroundColor: colors.primary,
                          textStyle: text.small.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          minimumSize: const Size(
                            RbSize.touchTarget,
                            RbSize.touchTarget,
                          ),
                          padding: EdgeInsets.zero,
                          alignment: AlignmentDirectional.centerStart,
                        ),
                        onPressed: onAddTime,
                        child: const Text(AppTexts.splitShortfallAddTime),
                      ),
                    ],
                  ),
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
