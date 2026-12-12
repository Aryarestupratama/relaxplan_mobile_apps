import 'package:flutter/material.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/features/planner/data/split_result.dart';
import 'package:relaxplan/features/planner/state/split_preview.dart';
import 'package:relaxplan/features/planner/ui/day_plan_card.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';

/// Pratinjau usulan pembagian yang dapat diedit (SCR-P15, FR-P014): ubah
/// porsi, pindah hari, hapus hari. Tugas baru dibuat hanya saat pengguna
/// menekan Terapkan, dan hanya bila total porsi 100% (FR-P015, RULE-P081).
class SplitPreviewView extends StatelessWidget {
  const SplitPreviewView({
    required this.result,
    required this.preview,
    required this.onStep,
    required this.onMove,
    required this.onRemove,
    required this.onEvenOut,
    required this.onEdit,
    required this.onApply,
    this.applying = false,
    this.applyError,
    super.key,
  });

  /// Jawaban server (untuk label "Saran AI" dan hari yang dilewati).
  final SplitResult result;
  final SplitPreview preview;
  final void Function(int index, int delta) onStep;
  final ValueChanged<int> onMove;
  final ValueChanged<int> onRemove;
  final VoidCallback onEvenOut;
  final VoidCallback onEdit;

  /// "Terapkan": hanya aktif bila total 100% dan tidak sedang menerapkan.
  final VoidCallback onApply;
  final bool applying;

  /// Pesan bila Terapkan gagal; pilihan pengguna tetap utuh.
  final String? applyError;

  @override
  Widget build(BuildContext context) {
    final text = context.rbText;
    final space = context.rbSpace;
    final List<SplitItem> items = preview.items;
    final String? error = applyError;

    return ListView(
      padding: EdgeInsets.all(space.screenPadding),
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(AppTexts.splitPreviewTitle, style: text.h2),
        ),
        SizedBox(height: space.xs),
        Text(AppTexts.splitMethodNote, style: text.small),
        SizedBox(height: space.xs),
        Text(
          AppTexts.splitQuotaLeft(result.remainingToday),
          key: const Key('split_quota'),
          style: text.small,
        ),
        SizedBox(height: space.sm),
        if (result.aiText)
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppChip(label: AppTexts.splitAiLabel, icon: RbIcons.ai),
          )
        else
          Text(AppTexts.splitFallbackNote, style: text.body),
        SizedBox(height: space.lg),
        for (int i = 0; i < items.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: space.cardGap),
            child: DayPlanCard(
              index: i,
              item: items[i],
              canStepUp: preview.canStep(i, AppConstants.splitPortionStep),
              canStepDown: preview.canStep(i, -AppConstants.splitPortionStep),
              canRemove: preview.canRemoveDay,
              onStep: (int delta) => onStep(i, delta),
              onMove: () => onMove(i),
              onRemove: () => onRemove(i),
            ),
          ),
        if (result.skippedDates.isNotEmpty)
          Text(
            AppTexts.splitSkippedCount(result.skippedDates.length),
            style: text.small,
          ),
        SizedBox(height: space.md),
        // Status total memakai ikon dan teks, bukan warna saja (RULE-P052).
        Semantics(
          liveRegion: true,
          child: Row(
            key: const Key('split_total'),
            children: <Widget>[
              Icon(preview.isBalanced ? RbIcons.check : RbIcons.info),
              SizedBox(width: space.sm),
              Expanded(
                child: Text(
                  preview.isBalanced
                      ? AppTexts.splitTotalOk
                      : AppTexts.splitTotalOff(
                          preview.totalPercent,
                          preview.difference,
                        ),
                  style: text.body,
                ),
              ),
            ],
          ),
        ),
        if (!preview.isBalanced) ...<Widget>[
          SizedBox(height: space.xs),
          Text(AppTexts.splitTotalHint, style: text.small),
        ],
        if (items.length > 1) ...<Widget>[
          SizedBox(height: space.sm),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              key: const Key('split_even'),
              onPressed: onEvenOut,
              child: const Text(AppTexts.splitEvenOut),
            ),
          ),
        ],
        SizedBox(height: space.lg),
        if (error != null) ...<Widget>[
          ErrorAlert(icon: RbIcons.info, message: error),
          SizedBox(height: space.md),
        ],
        Text(AppTexts.splitApplyHint, style: text.small),
        SizedBox(height: space.md),
        FilledButton(
          key: const Key('split_apply'),
          onPressed: (preview.isBalanced && !applying) ? onApply : null,
          child: const Text(AppTexts.splitApply),
        ),
        SizedBox(height: space.sm),
        OutlinedButton(
          key: const Key('split_edit'),
          onPressed: applying ? null : onEdit,
          child: const Text(AppTexts.splitEditInput),
        ),
      ],
    );
  }
}
