import 'package:drift/drift.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/features/settings/data/settings_changes.dart';
import 'package:relaxplan/features/settings/data/settings_sync_mapper.dart';

/// Pengaturan akun (satu baris lokal, dibuat saat basis data dibuat).
class SettingsRepository {
  SettingsRepository(this._db, this._outbox, {required this._clock});

  final AppDatabase _db;
  final Outbox _outbox;
  final DateTime Function() _clock;

  Stream<SettingsRow> watch() {
    return (_db.select(
      _db.userSettings,
    )..where((s) => s.id.equals(AppConstants.settingsLocalId))).watchSingle();
  }

  /// Pembacaan sekali (bahan pengingat, TASK-P040).
  Future<SettingsRow> read() {
    return (_db.select(
      _db.userSettings,
    )..where((s) => s.id.equals(AppConstants.settingsLocalId))).getSingle();
  }

  Future<void> update(SettingsChanges changes) {
    return _db.transaction(() async {
      await (_db.update(
        _db.userSettings,
      )..where((s) => s.id.equals(AppConstants.settingsLocalId))).write(
        UserSettingsCompanion(
          bedtime: Value.absentIfNull(changes.bedtime),
          sleepTargetMinutes: Value.absentIfNull(changes.sleepTargetMinutes),
          sleepReminderEnabled: Value.absentIfNull(
            changes.sleepReminderEnabled,
          ),
          midsleepAffirmationEnabled: Value.absentIfNull(
            changes.midsleepAffirmationEnabled,
          ),
          sleepConflictHintEnabled: Value.absentIfNull(
            changes.sleepConflictHintEnabled,
          ),
          reminderOffsets: Value.absentIfNull(changes.reminderOffsets),
          hideTitleOnLockscreen: Value.absentIfNull(
            changes.hideTitleOnLockscreen,
          ),
          dayStartHour: Value.absentIfNull(changes.dayStartHour),
          defaultView: Value.absentIfNull(changes.defaultView),
          priorityMethod: Value.absentIfNull(changes.priorityMethod),
          pomodoroFocusMinutes: Value.absentIfNull(
            changes.pomodoroFocusMinutes,
          ),
          pomodoroShortBreakMinutes: Value.absentIfNull(
            changes.pomodoroShortBreakMinutes,
          ),
          pomodoroLongBreakMinutes: Value.absentIfNull(
            changes.pomodoroLongBreakMinutes,
          ),
          pomodoroCycles: Value.absentIfNull(changes.pomodoroCycles),
          theme: Value.absentIfNull(changes.theme),
          updatedAt: Value(_clock().toUtc().toIso8601String()),
        ),
      );
      final SettingsRow row = await (_db.select(
        _db.userSettings,
      )..where((s) => s.id.equals(AppConstants.settingsLocalId))).getSingle();
      // ID entitas `settings` di protokol sinkron selalu `me` (OQ-P12).
      await _outbox.enqueue(
        entity: SyncEntity.settings,
        op: SyncOp.upsert,
        entityId: AppConstants.settingsLocalId,
        data: settingsSyncData(row),
      );
    });
  }
}
