import 'dart:async';

import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/settings/state/settings_choices.dart';
import 'package:relaxplan/shared/widgets/date_time_pill.dart';
import 'package:relaxplan/shared/widgets/stepper_row.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Jam tidur dan target tidur (FR-P025): satu pil jam dan satu stepper
/// setengah jam. Dipakai Penyiapan (SCR-P07) dan Pengaturan tidur
/// (SCR-P31). Hanya tampilan: perubahan diteruskan lewat callback dan
/// disimpan oleh pemanggil (RULE-P022).
class SleepTimingCard extends StatelessWidget {
  const SleepTimingCard({
    required this.bedtime,
    required this.targetMinutes,
    required this.onBedtimeChanged,
    required this.onTargetChanged,
    super.key,
  });

  /// `HH:mm` mengambang.
  final String bedtime;
  final int targetMinutes;
  final ValueChanged<String> onBedtimeChanged;
  final ValueChanged<int> onTargetChanged;

  Future<void> _pickBedtime(BuildContext context) async {
    final ({int hour, int minute})? current = FloatingTime.parseTime(bedtime);
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: current == null
          ? const TimeOfDay(hour: 21, minute: 0)
          : TimeOfDay(hour: current.hour, minute: current.minute),
    );
    if (picked == null) {
      return;
    }
    final String chosen = FloatingTime.formatTime(picked.hour, picked.minute);
    if (chosen != bedtime) {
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

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(AppTexts.sleepBedtimeLabel, style: text.body),
          SizedBox(height: space.sm),
          Align(
            alignment: Alignment.centerLeft,
            child: DateTimePill(
              key: const Key('sleep_bedtime_pill'),
              icon: RbIcons.sleep,
              hint: AppTexts.sleepBedtimeHint,
              value: AppTexts.clockText(bedtime),
              semanticsLabel: AppTexts.sleepBedtimeLabel,
              onTap: () => unawaited(_pickBedtime(context)),
            ),
          ),
          SizedBox(height: space.md),
          StepperRow(
            keyPrefix: 'sleep_target',
            label: AppTexts.sleepTargetLabel,
            valueText: AppTexts.sleepTargetValue(targetMinutes),
            onDecrease: () => _step(-SettingsChoices.sleepTargetStep),
            onIncrease: () => _step(SettingsChoices.sleepTargetStep),
          ),
        ],
      ),
    );
  }
}
