import 'package:flutter/material.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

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
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (aiText) ...<Widget>[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppChip(
              label: AppTexts.splitAiLabel,
              icon: RbIcons.ai,
              background: colors.soft,
            ),
          ),
          SizedBox(height: space.sm),
        ],
        Container(
          key: const Key('split_summary'),
          padding: EdgeInsets.all(space.md),
          decoration: BoxDecoration(
            color: colors.soft,
            borderRadius: RbRadius.card,
          ),
          child: Row(
            children: <Widget>[
              Icon(
                RbIcons.clock,
                size: RbSize.iconSmall,
                color: colors.primary,
              ),
              SizedBox(width: space.sm),
              Expanded(
                child: Text(
                  AppTexts.splitPreviewMeta(days, '$perDayMinutes menit'),
                  key: const Key('split_summary_meta'),
                  style: text.small.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              // Status hanya ditampilkan bila perlu diwaspadai.
              if (dense) ...<Widget>[
                SizedBox(width: space.sm),
                AppChip(
                  key: const Key('split_status'),
                  label: status,
                  background: colors.card,
                  foreground: colors.warning,
                  dense: true,
                ),
              ],
            ],
          ),
        ),
        if (shortfall != null) ...<Widget>[
          SizedBox(height: space.sm),
          Semantics(
            key: const Key('split_preview_shortfall'),
            container: true,
            liveRegion: true,
            child: Container(
              padding: EdgeInsets.all(space.md),
              decoration: BoxDecoration(
                color: colors.softPeach,
                borderRadius: RbRadius.card,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    RbIcons.info,
                    size: RbSize.iconSmall,
                    color: colors.primary,
                  ),
                  SizedBox(width: space.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          AppTexts.splitShortfallTitle(
                            planMinutes,
                            planMinutes + shortfall,
                          ),
                          style: text.small.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(AppTexts.splitShortfallHint, style: text.small),
                        SizedBox(height: space.sm),
                        TapShrink(
                          child: FilledButton(
                            key: const Key('split_preview_add_time'),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, RbSize.touchTarget),
                              shape: const StadiumBorder(),
                            ),
                            onPressed: onAddTime,
                            child: const Text(AppTexts.splitShortfallAddTime),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        if (!aiText) ...<Widget>[
          SizedBox(height: space.sm),
          Text(AppTexts.splitFallbackNote, style: text.small),
        ],
      ],
    );
  }
}
