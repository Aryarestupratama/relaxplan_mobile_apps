import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/api/api_client.dart';
import 'package:relaxplan/core/api/session_expired_signal.dart';
import 'package:relaxplan/core/config/app_config.dart';
import 'package:relaxplan/core/config/app_flavor.dart';
import 'package:relaxplan/core/storage/token_storage.dart';
import 'package:relaxplan/features/startup/data/min_version_repository.dart';

class _Token implements TokenStorage {
  @override
  Future<String?> read() async => 'tok-123';

  @override
  Future<void> write(String value) async {}

  @override
  Future<void> clear() async {}
}

class _Adapter implements HttpClientAdapter {
  _Adapter(this.data);

  final Map<String, Object?> data;
  RequestOptions? request;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    return ResponseBody.fromString(
      jsonEncode(<String, Object?>{'data': data}),
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

MinVersionRepository _repository(_Adapter adapter) {
  return MinVersionRepository(
    ApiClient.create(
      config: AppConfig.parse(
        flavor: AppFlavor.dev,
        rawBaseUrl: 'http://10.0.2.2:8000',
      ),
      tokenStorage: _Token(),
      sessionExpired: SessionExpiredSignal(),
      loadAppVersion: () async => '0.1.0',
      httpClientAdapter: adapter,
    ),
  );
}

void main() {
  test('membaca min_app_version dari GET /config tanpa token', () async {
    final _Adapter adapter = _Adapter(<String, Object?>{
      'min_app_version': '0.2.0',
    });

    expect(await _repository(adapter).fetchMinAppVersion(), '0.2.0');
    expect(adapter.request?.uri.path, '/api/v1/config');
    expect(adapter.request?.headers.containsKey('Authorization'), isFalse);
  });

  test('nilai yang bukan teks menjadi null', () async {
    final _Adapter adapter = _Adapter(<String, Object?>{'min_app_version': 2});

    expect(await _repository(adapter).fetchMinAppVersion(), isNull);
  });
}
