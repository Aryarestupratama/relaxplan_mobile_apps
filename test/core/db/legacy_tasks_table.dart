/// Tabel `tasks` skema 10 (tanpa kolom penilaian) untuk tes migrasi.
/// Migrasi 10 ke 11 menambah kolom ke `tasks`, jadi tes migrasi lama yang
/// mulai dari skema parsial harus ikut membuatnya (RULE-P037).
const String tasksTableV10 =
    'CREATE TABLE tasks ('
    'id TEXT NOT NULL, category_id TEXT NULL, plan_id TEXT NULL, '
    'plan_part INTEGER NULL, portion_percent INTEGER NULL, '
    "source TEXT NOT NULL DEFAULT 'manual', title TEXT NOT NULL, "
    'description TEXT NULL, priority INTEGER NOT NULL DEFAULT 2, '
    'status INTEGER NOT NULL DEFAULT 0, due_date TEXT NULL, due_time TEXT NULL, '
    'start_time TEXT NULL, end_time TEXT NULL, estimate_minutes INTEGER NULL, '
    'reminder_offsets TEXT NULL, completed_at TEXT NULL, '
    'created_at TEXT NOT NULL, updated_at TEXT NOT NULL, '
    'is_deleted INTEGER NOT NULL DEFAULT 0 CHECK (is_deleted IN (0, 1)), '
    'PRIMARY KEY (id))';
