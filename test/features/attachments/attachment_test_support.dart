import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:relaxplan/core/api/api_client.dart';
import 'package:relaxplan/core/api/session_expired_signal.dart';
import 'package:relaxplan/core/config/app_config.dart';
import 'package:relaxplan/core/config/app_flavor.dart';
import 'package:relaxplan/core/storage/token_storage.dart';

class FakeToken implements TokenStorage {
  @override
  Future<String?> read() async => 'token';

  @override
  Future<void> write(String value) async {}

  @override
  Future<void> clear() async {}
}

typedef FakeHandler = ResponseBody Function(RequestOptions options);

/// Adapter HTTP palsu: mencatat permintaan dan menjawab lewat [handler].
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.handler);

  FakeHandler handler;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody jsonBody(Object body, {int status = 200}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );
}

ResponseBody errorBody(String code, int status) =>
    jsonBody(<String, Object?>{
      'error': <String, Object?>{'code': code, 'message': 'pesan'},
    }, status: status);

ResponseBody bytesBody(List<int> bytes, {int status = 200}) {
  return ResponseBody.fromBytes(
    bytes,
    status,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>['application/octet-stream'],
    },
  );
}

ApiClient fakeApi(FakeAdapter adapter) {
  return ApiClient.create(
    config: AppConfig.parse(
      flavor: AppFlavor.dev,
      rawBaseUrl: 'http://10.0.2.2:8000',
    ),
    tokenStorage: FakeToken(),
    sessionExpired: SessionExpiredSignal(),
    loadAppVersion: () async => '0.1.0',
    httpClientAdapter: adapter,
  );
}

/// Jawaban sukses API-P004.
Map<String, Object?> uploadedJson(
  String id, {
  String name = 'laporan.pdf',
  String mime = 'application/pdf',
  int size = 4,
}) => <String, Object?>{
  'data': <String, Object?>{
    'attachment': <String, Object?>{
      'id': id,
      'owner_type': 'task',
      'owner_id': 't1',
      'original_name': name,
      'mime': mime,
      'size_bytes': size,
      'created_at': '2026-12-17T09:00:00.000000Z',
      'updated_at': '2026-12-17T09:00:01.000000Z',
    },
  },
};
