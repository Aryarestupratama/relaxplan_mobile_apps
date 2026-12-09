import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/api/api_providers.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/config/app_version.dart';
import 'package:relaxplan/features/startup/data/min_version_repository.dart';

final Provider<MinVersionRepository> minVersionRepositoryProvider =
    Provider<MinVersionRepository>(
      (ref) => MinVersionRepository(ref.watch(apiClientProvider)),
    );

/// Gerbang versi minimum (FR-P052, ADR-M13). Keadaan `true` berarti aplikasi
/// harus diperbarui.
///
/// Gagal-terbuka: offline, galat server, atau melewati
/// [AppConstants.versionCheckTimeout] tidak pernah memblokir. Pemeriksaan yang
/// gagal juga tidak mengubah putusan sebelumnya. Putusan hanya disimpan di
/// memori, tidak di perangkat.
class UpdateGateController extends Notifier<bool> {
  Future<bool>? _running;
  bool _answered = false;

  @override
  bool build() => false;

  /// Bertanya ke server. Panggilan bersamaan memakai satu permintaan.
  Future<bool> check() =>
      _running ??= _check().whenComplete(() => _running = null);

  /// Putusan untuk pemanggil yang tidak boleh mendahului pemeriksaan
  /// (sinkron): menunggu yang sedang berjalan, dan bertanya lagi selama
  /// server belum pernah menjawab.
  Future<bool> resolve() async {
    if (_running == null && _answered) {
      return state;
    }
    return check();
  }

  Future<bool> _check() async {
    try {
      final String? minimum = await ref
          .read(minVersionRepositoryProvider)
          .fetchMinAppVersion()
          .timeout(AppConstants.versionCheckTimeout);
      final String current = await ref.read(appVersionProvider.future);
      if (!ref.mounted) {
        return false;
      }
      state =
          minimum != null &&
          current != AppConstants.unknownAppVersion &&
          AppVersion.isOlder(current, minimum);
      _answered = true;
    } on Exception {
      // Gagal-terbuka: biarkan putusan sebelumnya.
    }
    return ref.mounted && state;
  }
}

final NotifierProvider<UpdateGateController, bool> updateGateProvider =
    NotifierProvider<UpdateGateController, bool>(UpdateGateController.new);
