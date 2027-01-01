import 'dart:async';

import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/settings/state/settings_choices.dart';
import 'package:relaxplan/features/settings/ui/bedtime_picker.dart';
import 'package:relaxplan/shared/widgets/date_time_pill.dart';
import 'package:relaxplan/shared/widgets/soft_panel.dart';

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

    final Widget divider = Divider(
      height: RbSize.borderWidth,
      thickness: RbSize.borderWidth,
      color: colors.hairline,
    );

    final TextStyle label = text.small.copyWith(
      color: colors.text,
      fontWeight: FontWeight.w600,
    );

    Widget row(Widget child) => Padding(
      padding: EdgeInsets.symmetric(horizontal: space.lg, vertical: space.sm),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
        child: child,
      ),
    );

    Widget step(String suffix, IconData icon, String tooltip, int delta) =>
        IconButton.outlined(
          key: Key('sleep_target_$suffix'),
          tooltip: tooltip,
          style: IconButton.styleFrom(
            side: BorderSide.none,
            backgroundColor: colors.surfaceAlt,
          ),
          constraints: const BoxConstraints(
            minWidth: RbSize.touchTarget,
            minHeight: RbSize.touchTarget,
          ),
          onPressed: () => _step(delta),
          icon: Icon(icon, size: RbSize.iconSmall, color: colors.primary),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            AppTexts.sleepScheduleTitle,
            style: text.caption.copyWith(color: colors.textSecondary),
          ),
        ),
        SizedBox(height: space.sm),
        SoftPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              row(
                Row(
                  spacing: space.sm,
                  children: <Widget>[
                    Expanded(
                      child: Text(AppTexts.sleepBedtimeLabel, style: label),
                    ),
                    DateTimePill(
                      key: const Key('sleep_bedtime_pill'),
                      icon: RbIcons.sleep,
                      showIcon: false,
                      soft: true,
                      hint: AppTexts.sleepBedtimeHint,
                      value: AppTexts.clockText(bedtime),
                      semanticsLabel: AppTexts.sleepBedtimeLabel,
                      onTap: () => unawaited(_pickBedtime(context)),
                    ),
                  ],
                ),
              ),
              divider,
              row(
                Row(
                  spacing: space.sm,
                  children: <Widget>[
                    Expanded(
                      child: Text(AppTexts.sleepTargetLabel, style: label),
                    ),
                    step(
                      'decrease',
                      RbIcons.minus,
                      AppTexts.settingsFocusDecrease(AppTexts.sleepTargetLabel),
                      -SettingsChoices.sleepTargetStep,
                    ),
                    Text(
                      AppTexts.sleepTargetValue(targetMinutes),
                      key: const Key('sleep_target_value'),
                      style: label,
                    ),
                    step(
                      'increase',
                      RbIcons.add,
                      AppTexts.settingsFocusIncrease(AppTexts.sleepTargetLabel),
                      SettingsChoices.sleepTargetStep,
                    ),
                  ],
                ),
              ),
              divider,
              if (wake != null) ...<Widget>[
                MergeSemantics(
                  child: row(
                    Row(
                      spacing: space.sm,
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(AppTexts.sleepWakeLabel, style: label),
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
                          style: label,
                        ),
                      ],
                    ),
                  ),
                ),
                divider,
              ],
              if (onWeekendTap != null)
                InkWell(
                  key: const Key('sleep_weekend_row'),
                  onTap: onWeekendTap,
                  child: row(
                    Row(
                      spacing: space.sm,
                      children: <Widget>[
                        Expanded(
                          child: Text(AppTexts.sleepWeekendRow, style: label),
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
          ),
        ),
      ],
    );
  }
}
