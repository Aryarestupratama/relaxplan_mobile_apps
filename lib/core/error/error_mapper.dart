import 'dart:io' show SocketException;

import 'package:dio/dio.dart';
import 'package:relaxplan/core/error/api_error_kind.dart';
import 'package:relaxplan/core/error/api_exception.dart';
import 'package:relaxplan/core/texts/app_texts.dart';

/// Pesan server yang lebih panjang dari ini tidak dipakai (cadangan umum).
const int _maxServerMessageChars = 300;

/// Memetakan [DioException] ke [ApiException] tanpa membawa data aslinya.
ApiException mapDioException(DioException error) {
  final DioExceptionType type = error.type;

  if (type == DioExceptionType.badResponse) {
    final Response<Object?>? response = error.response;
    return mapErrorResponse(
      statusCode: response?.statusCode,
      body: response?.data,
      retryAfterHeader: response?.headers['retry-after']?.firstOrNull,
    );
  }
  if (type == DioExceptionType.connectionTimeout ||
      type == DioExceptionType.sendTimeout ||
      type == DioExceptionType.receiveTimeout) {
    return const ApiException(
      kind: ApiErrorKind.timeout,
      message: AppTexts.errorTimeout,
    );
  }
  if (type == DioExceptionType.connectionError ||
      type == DioExceptionType.badCertificate ||
      error.error is SocketException) {
    return const ApiException(
      kind: ApiErrorKind.offline,
      message: AppTexts.errorOffline,
    );
  }
  return const ApiException(
    kind: ApiErrorKind.unknown,
    message: AppTexts.errorGeneric,
  );
}

/// Memetakan respons galat server (amplop `{"error": {...}}`, Architecture 5).
///
/// Fungsi murni: dapat diuji tanpa jaringan. Hanya `error.code`,
/// `error.message`, dan `errors` yang dibaca; bagian lain dari badan respons
/// diabaikan.
ApiException mapErrorResponse({
  required int? statusCode,
  Object? body,
  String? retryAfterHeader,
}) {
  String? code;
  String? serverMessage;
  Map<String, List<String>> fieldErrors = const <String, List<String>>{};

  if (body is Map<String, Object?>) {
    final Object? error = body['error'];
    if (error is Map<String, Object?>) {
      final Object? rawCode = error['code'];
      if (rawCode is String && rawCode.isNotEmpty) {
        code = rawCode;
      }
      final Object? rawMessage = error['message'];
      if (rawMessage is String && rawMessage.trim().isNotEmpty) {
        serverMessage = rawMessage.trim();
      }
    }
    fieldErrors = _parseFieldErrors(body['errors']);
  }

  final ApiErrorKind kind = _kindFor(statusCode: statusCode, code: code);
  return ApiException(
    kind: kind,
    message: _safeMessage(serverMessage, kind),
    statusCode: statusCode,
    code: code,
    fieldErrors: fieldErrors,
    retryAfter: _parseRetryAfter(retryAfterHeader),
  );
}

ApiErrorKind _kindFor({required int? statusCode, required String? code}) {
  switch (code) {
    case 'validation_failed':
      return ApiErrorKind.validation;
    case 'unauthenticated':
      return ApiErrorKind.unauthenticated;
    case 'consent_required':
      return ApiErrorKind.consentRequired;
    case 'unverified':
      return ApiErrorKind.unverified;
    case 'account_inactive':
      return ApiErrorKind.accountInactive;
    case 'cursor_expired':
      return ApiErrorKind.cursorExpired;
    case 'payload_too_large':
      return ApiErrorKind.payloadTooLarge;
    case 'rate_limited':
    case 'daily_limit':
    case 'busy':
      return ApiErrorKind.rateLimited;
    case 'ai_unavailable':
      return ApiErrorKind.serviceUnavailable;
  }

  // Tanpa kode yang dikenal (misalnya galat dari proxy): ikuti status HTTP.
  if (statusCode == 401) {
    return ApiErrorKind.unauthenticated;
  }
  if (statusCode == 403) {
    return ApiErrorKind.forbidden;
  }
  if (statusCode == 404) {
    return ApiErrorKind.notFound;
  }
  if (statusCode == 413) {
    return ApiErrorKind.payloadTooLarge;
  }
  if (statusCode == 422) {
    return ApiErrorKind.validation;
  }
  if (statusCode == 429) {
    return ApiErrorKind.rateLimited;
  }
  if (statusCode == 503) {
    return ApiErrorKind.serviceUnavailable;
  }
  if (statusCode != null && statusCode >= 500) {
    return ApiErrorKind.server;
  }
  return ApiErrorKind.unknown;
}

String _safeMessage(String? serverMessage, ApiErrorKind kind) {
  // Pesan di amplop galat berbahasa Indonesia dan aman ditampilkan
  // (kontrak Architecture 5).
  if (serverMessage != null && serverMessage.length <= _maxServerMessageChars) {
    return serverMessage;
  }
  switch (kind) {
    case ApiErrorKind.offline:
      return AppTexts.errorOffline;
    case ApiErrorKind.timeout:
      return AppTexts.errorTimeout;
    case ApiErrorKind.unauthenticated:
      return AppTexts.errorUnauthenticated;
    case ApiErrorKind.forbidden:
      return AppTexts.errorForbidden;
    case ApiErrorKind.notFound:
      return AppTexts.errorNotFound;
    case ApiErrorKind.validation:
      return AppTexts.errorValidation;
    case ApiErrorKind.rateLimited:
      return AppTexts.errorRateLimited;
    case ApiErrorKind.serviceUnavailable:
      return AppTexts.errorServiceUnavailable;
    case ApiErrorKind.server:
      return AppTexts.errorServer;
    case ApiErrorKind.consentRequired:
    case ApiErrorKind.unverified:
    case ApiErrorKind.accountInactive:
    case ApiErrorKind.payloadTooLarge:
    case ApiErrorKind.cursorExpired:
    case ApiErrorKind.invalidResponse:
    case ApiErrorKind.unknown:
      return AppTexts.errorGeneric;
  }
}

Map<String, List<String>> _parseFieldErrors(Object? raw) {
  if (raw is! Map<String, Object?>) {
    return const <String, List<String>>{};
  }
  final Map<String, List<String>> result = <String, List<String>>{};
  raw.forEach((String field, Object? messages) {
    if (messages is List<Object?>) {
      final List<String> texts = messages.whereType<String>().toList();
      if (texts.isNotEmpty) {
        result[field] = texts;
      }
    }
  });
  return result;
}

Duration? _parseRetryAfter(String? header) {
  if (header == null) {
    return null;
  }
  final int? seconds = int.tryParse(header.trim());
  if (seconds == null || seconds <= 0) {
    return null;
  }
  return Duration(seconds: seconds);
}
