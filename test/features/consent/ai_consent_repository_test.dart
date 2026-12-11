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
import 'package:relaxplan/features/consent/data/ai_consent_repository.dart';
import 'package:relaxplan/features/consent/data/ai_consent_snapshot.dart';

class _Token implements TokenStorage {
  @override
  Future<String?> read() async => 'token-uji';

  @override
  Future<void> write(String value) async {}

  @override
  Future<void> clear() async {}
}

class _Adapter implements HttpClientAdapter {
  _Adapter(this._respond);

  final ResponseBody Function() _respond;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return _respond();
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object? body, {int status = 200}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );
}

AiConsentRepository _repository(_Adapter adapter) {
  return AiConsentRepository(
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

Map<String, Object?> _state({required bool granted, int? accepted}) =>
    <String, Object?>{
      'granted': granted,
      'accepted_version': accepted,
      'required_version': 1,
    };

void main() {
  group('AiConsentRepository.fetch', () {
    test('membaca teks, versi, dan status dari rute Relaxplan', () async {
      final _Adapter adapter = _Adapter(
        () => _json(<String, Object?>{
          'data': <String, Object?>{
            'ai': <String, Object?>{
              'title': 'Sebelum memakai Bagi dengan AI',
              'text': 'Isi consent uji.',
              'version': 1,
            },
            'state': _state(granted: false),
          },
        }),
      );

      final AiConsentSnapshot snapshot = await _repository(adapter).fetch();

      expect(adapter.requests.single.method, 'GET');
      expect(adapter.requests.single.path, '/relaxplan/consent');
      expect(snapshot.document.title, 'Sebelum memakai Bagi dengan AI');
      expect(snapshot.document.text, 'Isi consent uji.');
      expect(snapshot.document.version, 1);
      expect(snapshot.state.granted, isFalse);
      expect(snapshot.state.acceptedVersion, isNull);
      expect(snapshot.state.requiredVersion, 1);
    });

    test('bentuk yang tidak sesuai kontrak menjadi galat respons', () async {
      final _Adapter adapter = _Adapter(
        () => _json(<String, Object?>{
          'data': <String, Object?>{'ai': <String, Object?>{}},
        }),
      );

      await expectLater(
        _repository(adapter).fetch(),
        throwsA(
          isA<ApiException>().having(
            (ApiException e) => e.kind,
            'kind',
            ApiErrorKind.invalidResponse,
          ),
        ),
      );
    });

    test('teks kosong tidak dianggap sah', () {
      expect(
        AiConsentDocument.tryParse(<String, Object?>{
          'title': 'Judul',
          'text': '   ',
          'version': 1,
        }),
        isNull,
      );
    });
  });

  group('AiConsentRepository.accept', () {
    test('mengirim POST dan membaca status baru', () async {
      final _Adapter adapter = _Adapter(
        () => _json(<String, Object?>{
          'data': <String, Object?>{
            'consent': _state(granted: true, accepted: 1),
          },
        }),
      );

      final AiConsentState state = await _repository(adapter).accept();

      expect(adapter.requests.single.method, 'POST');
      expect(adapter.requests.single.path, '/relaxplan/consent');
      expect(state.granted, isTrue);
      expect(state.acceptedVersion, 1);
    });

    test('403 consent_required dipetakan, bukan dilempar mentah', () async {
      final _Adapter adapter = _Adapter(
        () => _json(<String, Object?>{
          'error': <String, Object?>{
            'code': 'unverified',
            'message': 'Verifikasi emailmu dulu.',
          },
        }, status: 403),
      );

      await expectLater(
        _repository(adapter).accept(),
        throwsA(
          isA<ApiException>().having(
            (ApiException e) => e.kind,
            'kind',
            ApiErrorKind.unverified,
          ),
        ),
      );
    });
  });
}
