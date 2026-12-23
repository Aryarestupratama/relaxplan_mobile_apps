import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/core/db/app_database.dart';

/// Entitas yang disinkron. [wireName] adalah nama pada kontrak API-P001 dan
/// API-P002 sekaligus nilai kolom `outbox.entity`; `name` Dart tidak boleh
/// dipakai untuk itu (`focusSession` dikirim sebagai `focus_session`).
enum SyncEntity {
  category('category'),
  plan('plan'),
  task('task'),
  subtask('subtask'),
  settings('settings'),
  focusSession('focus_session'),
  note('note'),

  /// Tautan lampiran: entitas sinkron penuh (TASK-P100).
  link('link'),

  /// Metadata lampiran berkas: hanya dibaca lewat pull. Berkasnya naik dan
  /// turun lewat API-P004 sampai P006, jadi tidak pernah masuk antrean.
  attachment('attachment'),

  /// Catatan tidur manual (TASK-P122, FR-P035).
  sleepLog('sleep_log'),

  /// Pengingat acara (TASK-P159, FR-P055).
  eventReminder('event_reminder');

  const SyncEntity(this.wireName);

  final String wireName;

  /// Entitas menurut nama kontrak, atau `null` bila klien belum
  /// mengenalnya.
  static SyncEntity? fromWire(String? wireName) {
    for (final SyncEntity entity in values) {
      if (entity.wireName == wireName) {
        return entity;
      }
    }
    return null;
  }
}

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
            entity: entity.wireName,
            op: op.name,
            entityId: entityId,
            payloadJson: jsonEncode(data ?? <String, Object?>{}),
            createdAt: _clock().toUtc().toIso8601String(),
          ),
        );
  }

  /// Kunci gabungan `entitas:id` untuk membandingkan antrean dengan baris.
  static String keyOf(String entity, String entityId) => '$entity:$entityId';

  /// Jumlah mutasi yang menunggu dikirim (memicu sinkron setelah mutasi).
  Stream<int> watchPendingCount() {
    final Expression<int> count = _db.outboxEntries.mutationId.count();
    return (_db.selectOnly(_db.outboxEntries)
          ..addColumns(<Expression<Object>>[count])
          ..where(_db.outboxEntries.status.equals(OutboxStatus.pending)))
        .map((TypedResult row) => row.read(count) ?? 0)
        .watchSingle();
  }

  /// Kunci baris yang masih punya mutasi menunggu. Pull tidak boleh menimpa
  /// baris ini (perubahan lokal lebih baru; penulis terakhir menang saat
  /// kirim).
  Future<Set<String>> pendingKeys() => _keysWithStatus(OutboxStatus.pending);

  /// Kunci baris yang mutasinya ditolak server (menunggu dipulihkan).
  Future<Set<String>> failedKeys() => _keysWithStatus(OutboxStatus.failed);

  Future<Set<String>> _keysWithStatus(String status) async {
    final List<OutboxEntry> rows = await (_db.select(
      _db.outboxEntries,
    )..where((o) => o.status.equals(status))).get();
    return <String>{
      for (final OutboxEntry row in rows) keyOf(row.entity, row.entityId),
    };
  }

  /// Membuang mutasi yang sudah diterapkan server.
  Future<void> remove(String mutationId) async {
    await (_db.delete(
      _db.outboxEntries,
    )..where((o) => o.mutationId.equals(mutationId))).go();
  }

  /// Menandai mutasi ditolak server. Hanya kode galat yang disimpan, tanpa
  /// pesan (RULE-P040).
  Future<void> markFailed(String mutationId, String code) async {
    await (_db.update(
      _db.outboxEntries,
    )..where((o) => o.mutationId.equals(mutationId))).write(
      OutboxEntriesCompanion(
        status: const Value(OutboxStatus.failed),
        lastErrorCode: Value(code),
      ),
    );
  }

  /// Membuang mutasi yang ditolak setelah barisnya dipulihkan dari server.
  /// Mengembalikan jumlah yang dibuang.
  Future<int> deleteFailed() {
    return (_db.delete(
      _db.outboxEntries,
    )..where((o) => o.status.equals(OutboxStatus.failed))).go();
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
