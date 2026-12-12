import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/api/api_client.dart';
import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/core/api/session_expired_signal.dart';
import 'package:relaxplan/core/config/app_config.dart';
import 'package:relaxplan/core/config/app_flavor.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/storage/token_storage.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/core/sync/pull_applier.dart';
import 'package:relaxplan/core/sync/sync_engine.dart';
import 'package:relaxplan/core/sync/sync_report.dart';
import 'package:relaxplan/core/sync/sync_state_store.dart';
import 'package:relaxplan/features/focus/data/focus_session_draft.dart';
import 'package:relaxplan/features/focus/data/focus_session_repository.dart';
import 'package:relaxplan/features/focus/data/focus_values.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/data/task_repository.dart';

class _Token implements TokenStorage {
  @override
  Future<String?> read() async => 'token';

  @override
  Future<void> write(String value) async {}

  @override
  Future<void> clear() async {}
}

typedef _Handler = ResponseBody Function(RequestOptions options);

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);

  _Handler handler;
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

ResponseBody _json(Object body, {int status = 200}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );
}

ResponseBody _error(String code, int status) => _json(<String, Object?>{
  'error': <String, Object?>{'code': code, 'message': 'pesan'},
}, status: status);

JsonMap _emptyPull() => <String, Object?>{
  'data': <String, Object?>{
    'changes': <Object?>[],
    'next_cursor': null,
    'has_more': false,
    'server_time': '2026-12-06T09:00:00Z',
  },
};

void main() {
  late AppDatabase db;
  late Outbox outbox;
  late TaskRepository tasks;
  late _Adapter adapter;
  late SyncEngine engine;
  late SyncStateStore state;
  int counter = 0;
  final DateTime now = DateTime.utc(2026, 12, 6, 9);

  setUp(() {
    counter = 0;
    db = AppDatabase(NativeDatabase.memory());
    outbox = Outbox(db, newId: () => 'm-${++counter}', clock: () => now);
    tasks = TaskRepository(
      db,
      outbox,
      newId: () => 'id-${++counter}',
      clock: () => now,
    );
    state = SyncStateStore(db, newId: () => 'device-1');
    adapter = _Adapter((_) => _json(_emptyPull()));
    final ApiClient api = ApiClient.create(
      config: AppConfig.parse(
        flavor: AppFlavor.dev,
        rawBaseUrl: 'http://10.0.2.2:8000',
      ),
      tokenStorage: _Token(),
      sessionExpired: SessionExpiredSignal(),
      loadAppVersion: () async => '0.1.0',
      httpClientAdapter: adapter,
    );
    engine = SyncEngine(
      api: api,
      db: db,
      outbox: outbox,
      state: state,
      applier: PullApplier(db),
      clock: () => now,
    );
  });
  tearDown(() => db.close());

  Map<String, Object?> pushBody(RequestOptions o) =>
      o.data as Map<String, Object?>;

  test('antrean kosong: hanya tarik, kursor tersimpan', () async {
    adapter.handler = (o) => _json(<String, Object?>{
      'data': <String, Object?>{
        'changes': <Object?>[],
        'next_cursor': 'abc',
        'has_more': false,
        'server_time': 'x',
      },
    });
    final SyncReport r = await engine.sync();
    expect(r.outcome, SyncOutcome.synced);
    expect(adapter.requests.single.path, '/relaxplan/sync/pull');
    expect(await state.cursor(), 'abc');
  });

  test(
    'kirim lalu tarik; applied membuang antrean dan memberi cap server',
    () async {
      final String id = await tasks.create(const TaskDraft(title: 'Tugas'));
      adapter.handler = (o) {
        if (o.path.endsWith('/push')) {
          final List<Object?> muts = pushBody(o)['mutations']! as List<Object?>;
          final Map<String, Object?> m = muts.single! as Map<String, Object?>;
          return _json(<String, Object?>{
            'data': <String, Object?>{
              'results': <Object?>[
                <String, Object?>{
                  'mutation_id': m['mutation_id'],
                  'status': 'applied',
                  'entity': 'task',
                  'id': id,
                  'updated_at': '2026-12-06T09:00:01.123456Z',
                  'error': null,
                },
              ],
            },
          });
        }
        return _json(_emptyPull());
      };
      final SyncReport r = await engine.sync();
      expect(r.outcome, SyncOutcome.synced);
      expect(r.pushed, 1);
      expect(await outbox.pending(), isEmpty);
      final Task task = await (db.select(db.tasks)).getSingle();
      expect(task.updatedAt, '2026-12-06T09:00:01.123456Z');
      expect(pushBody(adapter.requests.first)['device_id'], 'device-1');
    },
  );

  test('hapus yang diterapkan membuang baris lokal bertanda hapus', () async {
    final String id = await tasks.create(const TaskDraft(title: 'Tugas'));
    await tasks.delete(id);
    adapter.handler = (o) {
      if (o.path.endsWith('/push')) {
        final List<Object?> muts = pushBody(o)['mutations']! as List<Object?>;
        return _json(<String, Object?>{
          'data': <String, Object?>{
            'results': <Object?>[
              for (final Object? m in muts)
                <String, Object?>{
                  'mutation_id': (m! as Map<String, Object?>)['mutation_id'],
                  'status': 'applied',
                  'entity': 'task',
                  'id': id,
                  'updated_at': '2026-12-06T09:00:01.000000Z',
                  'error': null,
                },
            ],
          },
        });
      }
      return _json(_emptyPull());
    };
    await engine.sync();
    expect(await db.select(db.tasks).get(), isEmpty);
    expect(await outbox.pending(), isEmpty);
  });

  test(
    'ditolak: ditandai failed, dipulihkan lewat tarik penuh, lalu dibuang',
    () async {
      final String id = await tasks.create(const TaskDraft(title: 'Tugas'));
      adapter.handler = (o) {
        if (o.path.endsWith('/push')) {
          final List<Object?> muts = pushBody(o)['mutations']! as List<Object?>;
          return _json(<String, Object?>{
            'data': <String, Object?>{
              'results': <Object?>[
                <String, Object?>{
                  'mutation_id':
                      (muts.single! as Map<String, Object?>)['mutation_id'],
                  'status': 'rejected',
                  'entity': 'task',
                  'id': id,
                  'updated_at': null,
                  'error': <String, Object?>{'code': 'validation_failed'},
                },
              ],
            },
          });
        }
        return _json(_emptyPull());
      };
      final SyncReport r = await engine.sync();
      expect(r.outcome, SyncOutcome.synced);
      expect(r.rejected, 1);
      // Server tidak punya baris itu: dibuang dari lokal.
      expect(await db.select(db.tasks).get(), isEmpty);
      expect(await db.select(db.outboxEntries).get(), isEmpty);
    },
  );

  test('offline: antrean tetap', () async {
    await tasks.create(const TaskDraft(title: 'Tugas'));
    adapter.handler = (o) => throw DioException(
      requestOptions: o,
      type: DioExceptionType.connectionError,
    );
    final SyncReport r = await engine.sync();
    expect(r.outcome, SyncOutcome.offline);
    expect(await outbox.pending(), hasLength(1));
  });

  test('429 membawa retryAfter dan tidak diulang', () async {
    await tasks.create(const TaskDraft(title: 'Tugas'));
    adapter.handler = (o) => _error('rate_limited', 429);
    final SyncReport r = await engine.sync();
    expect(r.outcome, SyncOutcome.rateLimited);
    expect(r.retryAfter, isNotNull);
    expect(adapter.requests, hasLength(1));
    expect(await outbox.pending(), hasLength(1));
  });

  test('kursor kedaluwarsa (410): tarik penuh sekali dari awal', () async {
    await state.setCursor('lama');
    int pulls = 0;
    adapter.handler = (o) {
      pulls++;
      if (o.queryParameters['cursor'] == 'lama') {
        return _error('cursor_expired', 410);
      }
      return _json(_emptyPull());
    };
    final SyncReport r = await engine.sync();
    expect(r.outcome, SyncOutcome.synced);
    expect(pulls, 2);
    expect(
      adapter.requests.last.queryParameters.containsKey('cursor'),
      isFalse,
    );
  });

  test(
    'galat amplop 422 (bukan per mutasi) tidak menandai antrean ditolak',
    () async {
      await tasks.create(const TaskDraft(title: 'Tugas'));
      adapter.handler = (o) => _json(<String, Object?>{
        'error': <String, Object?>{
          'code': 'validation_failed',
          'message': 'x',
          'errors': <String, Object?>{
            'device_id': <Object?>['salah'],
          },
        },
      }, status: 422);
      final SyncReport r = await engine.sync();
      expect(r.outcome, SyncOutcome.failed);
      expect(await outbox.pending(), hasLength(1));
    },
  );

  test('pull mengikuti has_more dan menerapkan tiap halaman', () async {
    int page = 0;
    adapter.handler = (o) {
      page++;
      return _json(<String, Object?>{
        'data': <String, Object?>{
          'changes': <Object?>[
            <String, Object?>{
              'entity': 'task',
              'id': 'srv-$page',
              'deleted': false,
              'updated_at': '2026-12-06T09:00:0$page.000000Z',
              'data': <String, Object?>{'title': 'Halaman $page'},
            },
          ],
          'next_cursor': 'c$page',
          'has_more': page < 2,
          'server_time': 'x',
        },
      });
    };
    final SyncReport r = await engine.sync();
    expect(r.pulled, 2);
    expect(await db.select(db.tasks).get(), hasLength(2));
    expect(await state.cursor(), 'c2');
  });

  test(
    'sesi fokus dikirim sebagai focus_session dan diberi cap server',
    () async {
      final FocusSessionRepository focus = FocusSessionRepository(
        db,
        outbox,
        newId: () => 'focus-${++counter}',
        clock: () => now,
      );
      final String id = await focus.record(
        FocusSessionDraft(
          kind: FocusKind.focus,
          plannedSeconds: 1500,
          actualSeconds: 1480,
          startedAt: DateTime.utc(2026, 12, 6, 8),
          endedAt: DateTime.utc(2026, 12, 6, 8, 24, 40),
        ),
      );
      adapter.handler = (o) {
        if (o.path.endsWith('/push')) {
          final List<Object?> muts = pushBody(o)['mutations']! as List<Object?>;
          final Map<String, Object?> m = muts.single! as Map<String, Object?>;
          expect(m['entity'], 'focus_session');
          expect(m['op'], 'upsert');
          final Map<String, Object?> data = m['data']! as Map<String, Object?>;
          expect(data['kind'], 'focus');
          expect(data['planned_seconds'], 1500);
          expect(data['actual_seconds'], 1480);
          expect(data['started_at'], '2026-12-06T08:00:00.000Z');
          expect(data['ended_at'], '2026-12-06T08:24:40.000Z');
          expect(data['completed'], false);
          expect(data['task_id'], isNull);
          return _json(<String, Object?>{
            'data': <String, Object?>{
              'results': <Object?>[
                <String, Object?>{
                  'mutation_id': m['mutation_id'],
                  'status': 'applied',
                  'entity': 'focus_session',
                  'id': id,
                  'updated_at': '2026-12-06T09:00:02.000000Z',
                  'error': null,
                },
              ],
            },
          });
        }
        return _json(_emptyPull());
      };
      final SyncReport r = await engine.sync();
      expect(r.outcome, SyncOutcome.synced);
      expect(r.pushed, 1);
      expect(await outbox.pending(), isEmpty);
      final FocusSession row = await db.select(db.focusSessions).getSingle();
      expect(row.updatedAt, '2026-12-06T09:00:02.000000Z');
    },
  );
}
