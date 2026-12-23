import 'package:drift/drift.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/events/data/event_reminder_sync_mapper.dart';

/// Pengingat acara (FR-P055). Tulis lokal dan antrean dalam satu transaksi
/// (RULE-P034).
class EventReminderRepository {
  EventReminderRepository(
    this._db,
    this._outbox, {
    required this._newId,
    required this._clock,
  });

  final AppDatabase _db;
  final Outbox _outbox;
  final String Function() _newId;
  final DateTime Function() _clock;

  /// Format `reminder_offsets` yang diterima server.
  static final RegExp _offsets = RegExp(r'^\d{1,4}(,\d{1,4}){0,9}$');

  /// Semua acara yang belum dihapus, urut tanggal lalu jam.
  Stream<List<EventReminder>> watchAll() => _live().watch();

  Future<List<EventReminder>> listAll() => _live().get();

  SimpleSelectStatement<$EventRemindersTable, EventReminder> _live() {
    return _db.select(_db.eventReminders)
      ..where((e) => e.isDeleted.equals(false))
      ..orderBy(<OrderClauseGenerator<$EventRemindersTable>>[
        (e) => OrderingTerm.asc(e.startsOn),
        (e) => OrderingTerm.asc(e.startsAt),
      ]);
  }

  /// Membuat acara ([id] kosong) atau mengubahnya; mengembalikan ID.
  /// Masukan tidak valid dilempar sebagai [ArgumentError] (UI memeriksa
  /// lebih dulu).
  Future<String> save({
    String? id,
    required String title,
    required String startsOn,
    String? startsAt,
    String? note,
    String? reminderOffsets,
    Value<String?> repeatRule = const Value<String?>.absent(),
  }) {
    final String name = title.trim();
    if (name.isEmpty ||
        name.runes.length > AppConstants.fallbackTitleMaxChars) {
      throw ArgumentError.value(title, 'title');
    }
    if (FloatingTime.parseDate(startsOn) == null) {
      throw ArgumentError.value(startsOn, 'startsOn');
    }
    if (startsAt != null && FloatingTime.parseTime(startsAt) == null) {
      throw ArgumentError.value(startsAt, 'startsAt');
    }
    if (reminderOffsets != null && !_offsets.hasMatch(reminderOffsets)) {
      throw ArgumentError.value(reminderOffsets, 'reminderOffsets');
    }
    final String? text = note?.trim();
    return _db.transaction(() async {
      final String now = _clock().toUtc().toIso8601String();
      final String eventId = id ?? _newId();
      final EventRemindersCompanion row = EventRemindersCompanion(
        title: Value(name),
        note: Value(text == null || text.isEmpty ? null : text),
        startsOn: Value(startsOn),
        startsAt: Value(startsAt),
        reminderOffsets: Value(reminderOffsets),
        repeatRule: repeatRule,
        updatedAt: Value(now),
      );
      if (id == null) {
        await _db
            .into(_db.eventReminders)
            .insert(
              row.copyWith(id: Value(eventId), createdAt: Value(now)),
            );
      } else {
        final int changed =
            await (_db.update(_db.eventReminders)..where(
                  (e) => e.id.equals(eventId) & e.isDeleted.equals(false),
                ))
                .write(row);
        if (changed == 0) {
          throw StateError('Acara tidak ditemukan');
        }
      }
      final EventReminder saved = await (_db.select(
        _db.eventReminders,
      )..where((e) => e.id.equals(eventId))).getSingle();
      await _outbox.enqueue(
        entity: SyncEntity.eventReminder,
        op: SyncOp.upsert,
        entityId: eventId,
        data: eventReminderSyncData(saved),
      );
      return eventId;
    });
  }

  Future<void> delete(String id) {
    return _db.transaction(() async {
      final int changed =
          await (_db.update(_db.eventReminders)
                ..where((e) => e.id.equals(id) & e.isDeleted.equals(false)))
              .write(
                EventRemindersCompanion(
                  isDeleted: const Value(true),
                  updatedAt: Value(_clock().toUtc().toIso8601String()),
                ),
              );
      if (changed == 0) {
        return;
      }
      await _outbox.enqueue(
        entity: SyncEntity.eventReminder,
        op: SyncOp.delete,
        entityId: id,
      );
    });
  }
}
