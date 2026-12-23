import 'package:drift/drift.dart';
import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/core/sync/sync_timestamps.dart';

/// Hasil menerapkan satu halaman perubahan dari server.
class PullApplyResult {
  const PullApplyResult({this.applied = 0, this.skipped = 0, this.invalid = 0});

  /// Baris yang benar-benar ditulis atau dihapus.
  final int applied;

  /// Dilewati: ada perubahan lokal yang menunggu, lebih lama dari baris
  /// lokal, atau entitas yang belum dikenal klien.
  final int skipped;

  /// Bentuk data tidak sesuai kontrak; dilewati tanpa menghentikan sinkron.
  final int invalid;
}

/// Menerapkan perubahan dari `GET /relaxplan/sync/pull` ke Drift.
///
/// Satu-satunya tempat JSON pull diurai (RULE-P021). Class ini tidak
/// membuka transaksi: pemanggil membungkus satu halaman dan penyimpanan
/// kursornya dalam satu transaksi.
///
/// Aturan (Architecture 5.1):
/// - baris yang masih punya mutasi menunggu di antrean tidak ditimpa
///   (perubahan lokal lebih baru; penulis terakhir menang saat kirim);
/// - upsert diterapkan hanya bila `updated_at` server tidak lebih lama dari
///   baris lokal, sehingga pull berulang idempoten;
/// - tombstone menghapus baris lokal.
class PullApplier {
  PullApplier(this._db);

  final AppDatabase _db;

  /// [pendingKeys]: kunci baris dengan mutasi menunggu (jangan ditimpa).
  /// [forceKeys]: baris yang harus dipulihkan dari server walau cap
  /// waktunya terlihat lebih lama (mutasinya ditolak server).
  /// [seenKeys], bila diberikan, diisi kunci semua baris yang dilihat.
  Future<PullApplyResult> apply(
    List<JsonMap> changes, {
    required Set<String> pendingKeys,
    required Set<String> forceKeys,
    Set<String>? seenKeys,
  }) async {
    int applied = 0;
    int skipped = 0;
    int invalid = 0;

    for (final JsonMap change in changes) {
      final SyncEntity? entity = SyncEntity.fromWire(_string(change['entity']));
      if (entity == null) {
        skipped++;
        continue;
      }
      final String? id = _string(change['id']);
      final String? updatedAt = _string(change['updated_at']);
      if (id == null || id.isEmpty || updatedAt == null) {
        invalid++;
        continue;
      }
      final String key = Outbox.keyOf(entity.wireName, id);
      seenKeys?.add(key);
      if (pendingKeys.contains(key)) {
        skipped++;
        continue;
      }
      try {
        final bool wrote = change['deleted'] == true
            ? await removeRow(entity, id)
            : await _upsert(
                entity,
                id,
                updatedAt,
                change['data'],
                force: forceKeys.contains(key),
              );
        if (wrote) {
          applied++;
        } else {
          skipped++;
        }
      } on FormatException {
        invalid++;
      }
    }
    return PullApplyResult(
      applied: applied,
      skipped: skipped,
      invalid: invalid,
    );
  }

  /// Menghapus baris lokal secara permanen (tombstone dari server, atau
  /// pembersihan setelah mutasi hapus diterapkan). Hapus tugas ikut
  /// membuang subtugasnya, tetapi tidak sesi fokusnya (riwayat dipertahankan,
  /// sama dengan server). `settings` tidak pernah dihapus.
  Future<bool> removeRow(SyncEntity entity, String id) async {
    switch (entity) {
      case SyncEntity.category:
        await (_db.delete(_db.categories)..where((c) => c.id.equals(id))).go();
      case SyncEntity.plan:
        await (_db.delete(_db.plans)..where((p) => p.id.equals(id))).go();
      case SyncEntity.task:
        await (_db.delete(
          _db.subtasks,
        )..where((s) => s.taskId.equals(id))).go();
        await (_db.delete(_db.tasks)..where((t) => t.id.equals(id))).go();
      case SyncEntity.subtask:
        await (_db.delete(_db.subtasks)..where((s) => s.id.equals(id))).go();
      case SyncEntity.note:
        await (_db.delete(_db.notes)..where((n) => n.id.equals(id))).go();
      case SyncEntity.focusSession:
        await (_db.delete(
          _db.focusSessions,
        )..where((f) => f.id.equals(id))).go();
      case SyncEntity.link:
        await (_db.delete(
          _db.attachmentLinks,
        )..where((l) => l.id.equals(id))).go();
      case SyncEntity.sleepLog:
        await (_db.delete(_db.sleepLogs)..where((s) => s.id.equals(id))).go();
      case SyncEntity.eventReminder:
        await (_db.delete(
          _db.eventReminders,
        )..where((e) => e.id.equals(id))).go();
      case SyncEntity.attachment:
        // Berkas lokalnya (cache atau salinan) dibersihkan oleh
        // `AttachmentUploader` setelah putaran sinkron.
        await (_db.delete(_db.attachments)..where((a) => a.id.equals(id))).go();
      case SyncEntity.settings:
        return false;
    }
    return true;
  }

  Future<bool> _upsert(
    SyncEntity entity,
    String id,
    String updatedAt,
    Object? rawData, {
    required bool force,
  }) {
    if (rawData is! Map<String, Object?>) {
      throw const FormatException('data');
    }
    switch (entity) {
      case SyncEntity.category:
        return _upsertCategory(id, updatedAt, rawData, force);
      case SyncEntity.plan:
        return _upsertPlan(id, updatedAt, rawData, force);
      case SyncEntity.task:
        return _upsertTask(id, updatedAt, rawData, force);
      case SyncEntity.subtask:
        return _upsertSubtask(id, updatedAt, rawData, force);
      case SyncEntity.settings:
        return _upsertSettings(id, updatedAt, rawData, force);
      case SyncEntity.focusSession:
        return _upsertFocusSession(id, updatedAt, rawData, force);
      case SyncEntity.note:
        return _upsertNote(id, updatedAt, rawData, force);
      case SyncEntity.link:
        return _upsertLink(id, updatedAt, rawData, force);
      case SyncEntity.sleepLog:
        return _upsertSleepLog(id, updatedAt, rawData, force);
      case SyncEntity.eventReminder:
        return _upsertEventReminder(id, updatedAt, rawData, force);
      case SyncEntity.attachment:
        return _upsertAttachment(id, updatedAt, rawData, force);
    }
  }

  bool _stale(String? local, String incoming, bool force) {
    return !force &&
        !SyncTimestamps.incomingWins(local: local, incoming: incoming);
  }

  Future<bool> _upsertCategory(
    String id,
    String updatedAt,
    JsonMap d,
    bool force,
  ) async {
    final Category? existing = await (_db.select(
      _db.categories,
    )..where((c) => c.id.equals(id))).getSingleOrNull();
    if (existing != null && _stale(existing.updatedAt, updatedAt, force)) {
      return false;
    }
    final String name = _requireString(d, 'name');
    final String colorKey = _requireString(d, 'color_key');
    final String iconKey = _requireString(d, 'icon_key');
    final int sortOrder = _intOr(d, 'sort_order', 0);
    final bool isDefault = _boolOr(d, 'is_default', false);
    if (existing == null) {
      await _db
          .into(_db.categories)
          .insert(
            CategoriesCompanion.insert(
              id: id,
              name: name,
              colorKey: colorKey,
              iconKey: iconKey,
              sortOrder: Value(sortOrder),
              isDefault: Value(isDefault),
              createdAt: updatedAt,
              updatedAt: updatedAt,
            ),
          );
    } else {
      await (_db.update(_db.categories)..where((c) => c.id.equals(id))).write(
        CategoriesCompanion(
          name: Value(name),
          colorKey: Value(colorKey),
          iconKey: Value(iconKey),
          sortOrder: Value(sortOrder),
          isDefault: Value(isDefault),
          updatedAt: Value(updatedAt),
          isDeleted: const Value(false),
        ),
      );
    }
    return true;
  }

  Future<bool> _upsertPlan(
    String id,
    String updatedAt,
    JsonMap d,
    bool force,
  ) async {
    final Plan? existing = await (_db.select(
      _db.plans,
    )..where((p) => p.id.equals(id))).getSingleOrNull();
    if (existing != null && _stale(existing.updatedAt, updatedAt, force)) {
      return false;
    }
    final String title = _requireString(d, 'title');
    final String startDate = _requireString(d, 'start_date');
    final String endDate = _requireString(d, 'end_date');
    final int minutesPerDay = _requireInt(d, 'minutes_per_day');
    final String methodKey = _requireString(d, 'method_key');
    final String? categoryId = _stringOrNull(d, 'category_id');
    final String? skipWeekdays = _stringOrNull(d, 'skip_weekdays');
    final bool aiText = _boolOr(d, 'ai_text', false);
    if (existing == null) {
      await _db
          .into(_db.plans)
          .insert(
            PlansCompanion.insert(
              id: id,
              title: title,
              categoryId: Value(categoryId),
              startDate: startDate,
              endDate: endDate,
              minutesPerDay: minutesPerDay,
              skipWeekdays: Value(skipWeekdays),
              methodKey: methodKey,
              aiText: Value(aiText),
              createdAt: updatedAt,
              updatedAt: updatedAt,
            ),
          );
    } else {
      await (_db.update(_db.plans)..where((p) => p.id.equals(id))).write(
        PlansCompanion(
          title: Value(title),
          categoryId: Value(categoryId),
          startDate: Value(startDate),
          endDate: Value(endDate),
          minutesPerDay: Value(minutesPerDay),
          skipWeekdays: Value(skipWeekdays),
          methodKey: Value(methodKey),
          aiText: Value(aiText),
          updatedAt: Value(updatedAt),
          isDeleted: const Value(false),
        ),
      );
    }
    return true;
  }

  Future<bool> _upsertTask(
    String id,
    String updatedAt,
    JsonMap d,
    bool force,
  ) async {
    final Task? existing = await (_db.select(
      _db.tasks,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (existing != null && _stale(existing.updatedAt, updatedAt, force)) {
      return false;
    }
    final String title = _requireString(d, 'title');
    final String? categoryId = _stringOrNull(d, 'category_id');
    final String? planId = _stringOrNull(d, 'plan_id');
    final int? planPart = _intOrNull(d, 'plan_part');
    final int? portionPercent = _intOrNull(d, 'portion_percent');
    final String source = _stringOrNull(d, 'source') ?? 'manual';
    final String? description = _stringOrNull(d, 'description');
    final int priority = _intOr(d, 'priority', 2);
    final int status = _intOr(d, 'status', 0);
    final String? dueDate = _stringOrNull(d, 'due_date');
    final String? dueTime = _stringOrNull(d, 'due_time');
    final String? startTime = _stringOrNull(d, 'start_time');
    final String? endTime = _stringOrNull(d, 'end_time');
    final int? estimateMinutes = _intOrNull(d, 'estimate_minutes');
    final String? reminderOffsets = _stringOrNull(d, 'reminder_offsets');
    final String? repeatRule = _stringOrNull(d, 'repeat_rule');
    final bool? isImportant = _boolOrNull(d, 'is_important');
    final bool? isUrgent = _boolOrNull(d, 'is_urgent');
    final String? completedAt = _stringOrNull(d, 'completed_at');
    if (existing == null) {
      await _db
          .into(_db.tasks)
          .insert(
            TasksCompanion.insert(
              id: id,
              categoryId: Value(categoryId),
              planId: Value(planId),
              planPart: Value(planPart),
              portionPercent: Value(portionPercent),
              source: Value(source),
              title: title,
              description: Value(description),
              priority: Value(priority),
              status: Value(status),
              dueDate: Value(dueDate),
              dueTime: Value(dueTime),
              startTime: Value(startTime),
              endTime: Value(endTime),
              estimateMinutes: Value(estimateMinutes),
              reminderOffsets: Value(reminderOffsets),
              repeatRule: Value(repeatRule),
              isImportant: Value(isImportant),
              isUrgent: Value(isUrgent),
              completedAt: Value(completedAt),
              createdAt: updatedAt,
              updatedAt: updatedAt,
            ),
          );
    } else {
      await (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(
        TasksCompanion(
          categoryId: Value(categoryId),
          planId: Value(planId),
          planPart: Value(planPart),
          portionPercent: Value(portionPercent),
          source: Value(source),
          title: Value(title),
          description: Value(description),
          priority: Value(priority),
          status: Value(status),
          dueDate: Value(dueDate),
          dueTime: Value(dueTime),
          startTime: Value(startTime),
          endTime: Value(endTime),
          estimateMinutes: Value(estimateMinutes),
          reminderOffsets: Value(reminderOffsets),
          repeatRule: Value(repeatRule),
          isImportant: Value(isImportant),
          isUrgent: Value(isUrgent),
          completedAt: Value(completedAt),
          updatedAt: Value(updatedAt),
          isDeleted: const Value(false),
        ),
      );
    }
    return true;
  }

  Future<bool> _upsertSubtask(
    String id,
    String updatedAt,
    JsonMap d,
    bool force,
  ) async {
    final Subtask? existing = await (_db.select(
      _db.subtasks,
    )..where((s) => s.id.equals(id))).getSingleOrNull();
    if (existing != null && _stale(existing.updatedAt, updatedAt, force)) {
      return false;
    }
    final String taskId = _requireString(d, 'task_id');
    final String title = _requireString(d, 'title');
    final bool done = _boolOr(d, 'done', false);
    final int sortOrder = _intOr(d, 'sort_order', 0);
    if (existing == null) {
      await _db
          .into(_db.subtasks)
          .insert(
            SubtasksCompanion.insert(
              id: id,
              taskId: taskId,
              title: title,
              done: Value(done),
              sortOrder: Value(sortOrder),
              createdAt: updatedAt,
              updatedAt: updatedAt,
            ),
          );
    } else {
      await (_db.update(_db.subtasks)..where((s) => s.id.equals(id))).write(
        SubtasksCompanion(
          taskId: Value(taskId),
          title: Value(title),
          done: Value(done),
          sortOrder: Value(sortOrder),
          updatedAt: Value(updatedAt),
          isDeleted: const Value(false),
        ),
      );
    }
    return true;
  }

  Future<bool> _upsertSettings(
    String id,
    String updatedAt,
    JsonMap d,
    bool force,
  ) async {
    if (id != AppConstants.settingsLocalId) {
      throw const FormatException('settings id');
    }
    final SettingsRow? existing = await (_db.select(
      _db.userSettings,
    )..where((s) => s.id.equals(id))).getSingleOrNull();
    if (existing != null && _stale(existing.updatedAt, updatedAt, force)) {
      return false;
    }
    final UserSettingsCompanion values = UserSettingsCompanion(
      bedtime: Value.absentIfNull(_stringOrNull(d, 'bedtime')),
      sleepTargetMinutes: Value.absentIfNull(
        _intOrNull(d, 'sleep_target_minutes'),
      ),
      sleepReminderEnabled: Value.absentIfNull(
        _boolOrNull(d, 'sleep_reminder_enabled'),
      ),
      midsleepAffirmationEnabled: Value.absentIfNull(
        _boolOrNull(d, 'midsleep_affirmation_enabled'),
      ),
      sleepConflictHintEnabled: Value.absentIfNull(
        _boolOrNull(d, 'sleep_conflict_hint_enabled'),
      ),
      reminderOffsets: Value.absentIfNull(_stringOrNull(d, 'reminder_offsets')),
      hideTitleOnLockscreen: Value.absentIfNull(
        _boolOrNull(d, 'hide_title_on_lockscreen'),
      ),
      dayStartHour: Value.absentIfNull(_intOrNull(d, 'day_start_hour')),
      defaultView: Value.absentIfNull(_stringOrNull(d, 'default_view')),
      priorityMethod: Value.absentIfNull(_stringOrNull(d, 'priority_method')),
      pomodoroFocusMinutes: Value.absentIfNull(
        _intOrNull(d, 'pomodoro_focus_minutes'),
      ),
      pomodoroShortBreakMinutes: Value.absentIfNull(
        _intOrNull(d, 'pomodoro_short_break_minutes'),
      ),
      pomodoroLongBreakMinutes: Value.absentIfNull(
        _intOrNull(d, 'pomodoro_long_break_minutes'),
      ),
      pomodoroCycles: Value.absentIfNull(_intOrNull(d, 'pomodoro_cycles')),
      theme: Value.absentIfNull(_stringOrNull(d, 'theme')),
      updatedAt: Value(updatedAt),
    );
    final int changed = await (_db.update(
      _db.userSettings,
    )..where((s) => s.id.equals(id))).write(values);
    if (changed == 0) {
      await _db.into(_db.userSettings).insert(values.copyWith(id: Value(id)));
    }
    return true;
  }

  Future<bool> _upsertFocusSession(
    String id,
    String updatedAt,
    JsonMap d,
    bool force,
  ) async {
    final FocusSession? existing = await (_db.select(
      _db.focusSessions,
    )..where((f) => f.id.equals(id))).getSingleOrNull();
    if (existing != null && _stale(existing.updatedAt, updatedAt, force)) {
      return false;
    }
    final String kind = _requireString(d, 'kind');
    final int plannedSeconds = _requireInt(d, 'planned_seconds');
    final int actualSeconds = _requireInt(d, 'actual_seconds');
    final String startedAt = _requireString(d, 'started_at');
    final String endedAt = _requireString(d, 'ended_at');
    final String? taskId = _stringOrNull(d, 'task_id');
    final bool completed = _boolOr(d, 'completed', false);
    if (existing == null) {
      await _db
          .into(_db.focusSessions)
          .insert(
            FocusSessionsCompanion.insert(
              id: id,
              taskId: Value(taskId),
              kind: kind,
              plannedSeconds: plannedSeconds,
              actualSeconds: actualSeconds,
              startedAt: startedAt,
              endedAt: endedAt,
              completed: Value(completed),
              createdAt: updatedAt,
              updatedAt: updatedAt,
            ),
          );
    } else {
      await (_db.update(
        _db.focusSessions,
      )..where((f) => f.id.equals(id))).write(
        FocusSessionsCompanion(
          taskId: Value(taskId),
          kind: Value(kind),
          plannedSeconds: Value(plannedSeconds),
          actualSeconds: Value(actualSeconds),
          startedAt: Value(startedAt),
          endedAt: Value(endedAt),
          completed: Value(completed),
          updatedAt: Value(updatedAt),
          isDeleted: const Value(false),
        ),
      );
    }
    return true;
  }

  Future<bool> _upsertNote(
    String id,
    String updatedAt,
    JsonMap d,
    bool force,
  ) async {
    final Note? existing = await (_db.select(
      _db.notes,
    )..where((n) => n.id.equals(id))).getSingleOrNull();
    if (existing != null && _stale(existing.updatedAt, updatedAt, force)) {
      return false;
    }
    final NotesCompanion row = NotesCompanion(
      id: Value(id),
      taskId: Value(_stringOrNull(d, 'task_id')),
      categoryId: Value(_stringOrNull(d, 'category_id')),
      noteDate: Value(_requireString(d, 'note_date')),
      topic: Value(_requireString(d, 'topic')),
      body: Value(_stringOrNull(d, 'body')),
      understanding: Value(_intOrNull(d, 'understanding')),
      isPinned: Value(_boolOr(d, 'is_pinned', false)),
      updatedAt: Value(updatedAt),
      isDeleted: const Value(false),
    );
    if (existing == null) {
      await _db
          .into(_db.notes)
          .insert(row.copyWith(createdAt: Value(updatedAt)));
    } else {
      await (_db.update(_db.notes)..where((n) => n.id.equals(id))).write(row);
    }
    return true;
  }

  Future<bool> _upsertLink(
    String id,
    String updatedAt,
    JsonMap d,
    bool force,
  ) async {
    final AttachmentLink? existing = await (_db.select(
      _db.attachmentLinks,
    )..where((l) => l.id.equals(id))).getSingleOrNull();
    if (existing != null && _stale(existing.updatedAt, updatedAt, force)) {
      return false;
    }
    final AttachmentLinksCompanion row = AttachmentLinksCompanion(
      id: Value(id),
      ownerType: Value(_requireString(d, 'owner_type')),
      ownerId: Value(_requireString(d, 'owner_id')),
      url: Value(_requireString(d, 'url')),
      description: Value(_requireString(d, 'description')),
      updatedAt: Value(updatedAt),
      isDeleted: const Value(false),
    );
    if (existing == null) {
      await _db
          .into(_db.attachmentLinks)
          .insert(row.copyWith(createdAt: Value(updatedAt)));
    } else {
      await (_db.update(
        _db.attachmentLinks,
      )..where((l) => l.id.equals(id))).write(row);
    }
    return true;
  }

  /// Metadata lampiran (hanya baca). Lampiran yang pengguna hapus di
  /// perangkat ini (`deleting`) tidak dihidupkan lagi oleh pull: DELETE ke
  /// server masih menunggu.
  Future<bool> _upsertAttachment(
    String id,
    String updatedAt,
    JsonMap d,
    bool force,
  ) async {
    final Attachment? existing = await (_db.select(
      _db.attachments,
    )..where((a) => a.id.equals(id))).getSingleOrNull();
    if (existing != null &&
        (existing.transferState == 'deleting' ||
            _stale(existing.updatedAt, updatedAt, force))) {
      return false;
    }
    final String ownerType = _requireString(d, 'owner_type');
    final String ownerId = _requireString(d, 'owner_id');
    final String name = _requireString(d, 'original_name');
    final String mime = _requireString(d, 'mime');
    final int size = _requireInt(d, 'size_bytes');
    if (existing == null) {
      await _db
          .into(_db.attachments)
          .insert(
            AttachmentsCompanion.insert(
              id: id,
              ownerType: ownerType,
              ownerId: ownerId,
              originalName: name,
              mime: mime,
              sizeBytes: size,
              createdAt: updatedAt,
              updatedAt: updatedAt,
            ),
          );
    } else {
      await (_db.update(_db.attachments)..where((a) => a.id.equals(id))).write(
        AttachmentsCompanion(
          ownerType: Value(ownerType),
          ownerId: Value(ownerId),
          originalName: Value(name),
          mime: Value(mime),
          sizeBytes: Value(size),
          transferState: const Value('synced'),
          lastErrorCode: const Value(null),
          updatedAt: Value(updatedAt),
        ),
      );
    }
    return true;
  }

  Future<bool> _upsertSleepLog(
    String id,
    String updatedAt,
    JsonMap d,
    bool force,
  ) async {
    final SleepLog? existing = await (_db.select(
      _db.sleepLogs,
    )..where((s) => s.id.equals(id))).getSingleOrNull();
    if (existing != null && _stale(existing.updatedAt, updatedAt, force)) {
      return false;
    }
    final String sleepDate = _requireString(d, 'sleep_date');
    final String bedtime = _requireClock(d, 'bedtime');
    final String wakeTime = _requireClock(d, 'wake_time');
    if (existing == null) {
      await _db
          .into(_db.sleepLogs)
          .insert(
            SleepLogsCompanion.insert(
              id: id,
              sleepDate: sleepDate,
              bedtime: bedtime,
              wakeTime: wakeTime,
              createdAt: updatedAt,
              updatedAt: updatedAt,
            ),
          );
    } else {
      await (_db.update(_db.sleepLogs)..where((s) => s.id.equals(id))).write(
        SleepLogsCompanion(
          sleepDate: Value(sleepDate),
          bedtime: Value(bedtime),
          wakeTime: Value(wakeTime),
          updatedAt: Value(updatedAt),
          isDeleted: const Value(false),
        ),
      );
    }
    return true;
  }

  Future<bool> _upsertEventReminder(
    String id,
    String updatedAt,
    JsonMap d,
    bool force,
  ) async {
    final EventReminder? existing = await (_db.select(
      _db.eventReminders,
    )..where((e) => e.id.equals(id))).getSingleOrNull();
    if (existing != null && _stale(existing.updatedAt, updatedAt, force)) {
      return false;
    }
    final EventRemindersCompanion row = EventRemindersCompanion(
      id: Value(id),
      title: Value(_requireString(d, 'title')),
      note: Value(_stringOrNull(d, 'note')),
      startsOn: Value(_requireString(d, 'starts_on')),
      startsAt: Value(
        d['starts_at'] == null ? null : _requireClock(d, 'starts_at'),
      ),
      reminderOffsets: Value(_stringOrNull(d, 'reminder_offsets')),
      repeatRule: Value(_stringOrNull(d, 'repeat_rule')),
      updatedAt: Value(updatedAt),
      isDeleted: const Value(false),
    );
    if (existing == null) {
      await _db
          .into(_db.eventReminders)
          .insert(row.copyWith(createdAt: Value(updatedAt)));
    } else {
      await (_db.update(
        _db.eventReminders,
      )..where((e) => e.id.equals(id))).write(row);
    }
    return true;
  }

  static String? _string(Object? value) => value is String ? value : null;

  static String _requireString(JsonMap d, String key) {
    final Object? value = d[key];
    if (value is String && value.isNotEmpty) {
      return value;
    }
    throw FormatException(key);
  }

  /// Jam `HH:mm` atau `HH:mm:ss` dari server, disimpan sebagai `HH:mm`.
  static String _requireClock(JsonMap d, String key) {
    final String value = _requireString(d, key);
    final RegExpMatch? match = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)(:[0-5]\d)?$')
        .firstMatch(value);
    if (match == null) {
      throw FormatException(key);
    }
    return '${match[1]}:${match[2]}';
  }

  static int _requireInt(JsonMap d, String key) {
    final Object? value = d[key];
    if (value is int) {
      return value;
    }
    throw FormatException(key);
  }

  static String? _stringOrNull(JsonMap d, String key) {
    final Object? value = d[key];
    if (value == null) {
      return null;
    }
    if (value is String) {
      return value;
    }
    throw FormatException(key);
  }

  static int? _intOrNull(JsonMap d, String key) {
    final Object? value = d[key];
    if (value == null) {
      return null;
    }
    if (value is int) {
      return value;
    }
    throw FormatException(key);
  }

  static int _intOr(JsonMap d, String key, int fallback) =>
      _intOrNull(d, key) ?? fallback;

  static bool? _boolOrNull(JsonMap d, String key) {
    final Object? value = d[key];
    if (value == null) {
      return null;
    }
    if (value is bool) {
      return value;
    }
    throw FormatException(key);
  }

  static bool _boolOr(JsonMap d, String key, bool fallback) =>
      _boolOrNull(d, key) ?? fallback;
}
