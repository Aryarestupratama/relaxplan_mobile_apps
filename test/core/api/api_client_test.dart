import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/api/api_client.dart';
import 'package:relaxplan/core/api/session_expired_signal.dart';
import 'package:relaxplan/core/config/app_config.dart';
import 'package:relaxplan/core/config/app_flavor.dart';
import 'package:relaxplan/core/error/api_error_kind.dart';
import 'package:relaxplan/core/error/api_exception.dart';
import 'package:relaxplan/core/storage/token_storage.dart';

class _MemoryTokenStorage implements TokenStorage {
  _MemoryTokenStorage([this.token]);

  String? token;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> write(String value) async => token = value;

  @override
  Future<void> clear() async => token = null;
}

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this._respond);

  final ResponseBody Function(RequestOptions options) _respond;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return _respond(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(
  Object body, {
  int status = 200,
  Map<String, String>? extra,
}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      for (final MapEntry<String, String> e
          in (extra ?? <String, String>{}).entries)
        e.key: <String>[e.value],
    },
  );
}

class _Harness {
  _Harness({
    required ResponseBody Function(RequestOptions options) respond,
    String? token,
  }) : storage = _MemoryTokenStorage(token),
       signal = SessionExpiredSignal(),
       adapter = _FakeAdapter(respond) {
    client = ApiClient.create(
      config: AppConfig.parse(
        flavor: AppFlavor.dev,
        rawBaseUrl: 'http://10.0.2.2:8000',
      ),
      tokenStorage: storage,
      sessionExpired: signal,
      loadAppVersion: () async => '9.9.9',
      httpClientAdapter: adapter,
    );
    signal.stream.listen((_) => expiredCount++);
  }

  final _MemoryTokenStorage storage;
  final SessionExpiredSignal signal;
  final _FakeAdapter adapter;
  late final ApiClient client;
  int expiredCount = 0;

  RequestOptions get lastRequest => adapter.requests.last;
}

Matcher _apiError(ApiErrorKind kind) {
  return throwsA(
    isA<ApiException>().having((ApiException e) => e.kind, 'kind', kind),
  );
}

void main() {
  group('permintaan', () {
    test('alamat, header dasar, dan versi aplikasi', () async {
      final _Harness h = _Harness(
        respond: (_) => _json(<String, Object?>{'data': <String, Object?>{}}),
      );
      await h.client.get('/config', withAuth: false);

      expect(
        h.lastRequest.uri.toString(),
        'http://10.0.2.2:8000/api/v1/config',
      );
      expect(h.lastRequest.headers['Accept'], 'application/json');
      expect(h.lastRequest.headers['X-App-Id'], 'relaxplan');
      expect(h.lastRequest.headers['X-App-Version'], '9.9.9');
    });

    test('token terpasang sebagai Bearer', () async {
      final _Harness h = _Harness(
        token: 'tok-123',
        respond: (_) => _json(<String, Object?>{'data': <String, Object?>{}}),
      );
      await h.client.get('/me');
      expect(h.lastRequest.headers['Authorization'], 'Bearer tok-123');
    });

    test('withAuth false tidak mengirim token', () async {
      final _Harness h = _Harness(
        token: 'tok-123',
        respond: (_) => _json(<String, Object?>{'data': <String, Object?>{}}),
      );
      await h.client.post(
        '/auth/login',
        body: <String, Object?>{'a': 1},
        withAuth: false,
      );
      expect(h.lastRequest.headers.containsKey('Authorization'), isFalse);
    });

    test('query bernilai null dibuang', () async {
      final _Harness h = _Harness(
        respond: (_) => _json(<String, Object?>{'data': <String, Object?>{}}),
      );
      await h.client.get(
        '/relaxplan/sync/pull',
        query: <String, Object?>{'cursor': null, 'limit': 100},
      );
      expect(h.lastRequest.uri.queryParameters, <String, String>{
        'limit': '100',
      });
    });

    test('badan POST dikirim sebagai JSON', () async {
      final _Harness h = _Harness(
        respond: (_) => _json(<String, Object?>{'data': <String, Object?>{}}),
      );
      await h.client.post('/x', body: <String, Object?>{'title': 'Halo'});
      expect(h.lastRequest.method, 'POST');
      expect(h.lastRequest.data, <String, Object?>{'title': 'Halo'});
    });
  });

  group('respons sukses', () {
    test('mengembalikan isi data', () async {
      final _Harness h = _Harness(
        respond: (_) => _json(<String, Object?>{
          'data': <String, Object?>{'min_app_version': '0.0.0'},
        }),
      );
      final Map<String, Object?> data = await h.client.get('/config');
      expect(data['min_app_version'], '0.0.0');
    });

    test('badan kosong (204) menjadi objek kosong', () async {
      final _Harness h = _Harness(
        respond: (_) => ResponseBody.fromString('', 204),
      );
      expect(await h.client.delete('/account'), isEmpty);
    });

    test('data bukan objek dianggap respons tidak valid', () async {
      final _Harness h = _Harness(
        respond: (_) => _json(<String, Object?>{
          'data': <Object?>[1, 2],
        }),
      );
      await expectLater(
        h.client.get('/x'),
        _apiError(ApiErrorKind.invalidResponse),
      );
    });
  });

  group('galat', () {
    test('422 menjadi validation dengan galat per kolom', () async {
      final _Harness h = _Harness(
        respond: (_) => _json(<String, Object?>{
          'error': <String, Object?>{
            'code': 'validation_failed',
            'message': 'Judul wajib diisi.',
          },
          'errors': <String, Object?>{
            'title': <Object?>['Judul wajib diisi.'],
          },
        }, status: 422),
      );
      await expectLater(
        h.client.post('/x', body: <String, Object?>{}),
        throwsA(
          isA<ApiException>()
              .having(
                (ApiException e) => e.kind,
                'kind',
                ApiErrorKind.validation,
              )
              .having(
                (ApiException e) => e.fieldErrors['title'],
                'title',
                <String>['Judul wajib diisi.'],
              ),
        ),
      );
    });

    test('429 membawa kode dan Retry-After', () async {
      final _Harness h = _Harness(
        respond: (_) => _json(
          <String, Object?>{
            'error': <String, Object?>{
              'code': 'busy',
              'message': 'Sedang ramai.',
            },
          },
          status: 429,
          extra: <String, String>{'retry-after': '15'},
        ),
      );
      await expectLater(
        h.client.post('/relaxplan/split'),
        throwsA(
          isA<ApiException>()
              .having((ApiException e) => e.code, 'code', 'busy')
              .having(
                (ApiException e) => e.retryAfter,
                'retryAfter',
                const Duration(seconds: 15),
              ),
        ),
      );
    });

    test('tanpa koneksi menjadi offline', () async {
      final _Harness h = _Harness(
        respond: (RequestOptions o) => throw DioException(
          requestOptions: o,
          type: DioExceptionType.connectionError,
        ),
      );
      await expectLater(h.client.get('/me'), _apiError(ApiErrorKind.offline));
    });

    test('tidak ada percobaan ulang otomatis', () async {
      final _Harness h = _Harness(
        respond: (_) => _json(<String, Object?>{}, status: 500),
      );
      await expectLater(h.client.get('/me'), _apiError(ApiErrorKind.server));
      expect(h.adapter.requests, hasLength(1));
    });

    test('pengecualian tidak memuat token atau badan permintaan', () async {
      final _Harness h = _Harness(
        token: 'tok-RAHASIA',
        respond: (_) => _json(<String, Object?>{}, status: 500),
      );
      try {
        await h.client.post(
          '/x',
          body: <String, Object?>{'title': 'JUDUL-RAHASIA'},
        );
        fail('seharusnya melempar ApiException');
      } on ApiException catch (e) {
        final String text = '$e ${e.message}';
        expect(text, isNot(contains('tok-RAHASIA')));
        expect(text, isNot(contains('JUDUL-RAHASIA')));
      }
    });
  });

  group('401', () {
    ResponseBody unauthenticated(RequestOptions _) => _json(<String, Object?>{
      'error': <String, Object?>{
        'code': 'unauthenticated',
        'message': 'Sesimu sudah berakhir. Silakan masuk lagi.',
      },
    }, status: 401);

    test('dengan token: token dihapus dan sinyal dikirim', () async {
      final _Harness h = _Harness(token: 'tok-123', respond: unauthenticated);
      await expectLater(
        h.client.get('/me'),
        _apiError(ApiErrorKind.unauthenticated),
      );
      await Future<void>.delayed(Duration.zero);
      expect(h.storage.token, isNull);
      expect(h.expiredCount, 1);
    });

    test(
      'tanpa token (misalnya salah sandi saat masuk): tidak ada sinyal',
      () async {
        final _Harness h = _Harness(respond: unauthenticated);
        await expectLater(
          h.client.post('/auth/login', withAuth: false),
          _apiError(ApiErrorKind.unauthenticated),
        );
        await Future<void>.delayed(Duration.zero);
        expect(h.expiredCount, 0);
      },
    );

    test('token sudah berganti saat 401 tiba: token baru dibiarkan', () async {
      late _Harness h;
      h = _Harness(
        token: 'tok-lama',
        respond: (RequestOptions o) {
          h.storage.token = 'tok-baru';
          return unauthenticated(o);
        },
      );
      await expectLater(
        h.client.get('/me'),
        _apiError(ApiErrorKind.unauthenticated),
      );
      await Future<void>.delayed(Duration.zero);
      expect(h.storage.token, 'tok-baru');
      expect(h.expiredCount, 0);
    });
  });
}
