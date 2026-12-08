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
import 'package:relaxplan/features/auth/data/auth_repository.dart';
import 'package:relaxplan/features/auth/data/auth_session_result.dart';
import 'package:relaxplan/features/auth/data/session_profile.dart';

class _MemoryTokenStorage implements TokenStorage {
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

ResponseBody _json(Object? body, {int status = 200}) {
  return ResponseBody.fromString(
    body == null ? '' : jsonEncode(body),
    status,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );
}

class _Harness {
  _Harness(ResponseBody Function(RequestOptions options) respond)
    : adapter = _FakeAdapter(respond) {
    repository = AuthRepository(
      ApiClient.create(
        config: AppConfig.parse(
          flavor: AppFlavor.prod,
          rawBaseUrl: 'https://example.test',
        ),
        tokenStorage: storage,
        sessionExpired: SessionExpiredSignal(),
        loadAppVersion: () async => '1.0.0',
        httpClientAdapter: adapter,
      ),
    );
  }

  final _FakeAdapter adapter;
  final _MemoryTokenStorage storage = _MemoryTokenStorage();
  late final AuthRepository repository;

  RequestOptions get last => adapter.requests.last;
}

const Map<String, Object?> _user = <String, Object?>{
  'name': 'Dewi',
  'email': 'dewi@example.test',
  'email_verified': false,
};

void main() {
  test(
    'login mengirim email dan sandi tanpa token, lalu membaca sesi',
    () async {
      final _Harness h = _Harness(
        (o) => _json(<String, Object?>{
          'data': <String, Object?>{
            'token': 'tok-1',
            'token_type': 'Bearer',
            'expires_at': null,
            'user': _user,
          },
        }),
      );
      h.storage.token = 'lama';

      final AuthSessionResult r = await h.repository.login(
        email: 'dewi@example.test',
        password: 'rahasia123',
      );

      expect(h.last.path, endsWith('/auth/login'));
      expect(h.last.method, 'POST');
      expect(h.last.headers.containsKey('Authorization'), isFalse);
      expect(h.last.headers['X-App-Id'], 'relaxplan');
      expect(h.last.data, <String, Object?>{
        'email': 'dewi@example.test',
        'password': 'rahasia123',
      });
      expect(r.token, 'tok-1');
      expect(r.profile.name, 'Dewi');
      expect(r.profile.emailVerified, isFalse);
      expect(r.emailSent, isTrue);
    },
  );

  test('register mengirim terms true dan membaca email_sent', () async {
    final _Harness h = _Harness(
      (o) => _json(<String, Object?>{
        'data': <String, Object?>{
          'token': 'tok-2',
          'user': _user,
          'email_sent': false,
        },
      }, status: 201),
    );

    final AuthSessionResult r = await h.repository.register(
      name: 'Dewi',
      email: 'dewi@example.test',
      password: 'rahasia123',
    );

    expect(h.last.path, endsWith('/auth/register'));
    expect(h.last.data, <String, Object?>{
      'name': 'Dewi',
      'email': 'dewi@example.test',
      'password': 'rahasia123',
      'terms': true,
    });
    expect(r.emailSent, isFalse);
  });

  test('respons tanpa token menjadi invalidResponse', () async {
    final _Harness h = _Harness(
      (o) => _json(<String, Object?>{
        'data': <String, Object?>{'user': _user},
      }),
    );
    await expectLater(
      h.repository.login(email: 'a@b.cd', password: 'x'),
      throwsA(
        isA<ApiException>().having(
          (e) => e.kind,
          'kind',
          ApiErrorKind.invalidResponse,
        ),
      ),
    );
  });

  test(
    'salah sandi: 401 invalid_credentials tidak menghapus apa pun',
    () async {
      final _Harness h = _Harness(
        (o) => _json(<String, Object?>{
          'error': <String, Object?>{
            'code': 'invalid_credentials',
            'message': 'Email atau kata sandi tidak cocok.',
          },
        }, status: 401),
      );
      h.storage.token = 'tersimpan';

      await expectLater(
        h.repository.login(email: 'a@b.cd', password: 'salah'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.code, 'code', 'invalid_credentials')
              .having((e) => e.statusCode, 'status', 401),
        ),
      );
      expect(h.storage.token, 'tersimpan');
    },
  );

  test('forgotPassword memakai rute tanpa token', () async {
    final _Harness h = _Harness(
      (o) => _json(<String, Object?>{
        'data': <String, Object?>{'message': 'ok'},
      }),
    );
    await h.repository.forgotPassword(email: 'a@b.cd');
    expect(h.last.path, endsWith('/auth/forgot-password'));
    expect(h.last.data, <String, Object?>{'email': 'a@b.cd'});
  });

  test('resendVerification membaca dua penanda', () async {
    final _Harness h = _Harness(
      (o) => _json(<String, Object?>{
        'data': <String, Object?>{'email_verified': false, 'email_sent': true},
      }),
    );
    h.storage.token = 'tok';
    final ResendResult r = await h.repository.resendVerification();
    expect(r.emailVerified, isFalse);
    expect(r.emailSent, isTrue);
    expect(h.last.headers['Authorization'], 'Bearer tok');
  });

  test('fetchProfile membaca user dari /me', () async {
    final _Harness h = _Harness(
      (o) => _json(<String, Object?>{
        'data': <String, Object?>{
          'user': <String, Object?>{..._user, 'email_verified': true},
          'consent': <String, Object?>{},
        },
      }),
    );
    h.storage.token = 'tok';
    final SessionProfile p = await h.repository.fetchProfile();
    expect(h.last.path, endsWith('/me'));
    expect(p.emailVerified, isTrue);
  });

  test(
    'logout memanggil rute keluar dengan token; badan kosong aman',
    () async {
      final _Harness h = _Harness((o) => _json(null, status: 204));
      h.storage.token = 'tok';
      await h.repository.logout();
      expect(h.last.path, endsWith('/auth/logout'));
      expect(h.last.headers['Authorization'], 'Bearer tok');
    },
  );

  test(
    'deleteAccount mengirim DELETE /account dengan sandi dan token',
    () async {
      final _Harness h = _Harness((o) => _json(null, status: 204));
      h.storage.token = 'tok';

      await h.repository.deleteAccount(password: 'rahasia123');

      expect(h.last.method, 'DELETE');
      expect(h.last.path, endsWith('/account'));
      expect(h.last.headers['Authorization'], 'Bearer tok');
      expect(h.last.headers['X-App-Id'], 'relaxplan');
      expect(h.last.data, <String, Object?>{'password': 'rahasia123'});
    },
  );

  test(
    'deleteAccount: sandi salah (422) menjadi galat kolom password',
    () async {
      final _Harness h = _Harness(
        (o) => _json(<String, Object?>{
          'error': <String, Object?>{
            'code': 'validation_failed',
            'message': 'Periksa lagi isianmu.',
          },
          'errors': <String, Object?>{
            'password': <String>['Kata sandi tidak cocok.'],
          },
        }, status: 422),
      );
      h.storage.token = 'tok';

      await expectLater(
        h.repository.deleteAccount(password: 'salah'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.kind, 'kind', ApiErrorKind.validation)
              .having(
                (e) => e.fieldErrors['password']?.first,
                'password',
                'Kata sandi tidak cocok.',
              ),
        ),
      );
    },
  );
}
