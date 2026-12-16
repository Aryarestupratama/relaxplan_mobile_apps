import 'package:dio/dio.dart';
import 'package:relaxplan/core/api/app_headers_interceptor.dart';
import 'package:relaxplan/core/api/auth_interceptor.dart';
import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/core/api/session_expired_signal.dart';
import 'package:relaxplan/core/config/app_config.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/error/api_error_kind.dart';
import 'package:relaxplan/core/error/api_exception.dart';
import 'package:relaxplan/core/error/error_mapper.dart';
import 'package:relaxplan/core/storage/token_storage.dart';
import 'package:relaxplan/core/texts/app_texts.dart';

/// Klien HTTP untuk API `/api/v1` milik sendiri (RULE-P030).
///
/// Hanya dipakai repository dan `SyncEngine` (RULE-P022). Perilaku:
/// - sukses mengembalikan isi `data` (objek JSON) dari `{ "data": {...} }`;
///   badan kosong (204) menjadi objek kosong;
/// - semua kegagalan dilempar sebagai [ApiException] yang aman ditampilkan;
/// - tanpa percobaan ulang otomatis (RULE-P044);
/// - tanpa pencatatan permintaan atau respons (RULE-P040).
class ApiClient {
  ApiClient._(this._dio);

  /// Membuat klien dengan interceptor header dan token.
  ///
  /// [httpClientAdapter] hanya untuk pengujian.
  factory ApiClient.create({
    required AppConfig config,
    required TokenStorage tokenStorage,
    required SessionExpiredSignal sessionExpired,
    required Future<String> Function() loadAppVersion,
    HttpClientAdapter? httpClientAdapter,
  }) {
    final Dio dio = Dio(
      BaseOptions(
        baseUrl: config.apiBaseUrl.toString(),
        connectTimeout: AppConstants.apiConnectTimeout,
        sendTimeout: AppConstants.apiRequestTimeout,
        receiveTimeout: AppConstants.apiRequestTimeout,
        responseType: ResponseType.json,
        contentType: Headers.jsonContentType,
        headers: <String, Object>{
          'Accept': Headers.jsonContentType,
          'X-App-Id': AppConstants.appId,
        },
      ),
    );
    if (httpClientAdapter != null) {
      dio.httpClientAdapter = httpClientAdapter;
    }
    dio.interceptors
      ..add(AppHeadersInterceptor(loadAppVersion: loadAppVersion))
      ..add(
        AuthInterceptor(
          tokenStorage: tokenStorage,
          sessionExpired: sessionExpired,
        ),
      );
    return ApiClient._(dio);
  }

  final Dio _dio;

  /// [withAuth] `false` untuk rute tanpa token (konfigurasi publik).
  /// [receiveTimeout] menggantikan batas waktu umum untuk satu permintaan.
  Future<JsonMap> get(
    String path, {
    Map<String, Object?>? query,
    bool withAuth = true,
    Duration? receiveTimeout,
  }) {
    return _send(
      'GET',
      path,
      query: query,
      withAuth: withAuth,
      receiveTimeout: receiveTimeout,
    );
  }

  Future<JsonMap> post(
    String path, {
    Object? body,
    bool withAuth = true,
    Duration? receiveTimeout,
  }) {
    return _send(
      'POST',
      path,
      body: body,
      withAuth: withAuth,
      receiveTimeout: receiveTimeout,
    );
  }

  Future<JsonMap> delete(
    String path, {
    Object? body,
    bool withAuth = true,
    Duration? receiveTimeout,
  }) {
    return _send(
      'DELETE',
      path,
      body: body,
      withAuth: withAuth,
      receiveTimeout: receiveTimeout,
    );
  }

  /// Mengunggah satu berkas sebagai `multipart/form-data` (API-P004).
  /// [fields] ikut sebagai kolom teks. Isi dan nama berkas tidak dicatat di
  /// log (RULE-P040).
  Future<JsonMap> upload(
    String path, {
    required Map<String, String> fields,
    required String fileField,
    required String filePath,
    required String fileName,
    Duration? timeout,
  }) async {
    final Response<Object?> response;
    try {
      final FormData form = FormData.fromMap(<String, Object>{
        ...fields,
        fileField: await MultipartFile.fromFile(filePath, filename: fileName),
      });
      response = await _dio.request<Object?>(
        path,
        data: form,
        options: Options(
          method: 'POST',
          contentType: Headers.multipartFormDataContentType,
          sendTimeout: timeout,
          receiveTimeout: timeout,
          extra: <String, Object?>{AuthInterceptor.skipAuthKey: false},
        ),
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
    return _unwrap(response);
  }

  /// Mengunduh isi berkas mentah (API-P005). Kegagalan dipetakan dari status
  /// HTTP karena badan galat tidak dibaca pada unduhan biner.
  Future<List<int>> getBytes(String path, {Duration? timeout}) async {
    final Response<List<int>> response;
    try {
      response = await _dio.request<List<int>>(
        path,
        options: Options(
          method: 'GET',
          responseType: ResponseType.bytes,
          receiveTimeout: timeout,
          extra: <String, Object?>{AuthInterceptor.skipAuthKey: false},
        ),
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
    final List<int>? bytes = response.data;
    if (bytes == null) {
      throw const ApiException(
        kind: ApiErrorKind.invalidResponse,
        message: AppTexts.errorGeneric,
      );
    }
    return bytes;
  }

  Future<JsonMap> _send(
    String method,
    String path, {
    Object? body,
    Map<String, Object?>? query,
    required bool withAuth,
    Duration? receiveTimeout,
  }) async {
    final Response<Object?> response;
    try {
      response = await _dio.request<Object?>(
        path,
        data: body,
        queryParameters: _withoutNulls(query),
        options: Options(
          method: method,
          receiveTimeout: receiveTimeout,
          extra: <String, Object?>{AuthInterceptor.skipAuthKey: !withAuth},
        ),
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
    return _unwrap(response);
  }

  static Map<String, Object>? _withoutNulls(Map<String, Object?>? query) {
    if (query == null) {
      return null;
    }
    final Map<String, Object> result = <String, Object>{};
    query.forEach((String key, Object? value) {
      if (value != null) {
        result[key] = value;
      }
    });
    return result.isEmpty ? null : result;
  }

  static JsonMap _unwrap(Response<Object?> response) {
    final Object? body = response.data;
    if (body == null || (body is String && body.isEmpty)) {
      return <String, Object?>{};
    }
    if (body is Map<String, Object?>) {
      final Object? data = body['data'];
      if (data == null) {
        return <String, Object?>{};
      }
      if (data is Map<String, Object?>) {
        return data;
      }
    }
    throw const ApiException(
      kind: ApiErrorKind.invalidResponse,
      message: AppTexts.errorGeneric,
    );
  }
}
