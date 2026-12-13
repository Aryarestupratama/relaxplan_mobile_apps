import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/features/settings/state/pomodoro_values.dart';
import 'package:relaxplan/features/settings/state/settings_choices.dart';
import 'package:relaxplan/shared/widgets/app_bottom_sheet.dart';
import 'package:relaxplan/shared/widgets/lifestyle_note.dart';
import 'package:relaxplan/shared/widgets/stepper_row.dart';

/// Sheet "Fokus dan jeda" (FR-P023: dapat diatur): empat nilai dengan
/// tombol kurang dan tambah. Hasilnya dikembalikan lewat `Navigator.pop`
/// hanya bila "Simpan" diketuk; menutup tanpa menyimpan mengembalikan `null`.
abstract final class PomodoroSheet {
  static Future<PomodoroValues?> show(
    BuildContext context, {
    required PomodoroValues current,
  }) {
    return AppBottomSheet.show<PomodoroValues>(
      context,
      title: AppTexts.settingsFocusSheetTitle,
      builder: (sheetContext) => _PomodoroBody(current: current),
    );
  }
}

class _PomodoroBody extends StatefulWidget {
  const _PomodoroBody({required this.current});

  final PomodoroValues current;

  @override
  State<_PomodoroBody> createState() => _PomodoroBodyState();
}

class _PomodoroBodyState extends State<_PomodoroBody> {
  late int _focus = widget.current.focusMinutes;
  late int _short = widget.current.shortBreakMinutes;
  late int _long = widget.current.longBreakMinutes;
  late int _cycles = widget.current.cycles;

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    final text = context.rbText;
    final colors = context.rbColors;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        space.screenPadding,
        0,
        space.screenPadding,
        space.screenPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            AppTexts.settingsFocusHint,
            style: text.small.copyWith(color: colors.textSecondary),
          ),
          SizedBox(height: space.sm),
          StepperRow(
            keyPrefix: 'pomodoro_focus',
            label: AppTexts.settingsFocusLabelFocus,
            valueText: AppTexts.focusMinutes(_focus),
            onDecrease: () => setState(
              () => _focus = SettingsChoices.stepped(
                _focus,
                -SettingsChoices.focusStep,
                min: SettingsChoices.focusMin,
                max: SettingsChoices.focusMax,
              ),
            ),
            onIncrease: () => setState(
              () => _focus = SettingsChoices.stepped(
                _focus,
                SettingsChoices.focusStep,
                min: SettingsChoices.focusMin,
                max: SettingsChoices.focusMax,
              ),
            ),
          ),
          StepperRow(
            keyPrefix: 'pomodoro_short',
            label: AppTexts.settingsFocusLabelShort,
            valueText: AppTexts.focusMinutes(_short),
            onDecrease: () => setState(
              () => _short = SettingsChoices.stepped(
                _short,
                -SettingsChoices.shortBreakStep,
                min: SettingsChoices.shortBreakMin,
                max: SettingsChoices.shortBreakMax,
              ),
            ),
            onIncrease: () => setState(
              () => _short = SettingsChoices.stepped(
                _short,
                SettingsChoices.shortBreakStep,
                min: SettingsChoices.shortBreakMin,
                max: SettingsChoices.shortBreakMax,
              ),
            ),
          ),
          StepperRow(
            keyPrefix: 'pomodoro_long',
            label: AppTexts.settingsFocusLabelLong,
            valueText: AppTexts.focusMinutes(_long),
            onDecrease: () => setState(
              () => _long = SettingsChoices.stepped(
                _long,
                -SettingsChoices.longBreakStep,
                min: SettingsChoices.longBreakMin,
                max: SettingsChoices.longBreakMax,
              ),
            ),
            onIncrease: () => setState(
              () => _long = SettingsChoices.stepped(
                _long,
                SettingsChoices.longBreakStep,
                min: SettingsChoices.longBreakMin,
                max: SettingsChoices.longBreakMax,
              ),
            ),
          ),
          StepperRow(
            keyPrefix: 'pomodoro_cycles',
            label: AppTexts.settingsFocusLabelCycles,
            valueText: AppTexts.settingsFocusSessions(_cycles),
            onDecrease: () => setState(
              () => _cycles = SettingsChoices.stepped(
                _cycles,
                -SettingsChoices.cyclesStep,
                min: SettingsChoices.cyclesMin,
                max: SettingsChoices.cyclesMax,
              ),
            ),
            onIncrease: () => setState(
              () => _cycles = SettingsChoices.stepped(
                _cycles,
                SettingsChoices.cyclesStep,
                min: SettingsChoices.cyclesMin,
                max: SettingsChoices.cyclesMax,
              ),
            ),
          ),
          SizedBox(height: space.md),
          const LifestyleNote(),
          SizedBox(height: space.md),
          FilledButton(
            key: const Key('pomodoro_save_button'),
            onPressed: () => Navigator.of(context).pop(
              PomodoroValues(
                focusMinutes: _focus,
                shortBreakMinutes: _short,
                longBreakMinutes: _long,
                cycles: _cycles,
              ),
            ),
            child: const Text(AppTexts.settingsFocusSave),
          ),
        ],
      ),
    );
  }
}
