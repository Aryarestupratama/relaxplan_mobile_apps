import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/features/focus/data/focus_session_draft.dart';
import 'package:relaxplan/features/focus/data/focus_session_repository.dart';
import 'package:relaxplan/features/focus/data/focus_values.dart';

/// Outbox yang selalu gagal, untuk menguji atomisitas transaksi.
class _FailingOutbox extends Outbox {
  _FailingOutbox(super.db, {required super.newId, required super.clock});

  @override
  Future<void> enqueue({
    required SyncEntity entity,
    required SyncOp op,
    required String entityId,
    Map<String, Object?>? data,
  }) {
    throw StateError('antrean gagal');
  }
}

void main() {
  late AppDatabase db;
  late Outbox outbox;
  late FocusSessionRepository repo;
  final DateTime now = DateTime.utc(2026, 12, 6, 9, 30);
  final DateTime start = DateTime.utc(2026, 12, 6, 9);

  setUp(() {
    int counter = 0;
    db = AppDatabase(NativeDatabase.memory());
    outbox = Outbox(db, newId: () => 'm-${++counter}', clock: () => now);
    repo = FocusSessionRepository(
      db,
      outbox,
      newId: () => 'f-${++counter}',
      clock: () => now,
    );
  });
  tearDown(() => db.close());

  Future<FocusSession> onlySession() => db.select(db.focusSessions).getSingle();

  test('record menulis baris lokal dan satu mutasi upsert', () async {
    final String id = await repo.record(
      FocusSessionDraft(
        kind: FocusKind.focus,
        plannedSeconds: 1500,
        actualSeconds: 1500,
        startedAt: start,
        endedAt: start.add(const Duration(minutes: 25)),
        taskId: 'task-1',
        completed: true,
      ),
    );

    final FocusSession row = await onlySession();
    expect(row.id, id);
    expect(row.kind, 'focus');
    expect(row.plannedSeconds, 1500);
    expect(row.actualSeconds, 1500);
    expect(row.startedAt, '2026-12-06T09:00:00.000Z');
    expect(row.endedAt, '2026-12-06T09:25:00.000Z');
    expect(row.taskId, 'task-1');
    expect(row.completed, isTrue);
    expect(row.createdAt, '2026-12-06T09:30:00.000Z');
    expect(row.updatedAt, '2026-12-06T09:30:00.000Z');

    final OutboxEntry entry = (await outbox.pending()).single;
    expect(entry.entity, 'focus_session');
    expect(entry.op, 'upsert');
    expect(entry.entityId, id);
    final Map<String, Object?> payload =
        jsonDecode(entry.payloadJson) as Map<String, Object?>;
    expect(payload['task_id'], 'task-1');
    expect(payload['kind'], 'focus');
    expect(payload['planned_seconds'], 1500);
    expect(payload['actual_seconds'], 1500);
    expect(payload['started_at'], '2026-12-06T09:00:00.000Z');
    expect(payload['ended_at'], '2026-12-06T09:25:00.000Z');
    expect(payload['completed'], isTrue);
  });

  test('sesi tanpa tugas dan dihentikan lebih awal', () async {
    await repo.record(
      FocusSessionDraft(
        kind: FocusKind.shortBreak,
        plannedSeconds: 300,
        actualSeconds: 120,
        startedAt: start,
        endedAt: start.add(const Duration(minutes: 2)),
      ),
    );
    final FocusSession row = await onlySession();
    expect(row.taskId, isNull);
    expect(row.completed, isFalse);
    expect(row.kind, 'short_break');
  });

  test('waktu dalam zona lokal disimpan sebagai UTC', () async {
    await repo.record(
      FocusSessionDraft(
        kind: FocusKind.focus,
        plannedSeconds: 60,
        actualSeconds: 60,
        startedAt: DateTime(2026, 12, 6, 16),
        endedAt: DateTime(2026, 12, 6, 16, 1),
      ),
    );
    final FocusSession row = await onlySession();
    expect(row.startedAt.endsWith('Z'), isTrue);
    expect(row.endedAt.endsWith('Z'), isTrue);
  });

  test(
    'waktu selesai sebelum waktu mulai disamakan dengan waktu mulai',
    () async {
      await repo.record(
        FocusSessionDraft(
          kind: FocusKind.focus,
          plannedSeconds: 1500,
          actualSeconds: 0,
          startedAt: start,
          endedAt: start.subtract(const Duration(minutes: 5)),
        ),
      );
      final FocusSession row = await onlySession();
      expect(row.endedAt, row.startedAt);
    },
  );

  test('detik dibatasi ke rentang yang diterima server', () async {
    await repo.record(
      FocusSessionDraft(
        kind: FocusKind.focus,
        plannedSeconds: 0,
        actualSeconds: -10,
        startedAt: start,
        endedAt: start,
      ),
    );
    await repo.record(
      FocusSessionDraft(
        kind: FocusKind.focus,
        plannedSeconds: AppConstants.fallbackFocusMaxSeconds + 1,
        actualSeconds: AppConstants.fallbackFocusMaxSeconds + 1,
        startedAt: start,
        endedAt: start,
      ),
    );
    final List<FocusSession> rows = await db.select(db.focusSessions).get()
      ..sort((FocusSession a, FocusSession b) => a.id.compareTo(b.id));
    expect(rows[0].plannedSeconds, 1);
    expect(rows[0].actualSeconds, 0);
    expect(rows[1].plannedSeconds, AppConstants.fallbackFocusMaxSeconds);
    expect(rows[1].actualSeconds, AppConstants.fallbackFocusMaxSeconds);
  });

  test(
    'kind tidak dikenal adalah ArgumentError dan tidak menulis apa pun',
    () async {
      await expectLater(
        repo.record(
          FocusSessionDraft(
            kind: 'napping',
            plannedSeconds: 60,
            actualSeconds: 60,
            startedAt: start,
            endedAt: start,
          ),
        ),
        throwsArgumentError,
      );
      expect(await db.select(db.focusSessions).get(), isEmpty);
      expect(await outbox.pending(), isEmpty);
    },
  );

  test('gagal menulis antrean membatalkan tulis lokal (RULE-P034)', () async {
    final FocusSessionRepository failing = FocusSessionRepository(
      db,
      _FailingOutbox(db, newId: () => 'x', clock: () => now),
      newId: () => 'f-x',
      clock: () => now,
    );
    await expectLater(
      failing.record(
        FocusSessionDraft(
          kind: FocusKind.focus,
          plannedSeconds: 60,
          actualSeconds: 60,
          startedAt: start,
          endedAt: start,
        ),
      ),
      throwsA(isA<StateError>()),
    );
    expect(await db.select(db.focusSessions).get(), isEmpty);
  });
}
