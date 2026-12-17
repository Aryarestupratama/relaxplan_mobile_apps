import 'dart:async';

import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/settings/state/settings_choices.dart';
import 'package:relaxplan/features/settings/ui/bedtime_picker.dart';
import 'package:relaxplan/shared/widgets/date_time_pill.dart';
import 'package:relaxplan/shared/widgets/stepper_row.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Jam tidur dan target tidur (FR-P025): satu pil jam dan satu stepper
/// setengah jam, dipakai Pengaturan tidur (SCR-P31). Penyiapan (SCR-P07)
/// memakai baris jam tidur sendiri sesuai mockup. Hanya tampilan: perubahan diteruskan lewat callback dan
/// disimpan oleh pemanggil (RULE-P022).
class SleepTimingCard extends StatelessWidget {
  const SleepTimingCard({
    required this.bedtime,
    required this.targetMinutes,
    required this.onBedtimeChanged,
    required this.onTargetChanged,
    this.wakeTime,
    this.onWeekendTap,
    super.key,
  });

  /// `HH:mm` mengambang.
  final String bedtime;
  final int targetMinutes;

  /// Perkiraan jam bangun `HH:mm` (jam tidur + target); null menyembunyikan baris.
  final String? wakeTime;
  final ValueChanged<String> onBedtimeChanged;
  final ValueChanged<int> onTargetChanged;

  /// Baris "Atur akhir pekan" (mockup 38); null menyembunyikannya. Jadwal
  /// akhir pekan belum ada fiturnya (OQ-P96).
  final VoidCallback? onWeekendTap;

  Future<void> _pickBedtime(BuildContext context) async {
    final String? chosen = await BedtimePicker.pick(context, bedtime);
    if (chosen != null) {
      onBedtimeChanged(chosen);
    }
  }

  /// Menggeser target satu langkah; tidak memanggil [onTargetChanged] bila
  /// sudah di batas sehingga tidak ada tulisan yang sia-sia.
  void _step(int delta) {
    final int next = SettingsChoices.stepped(
      targetMinutes,
      delta,
      min: SettingsChoices.sleepTargetMin,
      max: SettingsChoices.sleepTargetMax,
    );
    if (next != targetMinutes) {
      onTargetChanged(next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = context.rbText;
    final space = context.rbSpace;

    final colors = context.rbColors;
    final String? wake = wakeTime;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(AppTexts.sleepScheduleTitle, style: text.h3),
          ),
          SizedBox(height: space.md),
          Row(
            spacing: space.sm,
            children: <Widget>[
              Expanded(
                child: Text(AppTexts.sleepBedtimeLabel, style: text.body),
              ),
              DateTimePill(
                key: const Key('sleep_bedtime_pill'),
                icon: RbIcons.sleep,
                hint: AppTexts.sleepBedtimeHint,
                value: AppTexts.clockText(bedtime),
                semanticsLabel: AppTexts.sleepBedtimeLabel,
                onTap: () => unawaited(_pickBedtime(context)),
              ),
            ],
          ),
          SizedBox(height: space.md),
          StepperRow(
            keyPrefix: 'sleep_target',
            label: AppTexts.sleepTargetLabel,
            valueText: AppTexts.sleepTargetValue(targetMinutes),
            onDecrease: () => _step(-SettingsChoices.sleepTargetStep),
            onIncrease: () => _step(SettingsChoices.sleepTargetStep),
          ),
          if (wake != null) ...<Widget>[
            SizedBox(height: space.md),
            MergeSemantics(
              child: Container(
                padding: EdgeInsets.all(space.md),
                decoration: BoxDecoration(
                  color: colors.surfaceAlt,
                  borderRadius: RbRadius.card,
                ),
                child: Row(
                  spacing: space.sm,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(AppTexts.sleepWakeLabel, style: text.body),
                          Text(
                            AppTexts.sleepWakeHint,
                            style: text.caption.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      AppTexts.clockText(wake),
                      key: const Key('sleep_wake_time'),
                      style: text.body,
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (onWeekendTap != null) ...<Widget>[
            SizedBox(height: space.sm),
            InkWell(
              key: const Key('sleep_weekend_row'),
              onTap: onWeekendTap,
              borderRadius: RbRadius.card,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: RbSize.touchTarget,
                ),
                child: Row(
                  spacing: space.sm,
                  children: <Widget>[
                    Expanded(
                      child: Text(AppTexts.sleepWeekendRow, style: text.body),
                    ),
                    ExcludeSemantics(
                      child: Icon(
                        RbIcons.chevronRight,
                        size: RbSize.iconSmall,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
