import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/shared/widgets/snack.dart';

/// Menyimpan perubahan jam tidur dan target tidur dari layar mana pun yang
/// memakai `SleepTimingCard`, dengan pesan umum bila gagal (RULE-P040).
/// Penghubung tipis ke `SettingsActions`; tidak menyimpan keadaan.
abstract final class SleepSaver {
  static Future<void> saveBedtime(
    BuildContext context,
    WidgetRef ref,
    String bedtime,
  ) async {
    final bool ok = await ref.read(settingsActionsProvider).setBedtime(bedtime);
    if (!ok && context.mounted) {
      Snack.show(context, AppTexts.settingsSaveFailed);
    }
  }

  static Future<void> saveTarget(
    BuildContext context,
    WidgetRef ref,
    int minutes,
  ) async {
    final bool ok = await ref
        .read(settingsActionsProvider)
        .setSleepTargetMinutes(minutes);
    if (!ok && context.mounted) {
      Snack.show(context, AppTexts.settingsSaveFailed);
    }
  }
}
