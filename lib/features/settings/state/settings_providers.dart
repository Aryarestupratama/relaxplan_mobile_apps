import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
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
