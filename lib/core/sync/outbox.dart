import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/core/db/app_database.dart';

/// Entitas yang disinkron (nama sama dengan kontrak API-P002).
enum SyncEntity { category, plan, task, subtask, settings }

enum SyncOp { upsert, delete }

/// Status baris antrean.
abstract final class OutboxStatus {
  static const String pending = 'pending';
  static const String failed = 'failed';
}

/// Menulis mutasi ke tabel `outbox` (ENT-L01).
///
/// [enqueue] HARUS dipanggil di dalam `transaction` yang sama dengan tulis
/// lokalnya (RULE-P034); class ini sengaja tidak membuka transaksi sendiri.
class Outbox {
  Outbox(this._db, {required this._newId, required this._clock});

  final AppDatabase _db;
  final String Function() _newId;
  final DateTime Function() _clock;

  Future<void> enqueue({
    required SyncEntity entity,
    required SyncOp op,
    required String entityId,
    JsonMap? data,
  }) async {
    final Expression<int> maxSeq = _db.outboxEntries.seq.max();
    final TypedResult row = await (_db.selectOnly(
      _db.outboxEntries,
    )..addColumns(<Expression<Object>>[maxSeq])).getSingle();
    final int next = (row.read(maxSeq) ?? 0) + 1;

    await _db
        .into(_db.outboxEntries)
        .insert(
          OutboxEntriesCompanion.insert(
            mutationId: _newId(),
            seq: next,
            entity: entity.name,
            op: op.name,
            entityId: entityId,
            payloadJson: jsonEncode(data ?? <String, Object?>{}),
            createdAt: _clock().toUtc().toIso8601String(),
          ),
        );
  }

  /// Antrean menurut urutan kirim (hanya untuk `SyncEngine` dan tes).
  Future<List<OutboxEntry>> pending() {
    return (_db.select(_db.outboxEntries)
          ..where((o) => o.status.equals(OutboxStatus.pending))
          ..orderBy(<OrderClauseGenerator<$OutboxEntriesTable>>[
            (o) => OrderingTerm.asc(o.seq),
          ]))
        .get();
  }
}
