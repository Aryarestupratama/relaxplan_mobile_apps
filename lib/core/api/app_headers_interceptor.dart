import 'package:dio/dio.dart';
import 'package:relaxplan/core/config/app_constants.dart';

/// Menambah `X-App-Version` (dibaca sekali lalu disimpan) pada setiap
/// permintaan. `X-App-Id` dan `Accept` sudah ada di opsi dasar.
class AppHeadersInterceptor extends Interceptor {
  AppHeadersInterceptor({required Future<String> Function() loadAppVersion})
    : _loadAppVersion = loadAppVersion;

  final Future<String> Function() _loadAppVersion;
  String? _version;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    options.headers['X-App-Version'] = await _resolveVersion();
    handler.next(options);
  }

  Future<String> _resolveVersion() async {
    final String? cached = _version;
    if (cached != null) {
      return cached;
    }
    try {
      final String loaded = await _loadAppVersion();
      _version = loaded;
      return loaded;
    } on Exception {
      return AppConstants.unknownAppVersion;
    }
  }
}
