import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/planner/state/split_minutes_suggestion.dart';
import 'package:relaxplan/features/planner/ui/split_labels.dart';

/// Keterangan di bawah "Waktu per hari" bila tugas punya estimasi (FR-P012a):
/// "Disarankan dari estimasi", atau "Kamu ubah sendiri" dengan "Kembalikan ke
/// saran"; lalu baris "cukup" atau satu baris peringatan dengan "Pakai ...".
/// Seluruhnya dihitung di perangkat dan tidak pernah memblokir.
class SplitEstimateHint extends StatelessWidget {
  const SplitEstimateHint({
    required this.status,
    required this.minutes,
    required this.onUseSuggested,
    super.key,
  });

  final SplitEstimateStatus status;

  /// Waktu per hari saat ini.
  final int minutes;
  final VoidCallback onUseSuggested;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final int? suggested = status.suggestedMinutes;
    final int? plan = status.planMinutes;
    final TextStyle muted = text.small.copyWith(color: colors.textMuted);
    final ButtonStyle link = TextButton.styleFrom(
      foregroundColor: colors.primary,
      textStyle: text.small.copyWith(fontWeight: FontWeight.w700),
      minimumSize: const Size(RbSize.touchTarget, RbSize.touchTarget),
      padding: EdgeInsets.zero,
      alignment: AlignmentDirectional.centerStart,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (status.edited)
          Wrap(
            key: const Key('split_estimate_edited'),
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: space.sm,
            children: <Widget>[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  ExcludeSemantics(
                    child: Icon(
                      RbIcons.edit,
                      size: RbSize.iconStatus,
                      color: colors.textMuted,
                    ),
                  ),
                  SizedBox(width: space.xs),
                  Flexible(
                    child: Text(AppTexts.splitMinutesEdited, style: muted),
                  ),
                ],
              ),
              if (suggested != null)
                TextButton(
                  key: const Key('split_estimate_restore'),
                  style: link,
                  onPressed: onUseSuggested,
                  child: const Text(AppTexts.splitMinutesRestore),
                ),
            ],
          )
        else if (suggested != null)
          _StatusLine(
            key: const Key('split_estimate_suggested'),
            icon: RbIcons.info,
            iconColor: colors.textMuted,
            message: AppTexts.splitEstimateSuggested,
            style: muted,
          ),
        if (status.enough && plan != null)
          Semantics(
            liveRegion: true,
            container: true,
            child: _StatusLine(
              key: const Key('split_plan_enough'),
              icon: RbIcons.check,
              iconColor: colors.success,
              message: AppTexts.splitPlanEnough(plan),
              style: muted,
            ),
          ),
        if (status.short && plan != null)
          Semantics(
            key: const Key('split_shortfall'),
            liveRegion: true,
            container: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _StatusLine(
                  icon: RbIcons.clock,
                  iconColor: colors.warning,
                  message: AppTexts.splitShortfallTitle(
                    plan,
                    status.estimateMinutes,
                  ),
                  style: text.small.copyWith(
                    color: colors.warning,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                ),
                if (suggested != null && suggested != minutes)
                  TextButton(
                    key: const Key('split_shortfall_use'),
                    style: link,
                    onPressed: onUseSuggested,
                    child: Text(
                      AppTexts.splitShortfallUse(SplitLabels.perDay(suggested)),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Ikon 16dp dan teks dalam satu baris; makna tidak bergantung pada warna.
class _StatusLine extends StatelessWidget {
  const _StatusLine({
    required this.icon,
    required this.iconColor,
    required this.message,
    required this.style,
    this.maxLines,
    super.key,
  });

  final IconData icon;
  final Color iconColor;
  final String message;
  final TextStyle style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;

    return Padding(
      padding: EdgeInsets.only(top: space.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ExcludeSemantics(
            child: Icon(icon, size: RbSize.iconStatus, color: iconColor),
          ),
          SizedBox(width: space.xs),
          Expanded(
            child: Text(
              message,
              maxLines: maxLines,
              overflow: maxLines == null ? null : TextOverflow.ellipsis,
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}
