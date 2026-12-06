import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/settings/data/settings_repository.dart';

final Provider<SettingsRepository> settingsRepositoryProvider =
    Provider<SettingsRepository>((ref) {
      return SettingsRepository(
        ref.watch(appDatabaseProvider),
        ref.watch(outboxProvider),
        clock: ref.watch(clockProvider),
      );
    });

final StreamProvider<SettingsRow> settingsProvider =
    StreamProvider<SettingsRow>(
      (ref) => ref.watch(settingsRepositoryProvider).watch(),
    );

/// Definisi "hari" tampilan dari jam awal hari pengaturan (FR-P009); memakai
/// nilai bawaan sampai pengaturan terbaca.
final Provider<DayClock> dayClockProvider = Provider<DayClock>((ref) {
  final int hour =
      ref.watch(settingsProvider).value?.dayStartHour ??
      AppConstants.defaultDayStartHour;
  return DayClock(dayStartHour: hour);
});
