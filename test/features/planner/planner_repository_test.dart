import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/api/api_client.dart';
import 'package:relaxplan/core/api/session_expired_signal.dart';
import 'package:relaxplan/core/config/app_config.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/config/app_flavor.dart';
import 'package:relaxplan/core/error/api_error_kind.dart';
import 'package:relaxplan/core/error/api_exception.dart';
import 'package:relaxplan/core/storage/token_storage.dart';
import 'package:relaxplan/features/planner/data/planner_repository.dart';
import 'package:relaxplan/features/planner/data/split_limits.dart';
import 'package:relaxplan/features/planner/data/split_request.dart';
import 'package:relaxplan/features/planner/data/split_result.dart';

class _Token implements TokenStorage {
  @override
  Future<String?> read() async => 'token-uji';

  @override
  Future<void> write(String value) async {}

  @override
  Future<void> clear() async {}
}

class _Adapter implements HttpClientAdapter {
  _Adapter(this._body);

  final Object _body;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(<String, Object?>{'data': _body}),
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

PlannerRepository _repository(_Adapter adapter) {
  return PlannerRepository(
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

const SplitRequest _request = SplitRequest(
  title: 'Laporan',
  categoryId: null,
  startDate: '2026-12-06',
  deadline: '2026-12-07',
  minutesPerDay: 60,
  skipWeekdays: <int>[],
  note: null,
);

void main() {
  test('split: rute, badan, batas waktu, dan hasil', () async {
    final _Adapter adapter = _Adapter(<String, Object?>{
      'method': 'even_spread',
      'ai_text': false,
      'total_days': 1,
      'items': <Object?>[
        <String, Object?>{
          'date': '2026-12-06',
          'portion_percent': 100,
          'minutes': 60,
          'title': 'Bagian 1 dari 1',
          'description': '',
        },
      ],
      'skipped': <Object?>[
        <String, Object?>{'date': '2026-12-07', 'reason': 'skip_weekday'},
      ],
      'remaining_today': 10,
    });

    final SplitResult result = await _repository(adapter).split(_request);

    final RequestOptions sent = adapter.requests.single;
    expect(sent.method, 'POST');
    expect(sent.path, '/relaxplan/split');
    expect(sent.data, _request.toJson());
    expect(sent.receiveTimeout, AppConstants.splitTimeout);
    expect(result.aiText, isFalse);
    expect(result.items.single.title, 'Bagian 1 dari 1');
    expect(result.skippedDates, <String>['2026-12-07']);
    expect(result.remainingToday, 10);
  });

  test('split: bentuk di luar kontrak menjadi galat respons', () async {
    await expectLater(
      _repository(_Adapter(<String, Object?>{'items': <Object?>[]}))
          .split(_request),
      throwsA(
        isA<ApiException>().having(
          (ApiException e) => e.kind,
          'kind',
          ApiErrorKind.invalidResponse,
        ),
      ),
    );
  });

  test('batas dibaca dari GET /config; yang hilang memakai cadangan', () async {
    final _Adapter adapter = _Adapter(<String, Object?>{
      'limits': <String, Object?>{
        'relaxplan': <String, Object?>{
          'split_max_days': 14,
          'split_note_max_chars': 200,
        },
      },
    });

    final SplitLimits limits = await _repository(adapter).fetchLimits();

    expect(adapter.requests.single.path, '/config');
    expect(limits.maxDays, 14);
    expect(limits.noteMaxChars, 200);
    expect(limits.titleMaxChars, SplitLimits.fallback.titleMaxChars);
  });
}
