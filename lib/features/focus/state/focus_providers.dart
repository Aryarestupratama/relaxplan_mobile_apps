import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/features/focus/data/focus_active_store.dart';
import 'package:relaxplan/features/focus/data/focus_session_repository.dart';
import 'package:relaxplan/features/focus/data/focus_values.dart';
import 'package:relaxplan/features/focus/state/focus_durations.dart';
import 'package:relaxplan/features/reminders/state/setup_providers.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';

/// Penyimpanan sesi yang sedang berjalan. Di-override pada pengujian.
final Provider<FocusActiveStore> focusActiveStoreProvider =
    Provider<FocusActiveStore>(
      (ref) => SharedFocusActiveStore(ref.watch(sharedPreferencesProvider)),
    );

/// Pencatat sesi yang sudah berakhir (RULE-P034: lokal dan antrean dalam
/// satu transaksi).
final Provider<FocusSessionRepository> focusSessionRepositoryProvider =
    Provider<FocusSessionRepository>((ref) {
      return FocusSessionRepository(
        ref.watch(appDatabaseProvider),
        ref.watch(outboxProvider),
        newId: ref.watch(idGeneratorProvider),
        clock: ref.watch(clockProvider),
      );
    });

/// Lama sesi menurut jenisnya (`FocusKind`) dalam menit; cadangan bawaan
/// sampai pengaturan terbaca. Dipakai layar siap mulai.
final Provider<int Function(String)> focusMinutesProvider =
    Provider<int Function(String)>((ref) {
      final settings = ref.watch(settingsProvider).value;
      return (String kind) => settings == null
          ? _defaultMinutes(kind)
          : FocusDurations.minutes(kind, settings);
    });

/// Jumlah sesi fokus per siklus menurut pengaturan.
final Provider<int> focusCyclesProvider = Provider<int>((ref) {
  final settings = ref.watch(settingsProvider).value;
  return settings == null
      ? AppConstants.defaultPomodoroCycles
      : FocusDurations.cycles(settings);
});

int _defaultMinutes(String kind) => switch (kind) {
  FocusKind.shortBreak => AppConstants.defaultPomodoroShortBreakMinutes,
  FocusKind.longBreak => AppConstants.defaultPomodoroLongBreakMinutes,
  _ => AppConstants.defaultPomodoroFocusMinutes,
};
