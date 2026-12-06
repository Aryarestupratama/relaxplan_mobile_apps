import 'package:drift/drift.dart';
import 'package:relaxplan/core/config/app_constants.dart';

/// ENT-P05 lokal (kolom Fase 1). Selalu tepat satu baris, dibuat saat basis
/// data dibuat. Bawaan sama dengan server (Schema ENT-P05).
@DataClassName('SettingsRow')
class UserSettings extends Table {
  TextColumn get id =>
      text().withDefault(const Constant(AppConstants.settingsLocalId))();

  /// Jam tidur `HH:mm` mengambang.
  TextColumn get bedtime => text().withDefault(const Constant('21:00'))();
  IntColumn get sleepTargetMinutes =>
      integer().withDefault(const Constant(480))();
  BoolColumn get sleepReminderEnabled =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get midsleepAffirmationEnabled =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get sleepConflictHintEnabled =>
      boolean().withDefault(const Constant(true))();

  /// Menit sebelum tenggat, dipisah koma.
  TextColumn get reminderOffsets =>
      text().withDefault(const Constant('1440,60,0'))();
  BoolColumn get hideTitleOnLockscreen =>
      boolean().withDefault(const Constant(false))();
  IntColumn get dayStartHour =>
      integer().withDefault(const Constant(AppConstants.defaultDayStartHour))();

  /// `list`, `schedule`, `matrix`, atau `kanban`.
  TextColumn get defaultView => text().withDefault(const Constant('list'))();

  /// `level` atau `matrix`.
  TextColumn get priorityMethod =>
      text().withDefault(const Constant('level'))();
  TextColumn get updatedAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
