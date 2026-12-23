import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:relaxplan/core/api/api_client.dart';
import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/error/api_error_kind.dart';
import 'package:relaxplan/core/error/api_exception.dart';
import 'package:relaxplan/core/sync/attachment_uploader.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/core/sync/pull_applier.dart';
import 'package:relaxplan/core/sync/sync_batcher.dart';
import 'package:relaxplan/core/sync/sync_report.dart';
import 'package:relaxplan/core/sync/sync_state_store.dart';

/// Jalur sinkron dua arah (Architecture 5.1, 6.1): kirim antrean `outbox`
/// (API-P002), lalu tarik perubahan server (API-P001) dengan kursor buram.
///
/// Hanya class ini (bersama repository) yang memanggil API sinkron
/// (RULE-P022). Aturan penting:
/// - tidak ada pengulangan otomatis (RULE-P044): satu putaran = satu
///   percobaan; pemicu ada di `SyncController`;
/// - mutasi ditolak server tidak diulang (RULE-P035): ditandai `failed`,
///   barisnya dipulihkan dari server lewat tarik penuh, lalu dibuang;
/// - isi tugas dan catatan tidak pernah dicatat di log (RULE-P040).
class SyncEngine {
  SyncEngine({
    required this._api,
    required this._db,
    required this._outbox,
    required this._state,
    required this._applier,
    required this._clock,
    this.onRemoteChanges,
    this.uploader,
  });

  static const String _pullPath = '/relaxplan/sync/pull';
  static const String _pushPath = '/relaxplan/sync/push';

  final ApiClient _api;
  final AppDatabase _db;
  final Outbox _outbox;
  final SyncStateStore _state;
  final PullApplier _applier;
  final DateTime Function() _clock;

  /// Dipanggil setelah pull mengubah data lokal; dipakai untuk
  /// `ReminderScheduler.replan()` (Architecture 6.1 langkah 3).
  final Future<void> Function()? onRemoteChanges;

  /// Mengunggah dan menghapus lampiran berkas setelah mutasi terkirim (tugas
  /// atau catatan pemiliknya harus sudah ada di server) dan sebelum tarik
  /// (TASK-P100). `null` pada pengujian yang tidak memakai lampiran.
  final AttachmentUploader? uploader;

  Future<SyncReport>? _running;
  bool _again = false;

  /// Menjalankan satu putaran sinkron. Panggilan saat putaran sedang
  /// berjalan bergabung ke putaran itu; bila ada perubahan masuk di
  /// tengah jalan, satu putaran lanjutan dijalankan setelahnya.
  Future<SyncReport> sync() {
    final Future<SyncReport>? running = _running;
    if (running != null) {
      _again = true;
      return running;
    }
    final Future<SyncReport> run = _runWithFollowUp();
    _running = run;
    return run.whenComplete(() => _running = null);
  }

  Future<SyncReport> _runWithFollowUp() async {
    SyncReport report = await _runOnce();
    while (_again && report.isSynced) {
      _again = false;
      report = report.followedBy(await _runOnce());
    }
    _again = false;
    return report;
  }

  Future<SyncReport> _runOnce() async {
    try {
      final int pushed = await _push();
      await uploader?.run();
      final _PullResult pulled = await _pull();
      await _state.setLastSyncedAt(_clock().toUtc().toIso8601String());
      if (pulled.written > 0) {
        await _notifyRemoteChanges();
      }
      return SyncReport(
        outcome: SyncOutcome.synced,
        pushed: pushed,
        pulled: pulled.written,
        rejected: pulled.recoveredRejected,
      );
    } on ApiException catch (error) {
      return _reportFor(error);
    }
  }

  SyncReport _reportFor(ApiException error) {
    switch (error.kind) {
      case ApiErrorKind.offline:
      case ApiErrorKind.timeout:
        return const SyncReport(outcome: SyncOutcome.offline);
      case ApiErrorKind.rateLimited:
        return SyncReport(
          outcome: SyncOutcome.rateLimited,
          retryAfter:
              error.retryAfter ?? AppConstants.syncRateLimitFallbackWait,
        );
      case ApiErrorKind.unauthenticated:
        return const SyncReport(outcome: SyncOutcome.sessionEnded);
      case ApiErrorKind.accountInactive:
      case ApiErrorKind.unverified:
      case ApiErrorKind.forbidden:
      case ApiErrorKind.consentRequired:
        return SyncReport(outcome: SyncOutcome.blocked, error: error);
      case ApiErrorKind.notFound:
      case ApiErrorKind.validation:
      case ApiErrorKind.payloadTooLarge:
      case ApiErrorKind.cursorExpired:
      case ApiErrorKind.serviceUnavailable:
      case ApiErrorKind.server:
      case ApiErrorKind.invalidResponse:
      case ApiErrorKind.unknown:
        return const SyncReport(outcome: SyncOutcome.failed);
    }
  }

  Future<void> _notifyRemoteChanges() async {
    final Future<void> Function()? hook = onRemoteChanges;
    if (hook == null) {
      return;
    }
    try {
      await hook();
    } on Exception {
      // Pengingat gagal dijadwal ulang tidak boleh membatalkan sinkron.
    }
  }

  // ---------------------------------------------------------------- push

  /// Mengirim seluruh antrean menurut urutan `seq` (induk lebih dulu karena
  /// urutan pembuatan), paket demi paket. Mengembalikan jumlah mutasi yang
  /// diterima server.
  Future<int> _push() async {
    final List<OutboxEntry> queue = await _outbox.pending();
    if (queue.isEmpty) {
      return 0;
    }
    final String deviceId = await _state.deviceId();
    final List<_Item> items = <_Item>[
      for (final OutboxEntry entry in queue) _Item.of(entry),
    ];
    int accepted = 0;
    int index = 0;
    while (index < items.length) {
      final int take = SyncBatcher.takeCount(
        <int>[for (final _Item item in items.skip(index)) item.bytes],
        maxCount: AppConstants.fallbackSyncPushMaxMutations,
        maxBytes: AppConstants.syncPushBodyBudgetBytes,
      );
      accepted += await _pushBatch(
        deviceId,
        items.sublist(index, index + take),
      );
      index += take;
    }
    return accepted;
  }

  Future<int> _pushBatch(String deviceId, List<_Item> batch) async {
    final JsonMap response;
    try {
      response = await _api.post(
        _pushPath,
        body: <String, Object?>{
          'device_id': deviceId,
          'mutations': <Object?>[for (final _Item item in batch) item.wire],
        },
      );
    } on ApiException catch (error) {
      // Hanya galat yang bisa dikaitkan ke mutasi tertentu yang boleh
      // memisahkan paket. Galat amplop (mis. `device_id`) bukan salah satu
      // mutasi: antrean dibiarkan utuh dan putaran gagal (jangan sampai
      // seluruh antrean ditandai ditolak).
      final bool splittable =
          error.kind == ApiErrorKind.payloadTooLarge ||
          (error.kind == ApiErrorKind.validation &&
              error.fieldErrors.keys.any(
                (String key) => key.startsWith('mutations.'),
              ));
      if (!splittable) {
        rethrow;
      }
      if (batch.length > 1) {
        // Bagi dua agar mutasi yang sehat tetap terkirim.
        final int half = batch.length ~/ 2;
        final int first = await _pushBatch(deviceId, batch.sublist(0, half));
        final int second = await _pushBatch(deviceId, batch.sublist(half));
        return first + second;
      }
      await _outbox.markFailed(
        batch.single.entry.mutationId,
        error.code ?? error.kind.name,
      );
      return 0;
    }
    return _handleResults(batch, response['results']);
  }

  Future<int> _handleResults(List<_Item> batch, Object? rawResults) async {
    final Map<String, JsonMap> byMutation = <String, JsonMap>{};
    if (rawResults is List<Object?>) {
      for (final Object? result in rawResults) {
        if (result is Map<String, Object?>) {
          final Object? id = result['mutation_id'];
          if (id is String) {
            byMutation[id.toLowerCase()] = result;
          }
        }
      }
    }
    int accepted = 0;
    await _db.transaction(() async {
      for (final _Item item in batch) {
        final JsonMap? result = byMutation[item.entry.mutationId.toLowerCase()];
        if (result == null) {
          // Tidak dijawab: biarkan menunggu pada putaran berikutnya.
          continue;
        }
        final Object? status = result['status'];
        if (status == 'applied' || status == 'duplicate') {
          accepted++;
          await _onAccepted(item.entry, result['updated_at']);
        } else if (status == 'rejected') {
          await _outbox.markFailed(
            item.entry.mutationId,
            _errorCode(result['error']),
          );
        }
      }
    });
    return accepted;
  }

  static String _errorCode(Object? error) {
    if (error is Map<String, Object?>) {
      final Object? code = error['code'];
      if (code is String && code.isNotEmpty) {
        return code;
      }
    }
    return 'rejected';
  }

  /// Mutasi diterima: buang dari antrean. Bila tidak ada mutasi lanjutan
  /// untuk baris yang sama, samakan `updated_at` lokal dengan milik server
  /// (supaya pull berikutnya idempoten) dan, untuk hapus, buang baris
  /// tanda-hapus lokal (Architecture 6.1 langkah 5).
  Future<void> _onAccepted(OutboxEntry entry, Object? serverUpdatedAt) async {
    await _outbox.remove(entry.mutationId);
    final String key = Outbox.keyOf(entry.entity, entry.entityId);
    final Set<String> stillPending = await _outbox.pendingKeys();
    if (stillPending.contains(key)) {
      return;
    }
    final SyncEntity? entity = SyncEntity.fromWire(entry.entity);
    if (entity == null) {
      return;
    }
    if (entry.op == SyncOp.delete.name) {
      await _applier.removeRow(entity, entry.entityId);
      return;
    }
    if (serverUpdatedAt is String) {
      await _stamp(entity, entry.entityId, serverUpdatedAt);
    }
  }

  Future<void> _stamp(SyncEntity entity, String id, String updatedAt) async {
    switch (entity) {
      case SyncEntity.category:
        await (_db.update(_db.categories)..where((c) => c.id.equals(id))).write(
          CategoriesCompanion(updatedAt: Value(updatedAt)),
        );
      case SyncEntity.plan:
        await (_db.update(_db.plans)..where((p) => p.id.equals(id))).write(
          PlansCompanion(updatedAt: Value(updatedAt)),
        );
      case SyncEntity.task:
        await (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(
          TasksCompanion(updatedAt: Value(updatedAt)),
        );
      case SyncEntity.subtask:
        await (_db.update(_db.subtasks)..where((s) => s.id.equals(id))).write(
          SubtasksCompanion(updatedAt: Value(updatedAt)),
        );
      case SyncEntity.settings:
        await (_db.update(_db.userSettings)..where((s) => s.id.equals(id)))
            .write(UserSettingsCompanion(updatedAt: Value(updatedAt)));
      case SyncEntity.note:
        await (_db.update(_db.notes)..where((n) => n.id.equals(id))).write(
          NotesCompanion(updatedAt: Value(updatedAt)),
        );
      case SyncEntity.focusSession:
        await (_db.update(_db.focusSessions)..where((f) => f.id.equals(id)))
            .write(FocusSessionsCompanion(updatedAt: Value(updatedAt)));
      case SyncEntity.link:
        await (_db.update(_db.attachmentLinks)..where((l) => l.id.equals(id)))
            .write(AttachmentLinksCompanion(updatedAt: Value(updatedAt)));
      case SyncEntity.sleepLog:
        await (_db.update(_db.sleepLogs)..where((s) => s.id.equals(id))).write(
          SleepLogsCompanion(updatedAt: Value(updatedAt)),
        );
      case SyncEntity.eventReminder:
        await (_db.update(_db.eventReminders)..where((e) => e.id.equals(id)))
            .write(EventRemindersCompanion(updatedAt: Value(updatedAt)));
      case SyncEntity.attachment:
        // Hanya baca: tidak pernah ada mutasi `attachment` di antrean.
        break;
    }
  }

  // ---------------------------------------------------------------- pull

  /// Menarik perubahan sampai `has_more` false, satu transaksi per halaman
  /// (halaman dan kursornya ditulis bersama).
  ///
  /// - Kursor kedaluwarsa (410, atau 422 pada kolom `cursor`): kursor
  ///   dibuang dan tarik penuh dimulai ulang sekali. Baris dari server
  ///   menimpa baris lokal tanpa mutasi menunggu; baris lokal yang tidak
  ///   muncul tidak dihapus (OQ-P19).
  /// - Ada mutasi ditolak (`failed`): tarik penuh, baris itu dipulihkan dari
  ///   server; baris yang tidak ada di server dibuang; lalu mutasi `failed`
  ///   dibuang.
  Future<_PullResult> _pull() async {
    final Set<String> failedKeys = await _outbox.failedKeys();
    final bool recovering = failedKeys.isNotEmpty;
    String? cursor = recovering ? null : await _state.cursor();
    final Set<String> seen = <String>{};
    bool restarted = false;
    int written = 0;
    int pages = 0;
    bool finished = false;

    while (pages < AppConstants.syncMaxPullPages) {
      final JsonMap data;
      try {
        data = await _api.get(
          _pullPath,
          query: <String, Object?>{
            'cursor': cursor,
            'limit': AppConstants.syncPullPageLimit,
          },
        );
      } on ApiException catch (error) {
        if (cursor != null && !restarted && _isCursorProblem(error)) {
          restarted = true;
          cursor = null;
          seen.clear();
          await _state.clearCursor();
          continue;
        }
        rethrow;
      }

      final List<JsonMap> changes = _changesOf(data['changes']);
      final Object? nextRaw = data['next_cursor'];
      final String? next = nextRaw is String && nextRaw.isNotEmpty
          ? nextRaw
          : null;
      final bool hasMore = data['has_more'] == true;

      await _db.transaction(() async {
        final PullApplyResult result = await _applier.apply(
          changes,
          pendingKeys: await _outbox.pendingKeys(),
          forceKeys: failedKeys,
          seenKeys: recovering ? seen : null,
        );
        written += result.applied;
        if (next != null) {
          await _state.setCursor(next);
        }
      });

      cursor = next;
      pages++;
      if (!hasMore || next == null) {
        finished = true;
        break;
      }
    }

    int recovered = 0;
    if (recovering && finished) {
      recovered = await _finishRecovery(failedKeys, seen);
    }
    return _PullResult(written: written, recoveredRejected: recovered);
  }

  static bool _isCursorProblem(ApiException error) {
    return error.kind == ApiErrorKind.cursorExpired ||
        (error.kind == ApiErrorKind.validation &&
            error.fieldErrors.containsKey('cursor'));
  }

  static List<JsonMap> _changesOf(Object? raw) {
    if (raw is! List<Object?>) {
      return const <JsonMap>[];
    }
    return <JsonMap>[
      for (final Object? item in raw)
        if (item is Map<String, Object?>) item,
    ];
  }

  /// Baris yang mutasinya ditolak dan tidak ada di server (belum pernah
  /// diterima) dibuang dari lokal; lalu catatan `failed` dibuang.
  Future<int> _finishRecovery(Set<String> failedKeys, Set<String> seen) {
    return _db.transaction(() async {
      final Set<String> stillPending = await _outbox.pendingKeys();
      for (final String key in failedKeys) {
        if (seen.contains(key) || stillPending.contains(key)) {
          continue;
        }
        final int split = key.indexOf(':');
        final SyncEntity? entity = SyncEntity.fromWire(key.substring(0, split));
        if (entity != null) {
          await _applier.removeRow(entity, key.substring(split + 1));
        }
      }
      return _outbox.deleteFailed();
    });
  }
}

class _PullResult {
  const _PullResult({required this.written, required this.recoveredRejected});

  final int written;
  final int recoveredRejected;
}

/// Satu mutasi antrean beserta bentuk kirim dan ukurannya.
class _Item {
  _Item._(this.entry, this.wire, this.bytes);

  factory _Item.of(OutboxEntry entry) {
    final JsonMap wire = <String, Object?>{
      'mutation_id': entry.mutationId,
      'entity': entry.entity,
      'op': entry.op,
      'id': entry.entityId,
    };
    if (entry.op == SyncOp.upsert.name) {
      wire['data'] = jsonDecode(entry.payloadJson);
    }
    return _Item._(entry, wire, utf8.encode(jsonEncode(wire)).length);
  }

  final OutboxEntry entry;
  final JsonMap wire;
  final int bytes;
}
