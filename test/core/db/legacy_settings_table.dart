/// Tabel `user_settings` skema 11 (tanpa kolom `theme`) untuk tes migrasi.
/// Migrasi 11 ke 12 menambah kolom ke `user_settings`, jadi tes migrasi lama
/// yang mulai dari skema parsial harus ikut membuatnya (RULE-P037).
const String settingsTableV11 =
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
    "default_view TEXT NOT NULL DEFAULT 'schedule', "
    "priority_method TEXT NOT NULL DEFAULT 'level', "
    'pomodoro_focus_minutes INTEGER NOT NULL DEFAULT 25, '
    'pomodoro_short_break_minutes INTEGER NOT NULL DEFAULT 5, '
    'pomodoro_long_break_minutes INTEGER NOT NULL DEFAULT 15, '
    'pomodoro_cycles INTEGER NOT NULL DEFAULT 4, '
    'updated_at TEXT NULL, PRIMARY KEY (id))';
