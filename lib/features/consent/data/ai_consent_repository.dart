import 'package:relaxplan/core/api/api_client.dart';
import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/core/error/api_error_kind.dart';
import 'package:relaxplan/core/error/api_exception.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/features/consent/data/ai_consent_snapshot.dart';

/// Consent AI Relaxplan (API-P010), dengan teks, versi, dan catatan sendiri
/// (ADR-P16) dan tanpa pilihan pelatihan (OQ-P13). Hanya butuh internet di
/// layar persetujuan; tidak menyimpan apa pun di perangkat.
class AiConsentRepository {
  AiConsentRepository(this._api);

  final ApiClient _api;

  /// `GET /relaxplan/consent`: teks, versi, dan status.
  Future<AiConsentSnapshot> fetch() async {
    final JsonMap data = await _api.get('/relaxplan/consent');
    final AiConsentSnapshot? snapshot = AiConsentSnapshot.tryParse(data);
    if (snapshot == null) {
      throw _invalid();
    }
    return snapshot;
  }

  /// `POST /relaxplan/consent`: setuju pada versi terbaru (idempoten).
  Future<AiConsentState> accept() async {
    final JsonMap data = await _api.post(
      '/relaxplan/consent',
      body: const <String, Object?>{},
    );
    final AiConsentState? state = AiConsentState.tryParse(data['consent']);
    if (state == null) {
      throw _invalid();
    }
    return state;
  }

  ApiException _invalid() => const ApiException(
    kind: ApiErrorKind.invalidResponse,
    message: AppTexts.errorGeneric,
  );
}
