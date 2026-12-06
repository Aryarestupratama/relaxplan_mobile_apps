import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:relaxplan/core/api/api_client.dart';
import 'package:relaxplan/core/api/session_expired_signal.dart';
import 'package:relaxplan/core/config/app_config_provider.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/storage/secure_token_storage.dart';
import 'package:relaxplan/core/storage/token_storage.dart';

/// Penyimpanan token (Keystore). Di-override pada pengujian.
final Provider<TokenStorage> tokenStorageProvider = Provider<TokenStorage>(
  (ref) => const SecureTokenStorage(),
);

/// Sinyal "sesi berakhir" dari 401 yang sah.
final Provider<SessionExpiredSignal> sessionExpiredSignalProvider =
    Provider<SessionExpiredSignal>((ref) {
      final SessionExpiredSignal signal = SessionExpiredSignal();
      ref.onDispose(signal.dispose);
      return signal;
    });

/// Versi aplikasi untuk header `X-App-Version`. Gagal baca menjadi nilai
/// cadangan, bukan galat.
final FutureProvider<String> appVersionProvider = FutureProvider<String>((
  ref,
) async {
  try {
    final PackageInfo info = await PackageInfo.fromPlatform();
    return info.version;
  } on Exception {
    return AppConstants.unknownAppVersion;
  }
});

/// Klien API tunggal.
final Provider<ApiClient> apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient.create(
    config: ref.watch(appConfigProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
    sessionExpired: ref.watch(sessionExpiredSignalProvider),
    loadAppVersion: () => ref.read(appVersionProvider.future),
  );
});
