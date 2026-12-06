import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/config/app_flavor.dart';

/// Galat konfigurasi yang membuat aplikasi tidak boleh berjalan.
class AppConfigException implements Exception {
  const AppConfigException(this.reason);

  /// Alasan singkat untuk pengembang; tidak memuat data pengguna.
  final String reason;

  @override
  String toString() => 'AppConfigException: $reason';
}

/// Konfigurasi build: flavor dan alamat API.
///
/// Alamat API hanya datang dari `--dart-define=API_BASE_URL=...` (hanya
/// host dan port, tanpa `/api/v1`). Flavor `prod` menolak URL non-HTTPS.
class AppConfig {
  const AppConfig._({required this.flavor, required this.apiBaseUrl});

  static const String _rawBaseUrl = String.fromEnvironment('API_BASE_URL');

  final AppFlavor flavor;

  /// Alamat dasar API lengkap, misalnya `https://relaxboss.my.id/api/v1`.
  final Uri apiBaseUrl;

  /// Membaca `API_BASE_URL` dari `--dart-define`.
  factory AppConfig.fromEnvironment(AppFlavor flavor) {
    return AppConfig.parse(flavor: flavor, rawBaseUrl: _rawBaseUrl);
  }

  /// Memvalidasi [rawBaseUrl]; melempar [AppConfigException] bila tidak valid.
  factory AppConfig.parse({
    required AppFlavor flavor,
    required String rawBaseUrl,
  }) {
    final String trimmed = rawBaseUrl.trim();
    if (trimmed.isEmpty) {
      throw const AppConfigException(
        'API_BASE_URL belum diisi (gunakan --dart-define=API_BASE_URL=...).',
      );
    }

    final Uri? uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      throw const AppConfigException('API_BASE_URL bukan URL yang valid.');
    }

    final String scheme = uri.scheme.toLowerCase();
    if (scheme != 'http' && scheme != 'https') {
      throw const AppConfigException('API_BASE_URL harus http atau https.');
    }
    if (flavor == AppFlavor.prod && scheme != 'https') {
      throw const AppConfigException('Flavor prod hanya menerima HTTPS.');
    }

    final bool hasPath = uri.path.isNotEmpty && uri.path != '/';
    if (hasPath || uri.hasQuery || uri.hasFragment) {
      throw const AppConfigException(
        'API_BASE_URL hanya boleh berisi host dan port, tanpa jalur.',
      );
    }

    return AppConfig._(
      flavor: flavor,
      apiBaseUrl: Uri(
        scheme: scheme,
        host: uri.host,
        port: uri.hasPort ? uri.port : null,
        path: AppConstants.apiPath,
      ),
    );
  }
}
