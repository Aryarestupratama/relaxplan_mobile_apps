import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/features/settings/state/pomodoro_values.dart';
import 'package:relaxplan/features/settings/state/settings_actions.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/settings/ui/pomodoro_sheet.dart';
import 'package:relaxplan/shared/widgets/snack.dart';

/// Membuka sheet "Fokus dan jeda" dari ikon gerigi di layar Fokus (mockup
/// 17) dan menyimpan hasilnya lewat [SettingsActions], sama dengan baris
/// di Pengaturan.
abstract final class FocusPomodoroEditor {
  static Future<void> open(BuildContext context, WidgetRef ref) async {
    final SettingsRow? settings = ref.read(settingsProvider).value;
    if (settings == null) {
      return;
    }
    final PomodoroValues current = PomodoroValues(
      focusMinutes: settings.pomodoroFocusMinutes,
      shortBreakMinutes: settings.pomodoroShortBreakMinutes,
      longBreakMinutes: settings.pomodoroLongBreakMinutes,
      cycles: settings.pomodoroCycles,
    );
    final PomodoroValues? chosen = await PomodoroSheet.show(
      context,
      current: current,
    );
    if (chosen == null || chosen == current) {
      return;
    }
    final bool ok = await ref.read(settingsActionsProvider).setPomodoro(chosen);
    if (!ok && context.mounted) {
      Snack.show(context, AppTexts.settingsSaveFailed);
    }
  }
}
