import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';

/// Skema versi 3 untuk tabel yang disentuh migrasi 3 ke 4 (RULE-P037).
const String _tasksV3 =
    'CREATE TABLE tasks ('
    'id TEXT NOT NULL, category_id TEXT NULL, plan_id TEXT NULL, '
    'plan_part INTEGER NULL, portion_percent INTEGER NULL, '
    "source TEXT NOT NULL DEFAULT 'manual', title TEXT NOT NULL, "
    'description TEXT NULL, priority INTEGER NOT NULL DEFAULT 2, '
    'status INTEGER NOT NULL DEFAULT 0, due_date TEXT NULL, '
    'due_time TEXT NULL, estimate_minutes INTEGER NULL, '
    'completed_at TEXT NULL, created_at TEXT NOT NULL, '
    'updated_at TEXT NOT NULL, '
    'is_deleted INTEGER NOT NULL DEFAULT 0 CHECK (is_deleted IN (0, 1)), '
    'PRIMARY KEY (id))';

const String _settingsV3 =
    'CREATE TABLE user_settings ('
    "id TEXT NOT NULL DEFAULT 'me', "
    "bedtime TEXT NOT NULL DEFAULT '21:00', "
    'sleep_target_minutes INTEGER NOT NULL DEFAULT 480, '
    'sleep_reminder_enabled INTEGER NOT NULL DEFAULT 1 '
    'CHECK (sleep_reminder_enabled IN (0, 1)), '
    'midsleep_affirmation_enabled INTEGER NOT NULL DEFAULT 1 '
    'CHECK (midsleep_affirmation_enabled IN (0, 1)), '
    'sleep_conflict_hint_enabled INTEGER NOT NULL DEFAULT 1 '
    'CHECK (sleep_conflict_hint_enabled IN (0, 1)), '
    "reminder_offsets TEXT NOT NULL DEFAULT '1440,60,0', "
    'hide_title_on_lockscreen INTEGER NOT NULL DEFAULT 0 '
    'CHECK (hide_title_on_lockscreen IN (0, 1)), '
    'day_start_hour INTEGER NOT NULL DEFAULT 4, '
    "default_view TEXT NOT NULL DEFAULT 'list', "
    "priority_method TEXT NOT NULL DEFAULT 'level', "
    'updated_at TEXT NULL, PRIMARY KEY (id))';

void main() {
  test('migrasi 3 ke 4 menambah kolom dan tabel tanpa membuang data', () async {
    // Meniru perangkat yang masih memakai skema versi 3.
    final AppDatabase db = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) {
          rawDb.execute(_tasksV3);
          rawDb.execute(_settingsV3);
          rawDb.execute(
            'INSERT INTO tasks (id, title, due_date, due_time, created_at, '
            "updated_at) VALUES ('t1', 'Tugas lama', '2026-12-09', '16:00', "
            "'2026-12-06T09:00:00.000Z', '2026-12-06T09:00:00.000Z')",
          );
          rawDb.execute(
            'INSERT INTO user_settings (id, bedtime, day_start_hour, '
            "updated_at) VALUES ('me', '22:15', 5, '2026-12-06T09:00:00.000Z')",
          );
          rawDb.execute(
            'CREATE TABLE sync_state (key TEXT NOT NULL, value TEXT NOT NULL, '
            'PRIMARY KEY (key))',
          );
          rawDb.execute('PRAGMA user_version = 3');
        },
      ),
    );
    addTearDown(db.close);

    // Data lama utuh; kolom jam blok kosong.
    final Task task = await db.select(db.tasks).getSingle();
    expect(task.title, 'Tugas lama');
    expect(task.dueDate, '2026-12-09');
    expect(task.dueTime, '16:00');
    expect(task.startTime, isNull);
    expect(task.endTime, isNull);

    // Pengaturan lama utuh; Pomodoro memakai bawaan server.
    final SettingsRow settings = await db.select(db.userSettings).getSingle();
    expect(settings.bedtime, '22:15');
    expect(settings.dayStartHour, 5);
    expect(settings.updatedAt, '2026-12-06T09:00:00.000Z');
    expect(settings.pomodoroFocusMinutes, 25);
    expect(settings.pomodoroShortBreakMinutes, 5);
    expect(settings.pomodoroLongBreakMinutes, 15);
    expect(settings.pomodoroCycles, 4);

    // Tabel sesi fokus baru dapat dipakai, dan kolom jam blok dapat ditulis.
    await db
        .into(db.focusSessions)
        .insert(
          FocusSessionsCompanion.insert(
            id: 'f1',
            kind: 'focus',
            plannedSeconds: 1500,
            actualSeconds: 1500,
            startedAt: '2026-12-06T08:00:00.000Z',
            endedAt: '2026-12-06T08:25:00.000Z',
            createdAt: '2026-12-06T09:00:00.000Z',
            updatedAt: '2026-12-06T09:00:00.000Z',
          ),
        );
    expect((await db.select(db.focusSessions).getSingle()).completed, isFalse);
    await (db.update(db.tasks)..where((t) => t.id.equals('t1'))).write(
      const TasksCompanion(startTime: Value('09:00'), endTime: Value('10:00')),
    );
    expect((await db.select(db.tasks).getSingle()).endTime, '10:00');
  });
}
