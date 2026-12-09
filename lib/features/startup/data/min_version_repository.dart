import 'package:relaxplan/core/api/api_client.dart';
import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/core/config/app_constants.dart';

/// Membaca `min_app_version` dari `GET /config` (API-M007), rute publik.
class MinVersionRepository {
  MinVersionRepository(this._api);

  final ApiClient _api;

  /// `null` bila server tidak mengirim nilai yang dikenali.
  Future<String?> fetchMinAppVersion() async {
    final JsonMap data = await _api.get(
      '/config',
      withAuth: false,
      receiveTimeout: AppConstants.versionCheckTimeout,
    );
    final Object? value = data['min_app_version'];
    return value is String ? value : null;
  }
}
