import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/error/api_error_kind.dart';
import 'package:relaxplan/core/error/api_exception.dart';
import 'package:relaxplan/core/error/error_mapper.dart';
import 'package:relaxplan/core/texts/app_texts.dart';

Map<String, Object?> _error(String code, String message) {
  return <String, Object?>{
    'error': <String, Object?>{'code': code, 'message': message},
  };
}

DioException _dioError(
  DioExceptionType type, {
  int? statusCode,
  Object? data,
  Map<String, List<String>>? headers,
}) {
  final RequestOptions options = RequestOptions(path: '/x');
  return DioException(
    requestOptions: options,
    type: type,
    response: statusCode == null
        ? null
        : Response<Object?>(
            requestOptions: options,
            statusCode: statusCode,
            data: data,
            headers: Headers.fromMap(headers ?? <String, List<String>>{}),
          ),
  );
}

void main() {
  group('mapErrorResponse', () {
    test('kode server menentukan jenis dan pesan server dipakai', () {
      final ApiException e = mapErrorResponse(
        statusCode: 403,
        body: _error('consent_required', 'Setujui dulu, ya.'),
      );
      expect(e.kind, ApiErrorKind.consentRequired);
      expect(e.code, 'consent_required');
      expect(e.message, 'Setujui dulu, ya.');
      expect(e.statusCode, 403);
    });

    test('kode 429 dibedakan lewat code, jenis tetap rateLimited', () {
      for (final String code in <String>[
        'rate_limited',
        'daily_limit',
        'busy',
      ]) {
        final ApiException e = mapErrorResponse(
          statusCode: 429,
          body: _error(code, 'Tunggu sebentar.'),
          retryAfterHeader: '30',
        );
        expect(e.kind, ApiErrorKind.rateLimited);
        expect(e.code, code);
        expect(e.retryAfter, const Duration(seconds: 30));
      }
    });

    test('422 membawa galat per kolom', () {
      final ApiException e = mapErrorResponse(
        statusCode: 422,
        body: <String, Object?>{
          ..._error('validation_failed', 'Judul wajib diisi.'),
          'errors': <String, Object?>{
            'title': <Object?>['Judul wajib diisi.'],
            'bad': 'bukan-daftar',
          },
        },
      );
      expect(e.kind, ApiErrorKind.validation);
      expect(e.fieldErrors, <String, List<String>>{
        'title': <String>['Judul wajib diisi.'],
      });
    });

    test('410 cursor_expired hanya dikenali lewat kode', () {
      expect(
        mapErrorResponse(
          statusCode: 410,
          body: _error('cursor_expired', 'Kursor kedaluwarsa.'),
        ).kind,
        ApiErrorKind.cursorExpired,
      );
      expect(mapErrorResponse(statusCode: 410).kind, ApiErrorKind.unknown);
    });

    test('tanpa amplop galat, status HTTP yang dipakai dengan pesan umum', () {
      final ApiException e = mapErrorResponse(
        statusCode: 502,
        body: '<html>Bad Gateway</html>',
      );
      expect(e.kind, ApiErrorKind.server);
      expect(e.message, AppTexts.errorServer);
      expect(e.code, isNull);
    });

    test('badan Laravel mentah (tanpa amplop) tidak ditampilkan', () {
      final ApiException e = mapErrorResponse(
        statusCode: 500,
        body: <String, Object?>{
          'message': 'SQLSTATE[HY000]: rahasia internal',
          'trace': <Object?>['a', 'b'],
        },
      );
      expect(e.kind, ApiErrorKind.server);
      expect(e.message, AppTexts.errorServer);
    });

    test('status tanpa kode: 401, 403, 404, 413, 422, 429, 503', () {
      expect(
        mapErrorResponse(statusCode: 401).kind,
        ApiErrorKind.unauthenticated,
      );
      expect(mapErrorResponse(statusCode: 403).kind, ApiErrorKind.forbidden);
      expect(mapErrorResponse(statusCode: 404).kind, ApiErrorKind.notFound);
      expect(
        mapErrorResponse(statusCode: 413).kind,
        ApiErrorKind.payloadTooLarge,
      );
      expect(mapErrorResponse(statusCode: 422).kind, ApiErrorKind.validation);
      expect(mapErrorResponse(statusCode: 429).kind, ApiErrorKind.rateLimited);
      expect(
        mapErrorResponse(statusCode: 503).kind,
        ApiErrorKind.serviceUnavailable,
      );
    });

    test('pesan server terlalu panjang diganti pesan umum', () {
      final ApiException e = mapErrorResponse(
        statusCode: 404,
        body: _error('not_found', 'x' * 400),
      );
      expect(e.message, AppTexts.errorNotFound);
    });

    test('Retry-After yang bukan angka positif diabaikan', () {
      expect(
        mapErrorResponse(statusCode: 429, retryAfterHeader: 'besok').retryAfter,
        isNull,
      );
      expect(
        mapErrorResponse(statusCode: 429, retryAfterHeader: '0').retryAfter,
        isNull,
      );
    });

    test('toString tidak memuat pesan', () {
      final ApiException e = mapErrorResponse(
        statusCode: 422,
        body: _error('validation_failed', 'JUDUL-RAHASIA'),
      );
      expect(e.toString(), isNot(contains('JUDUL-RAHASIA')));
    });
  });

  group('mapDioException', () {
    test('batas waktu', () {
      for (final DioExceptionType type in <DioExceptionType>[
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
      ]) {
        expect(mapDioException(_dioError(type)).kind, ApiErrorKind.timeout);
      }
    });

    test('tanpa koneksi', () {
      final ApiException e = mapDioException(
        _dioError(DioExceptionType.connectionError),
      );
      expect(e.kind, ApiErrorKind.offline);
      expect(e.message, AppTexts.errorOffline);
    });

    test('respons galat membaca badan dan header Retry-After', () {
      final ApiException e = mapDioException(
        _dioError(
          DioExceptionType.badResponse,
          statusCode: 429,
          data: _error('daily_limit', 'Kuota hari ini habis.'),
          headers: <String, List<String>>{
            'retry-after': <String>['120'],
          },
        ),
      );
      expect(e.kind, ApiErrorKind.rateLimited);
      expect(e.code, 'daily_limit');
      expect(e.retryAfter, const Duration(seconds: 120));
    });

    test('dibatalkan menjadi unknown', () {
      expect(
        mapDioException(_dioError(DioExceptionType.cancel)).kind,
        ApiErrorKind.unknown,
      );
    });
  });
}
