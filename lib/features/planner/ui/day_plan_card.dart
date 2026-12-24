import 'package:flutter/material.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/planner/data/split_result.dart';
import 'package:relaxplan/features/planner/state/split_conflicts.dart';
import 'package:relaxplan/features/planner/ui/split_labels.dart';
import 'package:relaxplan/features/planner/ui/split_time_field.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/features/tasks/ui/task_reminder_options.dart';
import 'package:relaxplan/shared/widgets/round_step_button.dart';

/// Satu hari pada pratinjau Bagi dengan AI (CMP-P12, mockup 15), tanpa
/// permukaan kartu: berdiri di garis waktu.
///
/// Tertutup: "Sel, 15 Des · 08.00 - 10.00" (tanpa jam: "± 2 jam"), judul,
/// porsi, pengingat, dan baris "Bentrok dengan ..." bila ada; tombol ubah
/// (pensil) di kanan. Hari tenggat memakai chip "Deadline · tanggal" di
/// atas. Terbuka: panel lavender berisi bentrok, deskripsi AI, "Atur ulang"
/// (Mulai dan Selesai), Porsi dengan stepper, "Pindah hari", dan "Hapus
/// hari". Penanda tidak bergantung pada warna saja (RULE-P052).
class DayPlanCard extends StatelessWidget {
  const DayPlanCard({
    required this.index,
    required this.item,
    required this.now,
    required this.expanded,
    required this.onToggle,
    required this.canStepUp,
    required this.canStepDown,
    required this.canRemove,
    required this.onStep,
    required this.onMove,
    required this.onRemove,
    required this.onStart,
    required this.onEnd,
    this.isDeadline = false,
    this.reminderOffsets = const <int>[],
    this.conflict,
    super.key,
  });

  final int index;
  final SplitItem item;

  /// Untuk menentukan perlu tidaknya tahun pada tanggal.
  final DateTime now;
  final bool expanded;
  final VoidCallback onToggle;
  final bool canStepUp;
  final bool canStepDown;
  final bool canRemove;

  /// Perubahan porsi dalam titik persen (negatif untuk mengurangi).
  final ValueChanged<int> onStep;
  final VoidCallback onMove;
  final VoidCallback onRemove;

  /// Jam baru `HH:mm` dari kolom Mulai dan Selesai.
  final ValueChanged<String> onStart;
  final ValueChanged<String> onEnd;

  /// Hari ini adalah tanggal tenggat.
  final bool isDeadline;

  /// "Ingatkan saya" dari formulir (menit sebelum), urut kecil ke besar.
  /// Hanya tampil pada bagian berjam.
  final List<int> reminderOffsets;

  /// Tugas yang bertabrakan dengan jam bagian ini, bila ada.
  final SplitConflict? conflict;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String date = TaskLabels.shortFormDate(item.date, now: now);
    final String? start = item.startTime;
    final String? end = item.endTime;
    final bool timed = start != null && end != null;
    final String detail = timed
        ? '${TaskLabels.time(start)} - ${TaskLabels.time(end)}'
        : SplitLabels.approxPrefixed(item.minutes);
    final String meta = isDeadline
        ? detail
        : AppTexts.splitDayWhen(date, detail);
    final SplitConflict? clash = conflict;
    final TextStyle secondary = text.small.copyWith(
      color: colors.textSecondary,
    );

    return Column(
      key: Key('split_day_$index'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (isDeadline) ...<Widget>[
                    _DeadlineChip(label: AppTexts.splitDeadlineChip(date)),
                    SizedBox(height: space.xs),
                  ],
                  Text(
                    meta,
                    key: Key('split_meta_$index'),
                    style: secondary.copyWith(fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: space.xs),
                  Text(
                    item.title,
                    style: text.body.copyWith(fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: space.xs),
                  Wrap(
                    spacing: space.md,
                    runSpacing: space.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(
                        AppTexts.splitPortionValue(item.portionPercent),
                        key: Key('split_percent_$index'),
                        style: secondary,
                      ),
                      if (timed && reminderOffsets.isNotEmpty)
                        Row(
                          key: Key('split_reminder_$index'),
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              RbIcons.bell,
                              size: RbSize.splitRailIcon,
                              color: colors.textSecondary,
                            ),
                            SizedBox(width: space.xs),
                            Flexible(
                              child: Text(
                                reminderOffsets
                                    .map(TaskReminderOptions.label)
                                    .join(', '),
                                style: secondary,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  if (clash != null && !expanded) ...<Widget>[
                    SizedBox(height: space.xs),
                    _ConflictLine(index: index, conflict: clash),
                  ],
                ],
              ),
            ),
            IconButton(
              key: Key('split_edit_$index'),
              tooltip: expanded
                  ? AppTexts.splitCloseDay(date)
                  : AppTexts.splitEditDay(date),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(
                minWidth: RbSize.touchTarget,
                minHeight: RbSize.touchTarget,
              ),
              onPressed: onToggle,
              icon: Icon(
                RbIcons.edit,
                size: RbSize.iconSmall,
                color: colors.primary,
              ),
            ),
          ],
        ),
        if (expanded) ...<Widget>[
          SizedBox(height: space.sm),
          _panel(context, date: date, timed: timed, clash: clash),
        ],
      ],
    );
  }

  Widget _panel(
    BuildContext context, {
    required String date,
    required bool timed,
    required SplitConflict? clash,
  }) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String? start = item.startTime;
    final String? end = item.endTime;

    return Container(
      key: Key('split_panel_$index'),
      width: double.infinity,
      padding: EdgeInsets.all(space.md),
      decoration: BoxDecoration(
        color: colors.tint,
        borderRadius: RbRadius.card,
        border: Border.all(color: colors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (clash != null) ...<Widget>[
            _ConflictLine(index: index, conflict: clash),
            SizedBox(height: space.sm),
          ],
          if (item.description.isNotEmpty) ...<Widget>[
            Text(item.description, style: text.body),
            SizedBox(height: space.sm),
          ],
          if (timed && start != null && end != null) ...<Widget>[
            Text(
              AppTexts.splitAdjust,
              style: text.small.copyWith(fontWeight: FontWeight.w700),
            ),
            SizedBox(height: space.xs),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: SplitTimeField(
                    key: Key('split_start_$index'),
                    label: AppTexts.splitStartLabel,
                    value: start,
                    onChanged: onStart,
                  ),
                ),
                SizedBox(width: space.md),
                Expanded(
                  child: SplitTimeField(
                    key: Key('split_end_$index'),
                    label: AppTexts.splitEndLabel,
                    value: end,
                    onChanged: onEnd,
                  ),
                ),
              ],
            ),
            SizedBox(height: space.sm),
          ],
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: space.xs,
            children: <Widget>[
              Text(
                AppTexts.splitPortionLabel,
                style: text.small.copyWith(fontWeight: FontWeight.w700),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  RoundStepButton(
                    buttonKey: Key('split_step_down_$index'),
                    tooltip: AppTexts.splitStepDown(date),
                    icon: RbIcons.minus,
                    onPressed: canStepDown
                        ? () => onStep(-AppConstants.splitPortionStep)
                        : null,
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: RbSize.touchTarget,
                    ),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        AppTexts.splitPortionValue(item.portionPercent),
                        key: Key('split_portion_$index'),
                        textAlign: TextAlign.center,
                        style: text.h3,
                      ),
                    ),
                  ),
                  RoundStepButton(
                    buttonKey: Key('split_step_up_$index'),
                    tooltip: AppTexts.splitStepUp(date),
                    icon: RbIcons.add,
                    onPressed: canStepUp
                        ? () => onStep(AppConstants.splitPortionStep)
                        : null,
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: space.sm),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: Key('split_move_$index'),
              style: TextButton.styleFrom(
                foregroundColor: colors.primary,
                minimumSize: const Size(RbSize.touchTarget, RbSize.touchTarget),
                padding: EdgeInsets.zero,
              ),
              onPressed: onMove,
              icon: const Icon(RbIcons.calendar),
              label: const Text(AppTexts.splitMoveDay),
            ),
          ),
          if (canRemove)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: Key('split_remove_$index'),
                onPressed: onRemove,
                icon: const Icon(RbIcons.delete),
                label: const Text(AppTexts.splitRemoveDay),
              ),
            ),
        ],
      ),
    );
  }
}

/// Penanda hari tenggat: chip merah `previewAlert` berikon bendera dan teks.
class _DeadlineChip extends StatelessWidget {
  const _DeadlineChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: space.sm,
        vertical: space.xs / 2,
      ),
      decoration: BoxDecoration(
        color: colors.previewAlert,
        borderRadius: RbRadius.pill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            RbIcons.flag,
            size: RbSize.splitRailIcon,
            color: colors.onPrimary,
          ),
          SizedBox(width: space.xs),
          Flexible(
            child: Text(
              label,
              style: text.small.copyWith(
                color: colors.onPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Bentrok dengan Rapat Himpunan 16.00": ikon jam dan teks merah.
class _ConflictLine extends StatelessWidget {
  const _ConflictLine({required this.index, required this.conflict});

  final int index;
  final SplitConflict conflict;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String? at = conflict.startTime;

    return Row(
      key: Key('split_conflict_$index'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(
          RbIcons.clock,
          size: RbSize.splitRailIcon,
          color: colors.previewAlert,
        ),
        SizedBox(width: space.xs),
        Expanded(
          child: Text(
            AppTexts.splitConflictWith(
              conflict.title,
              at == null ? null : TaskLabels.time(at),
            ),
            style: text.small.copyWith(
              color: colors.previewAlert,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
