import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/time/sleep_window.dart';
import 'package:relaxplan/features/reminders/state/setup_providers.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/sleep/data/sleep_prompt_store.dart';

final Provider<SleepPromptStore> sleepPromptStoreProvider =
    Provider<SleepPromptStore>(
      (ref) => SharedSleepPromptStore(ref.watch(sharedPreferencesProvider)),
    );

/// Jendela tidur dari pengaturan; null sampai pengaturan terbaca atau bila
/// jam tidurnya tidak sah. Dipakai penanda "Lewat jam tidur" di Jadwal.
final Provider<SleepWindow?> sleepWindowProvider = Provider<SleepWindow?>((
  ref,
) {
  final SettingsRow? row = ref.watch(settingsProvider).value;
  if (row == null) {
    return null;
  }
  return SleepWindow.from(
    bedtime: row.bedtime,
    targetMinutes: row.sleepTargetMinutes,
  );
});
