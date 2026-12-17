import 'package:drift/drift.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/features/focus/data/focus_session_draft.dart';
import 'package:relaxplan/features/focus/data/focus_session_sync_mapper.dart';
import 'package:relaxplan/features/focus/data/focus_values.dart';

/// Pintu tulis sesi fokus (RULE-P022, RULE-P034).
///
/// Sesi hanya dicatat setelah berakhir atau dihentikan; timer yang sedang
/// berjalan tidak disimpan dan tidak disinkron (OQ-P36). Setiap tulis menulis
/// baris lokal dan baris `outbox` dalam satu transaksi.
///
/// Dipakai mulai TASK-P075 (timer Pomodoro).
class FocusSessionRepository {
  FocusSessionRepository(
    this._db,
    this._outbox, {
    required this._newId,
    required this._clock,
  });

  final AppDatabase _db;
  final Outbox _outbox;
  final String Function() _newId;
  final DateTime Function() _clock;

  /// Mencatat [draft] dan mengembalikan ID sesi.
  ///
  /// Nilai dirapikan agar tidak pernah ditolak server karena hal yang wajar
  /// terjadi di perangkat: waktu selesai yang mendahului waktu mulai (jam
  /// sistem diubah) disamakan dengan waktu mulai, dan detik dibatasi
  /// 1..batas (`planned`) dan 0..batas (`actual`). `kind` yang tidak dikenal
  /// adalah kesalahan program dan dilempar sebagai [ArgumentError].
  Future<String> record(FocusSessionDraft draft) async {
    if (!FocusKind.all.contains(draft.kind)) {
      throw ArgumentError.value(draft.kind, 'kind');
    }
    return _db.transaction(() async {
      final String id = _newId();
      final String now = _clock().toUtc().toIso8601String();
      final DateTime started = draft.startedAt.toUtc();
      final DateTime requestedEnd = draft.endedAt.toUtc();
      final DateTime ended = requestedEnd.isBefore(started)
          ? started
          : requestedEnd;
      await _db
          .into(_db.focusSessions)
          .insert(
            FocusSessionsCompanion.insert(
              id: id,
              taskId: Value(draft.taskId),
              kind: draft.kind,
              plannedSeconds: _bound(
                draft.plannedSeconds,
                1,
                AppConstants.fallbackFocusMaxSeconds,
              ),
              actualSeconds: _bound(
                draft.actualSeconds,
                0,
                AppConstants.fallbackFocusMaxSeconds,
              ),
              startedAt: started.toIso8601String(),
              endedAt: ended.toIso8601String(),
              completed: Value(draft.completed),
              createdAt: now,
              updatedAt: now,
            ),
          );
      final FocusSession row = await (_db.select(
        _db.focusSessions,
      )..where((f) => f.id.equals(id))).getSingle();
      await _outbox.enqueue(
        entity: SyncEntity.focusSession,
        op: SyncOp.upsert,
        entityId: id,
        data: focusSessionSyncData(row),
      );
      return id;
    });
  }

  /// Cap waktu mulai (UTC ISO-8601) semua sesi berjenis fokus.
  Stream<List<String>> watchFocusStartedAt() {
    final query = _db.select(
      _db.focusSessions,
    )..where((f) => f.kind.equals(FocusKind.focus) & f.isDeleted.equals(false));
    return query.map((FocusSession row) => row.startedAt).watch();
  }

  /// Semua sesi berjenis fokus (untuk Statistik).
  Stream<List<FocusSession>> watchFocusSessions() {
    final query = _db.select(
      _db.focusSessions,
    )..where((f) => f.kind.equals(FocusKind.focus) & f.isDeleted.equals(false));
    return query.watch();
  }

  static int _bound(int value, int min, int max) {
    if (value < min) {
      return min;
    }
    if (value > max) {
      return max;
    }
    return value;
  }
}
