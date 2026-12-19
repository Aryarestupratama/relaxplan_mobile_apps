import 'package:drift/drift.dart';
import 'package:relaxplan/core/config/app_constants.dart';

/// ENT-P05 lokal (kolom Fase 1 dan 2). Selalu tepat satu baris, dibuat saat
/// basis data dibuat. Bawaan sama dengan server (Schema ENT-P05).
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

  /// `schedule` (bawaan), `matrix`, atau `kanban`; `list` hanya nilai lama.
  TextColumn get defaultView =>
      text().withDefault(const Constant('schedule'))();

  /// `level` atau `matrix`.
  TextColumn get priorityMethod =>
      text().withDefault(const Constant('level'))();

  /// Pomodoro (Fase 2, TASK-P071): menit fokus (5..90), jeda pendek (1..30),
  /// jeda panjang (5..60), dan jumlah sesi fokus per siklus (2..8).
  IntColumn get pomodoroFocusMinutes => integer().withDefault(
    const Constant(AppConstants.defaultPomodoroFocusMinutes),
  )();
  IntColumn get pomodoroShortBreakMinutes => integer().withDefault(
    const Constant(AppConstants.defaultPomodoroShortBreakMinutes),
  )();
  IntColumn get pomodoroLongBreakMinutes => integer().withDefault(
    const Constant(AppConstants.defaultPomodoroLongBreakMinutes),
  )();
  IntColumn get pomodoroCycles => integer().withDefault(
    const Constant(AppConstants.defaultPomodoroCycles),
  )();

  /// Tema warna (FR-P036, TASK-P139): `lavender` (bawaan), `ungu`, `mawar`,
  /// `mint`, `langit`, atau `persik`. Disimpan di server dan disinkron.
  TextColumn get theme =>
      text().withDefault(const Constant(AppConstants.defaultTheme))();
  TextColumn get updatedAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
