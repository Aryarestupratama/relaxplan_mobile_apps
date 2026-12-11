import 'package:relaxplan/core/api/api_client.dart';
import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/error/api_error_kind.dart';
import 'package:relaxplan/core/error/api_exception.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/features/planner/data/split_limits.dart';
import 'package:relaxplan/features/planner/data/split_request.dart';
import 'package:relaxplan/features/planner/data/split_result.dart';

/// Bagi dengan AI (API-P003). Hanya berbicara ke API sendiri (RULE-P030),
/// tidak menyimpan apa pun, dan tidak membuat tugas (RULE-P081).
class PlannerRepository {
  PlannerRepository(this._api);

  final ApiClient _api;

  /// `GET /config` (publik): batas isian formulir.
  Future<SplitLimits> fetchLimits() async {
    final JsonMap data = await _api.get(
      '/config',
      withAuth: false,
      receiveTimeout: AppConstants.versionCheckTimeout,
    );
    return SplitLimits.fromConfig(data);
  }

  /// `POST /relaxplan/split`: usulan pembagian per hari.
  Future<SplitResult> split(SplitRequest request) async {
    final JsonMap data = await _api.post(
      '/relaxplan/split',
      body: request.toJson(),
      receiveTimeout: AppConstants.splitTimeout,
    );
    final SplitResult? result = SplitResult.tryParse(data);
    if (result == null) {
      throw const ApiException(
        kind: ApiErrorKind.invalidResponse,
        message: AppTexts.errorGeneric,
      );
    }
    return result;
  }
}
