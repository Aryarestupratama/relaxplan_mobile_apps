import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/features/settings/data/settings_repository.dart';
import 'package:relaxplan/features/settings/state/settings_choices.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';

/// Memastikan cara menilai prioritas = Penting & mendesak sebelum Eisenhower
/// dipakai (FR-P040a, TASK-P135). Bila masih `level`, membuka "Cara menilai
/// prioritas" lebih dulu. Mengembalikan true hanya bila setelahnya cara
/// sudah `matrix`; false bila pengguna kembali tanpa menyimpannya.
///
/// Menerima [router] dan [container] (bukan konteks) agar aman dipakai
/// setelah sheet tertutup.
Future<bool> ensureMatrixMethod(
  GoRouter router,
  ProviderContainer container,
) async {
  final SettingsRepository settings = container.read(
    settingsRepositoryProvider,
  );
  if ((await settings.read()).priorityMethod ==
      SettingsChoices.priorityMatrix) {
    return true;
  }
  await router.push<void>(AppRoutes.priorityMethod);
  return (await settings.read()).priorityMethod ==
      SettingsChoices.priorityMatrix;
}
