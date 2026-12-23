# Relaxplan Mobile - Schema
Version: 0.31 | Status: Draft | Last updated: 2026-12-21
Depends on: PRD Relaxplan Mobile, Architecture Relaxplan Mobile, Schema RelaxBoss (web) | Owner: Founder (solo developer)

Label: `[Assumption]` bisa diubah. Migration server Fase 1 ditulis di TASK-P010 (repo web, `2026_12_06_000018` sampai `000024`); tabel lokal (bagian 3) sudah ada di kode sejak TASK-P030. Dokumen ini harus diperbarui mengikuti kode (RULE-P005). Kedalaman: **Lite**. Skema ini menambah tabel di database RelaxBoss yang sama (MySQL, Laravel); tabel pengguna, token, consent, dan lainnya tidak diubah kecuali dicatat di bawah. Dokumen ini juga memuat tabel **lokal** di perangkat (Drift).

---

## 1. Konvensi

- Awalan tabel server: `relaxplan_`. Primary key: `id` UUID (teks 36) **dibuat klien** (idempoten, bisa dibuat offline), kecuali dicatat lain.
- Kolom bersama untuk entitas yang disinkron: `user_id` (FK ke pengguna, ON DELETE CASCADE), `created_at`, `updated_at` (timestamp dengan 6 digit pecahan, **diisi server pada setiap tulis**, UTC), `deleted_at` (nullable, penanda hapus lunak / tombstone).
- Indeks wajib untuk sinkron: `(user_id, updated_at, id)` pada semua entitas yang disinkron.
- Kepemilikan: semua kueri lewat relasi pemilik (RULE-033 web); tidak ada `find($id)` polos.
- Teks pribadi (`title`, `description`, `topic`, `body`, nama kategori) disimpan **polos, tanpa cast `encrypted`** (keputusan OQ-S1, 2026-12-06): perlindungan berasal dari kontrol akses (kepemilikan, token per aplikasi, admin tidak punya jalur baca) dan perlindungan di tingkat hosting. Kolom itu tetap tidak dicari atau diurutkan di server (pencarian di klien). Konsekuensi: salinan cadangan database memuat teks tugas apa adanya, dan klaim publik tidak boleh menyebut enkripsi data tugas atau catatan (RULE-P049).
- Tanggal dan jam tenggat bersifat **mengambang** (ADR-P05, OQ-P6 diputuskan 2026-12-06): `DATE` dan `TIME` tanpa zona waktu. Cap waktu kejadian nyata (`started_at`, `created_at`, `updated_at`, `completed_at`) disimpan UTC dan dikirim ISO-8601 `...Z`.
- Migration ditulis pada task fiturnya (RULE-031 web). Kolom bertanda **F2/F3/F4** ditambahkan pada task fase itu, bukan sekarang.
- Nilai enum disimpan sebagai angka kecil atau teks pendek seperti di tabel; klien mengabaikan nilai tak dikenal tanpa galat.

---

## 2. Entitas Server

**Implementasi server (TASK-P010, P070):** ENT-P01 s.d. P06 dan P10 sudah menjadi migration (TASK-P010); sejak TASK-P070 ENT-P07 (`relaxplan_focus_sessions`), `start_time` dan `end_time` pada tugas, dan kolom Pomodoro di `relaxplan_settings` juga ada (migration `2026_12_12_000026` sampai `000028`; uji Postman dan uji manual lolos semua, dikonfirmasi founder 2026-12-12). Kolom Fase 4 (`is_important`, `is_urgent`) belum ada. Cap waktu (`created_at`, `updated_at`, `deleted_at`, `completed_at`, `applied_at`) berpresisi 6 digit. FK: `user_id` `ON DELETE CASCADE` di semua tabel; `category_id` dan `plan_id` `ON DELETE SET NULL`; `subtasks.task_id` `ON DELETE CASCADE`. `relaxplan_settings` tidak punya kolom `id`: PK-nya `user_id` (lihat OQ-P12). FK hanya menjamin keberadaan induk, bukan kepemilikan; pemeriksaan pemilik dan penolakan `id` yang sudah dimiliki pengguna lain dilakukan di TASK-P012.

### ENT-P01 `relaxplan_categories` (Fase 1)

| Kolom | Tipe | Keterangan |
|---|---|---|
| id | uuid PK | Kategori bawaan: UUID dibuat server saat `SeedDefaultCategories` |
| user_id | FK | |
| name | varchar(60) | |
| color_key | varchar(16) | `lavender`, `sky`, `mint`, `peach` (kunci token, bukan heksadesimal) |
| icon_key | varchar(32) | Kunci dari set ikon tetap (mis. `graduation-cap`, `users`, `heart`, `moon`) |
| sort_order | smallint | |
| is_default | boolean | Bawaan tidak dapat dihapus atau diganti nama (kecuali ikon tidak) |
| created_at, updated_at, deleted_at | | |

Bawaan: Kuliah (`sky`, `graduation-cap`), Organisasi (`lavender`, `users`), Pribadi (`mint`, `heart`), Istirahat dan Kesehatan (`peach`, `moon`). Menghapus kategori kustom memindahkan tugasnya ke `category_id = null` ("Tanpa kategori").

### ENT-P02 `relaxplan_plans` (Fase 1)

Satu baris per pembagian AI yang diterapkan; menautkan tugas-tugas hasilnya.

| Kolom | Tipe | Keterangan |
|---|---|---|
| id | uuid PK | |
| user_id | FK | |
| title | varchar(255) | Batas isi 120 karakter (validasi; kolom lebih lebar agar batas bisa naik tanpa migration) |
| category_id | uuid nullable | |
| start_date, end_date | date | Rentang maks. `split_max_days` (31) |
| minutes_per_day | smallint | 15..720 |
| skip_weekdays | varchar(20) nullable | Daftar hari ISO 1..7 dipisah koma |
| method_key | varchar(32) | Kunci metode di server; nilai final `even_spread` (OQ-P1, 2026-12-10) |
| ai_text | boolean | Apakah teks bagian berasal dari AI atau fallback |
| created_at, updated_at, deleted_at | | |

Rencana dihapus (tombstone) bila semua tugasnya dihapus atau dibatalkan lewat "Batalkan".

**Catatan klien (TASK-P052, OQ-P34):** server menolak `minutes_per_day` di luar 15..720 pada mutasi `plan`, sedangkan `POST /relaxplan/split` menerima 1..1440. Klien memotong nilai di baris rencana ke 15..720 saat Terapkan; estimasi tugas tetap menit sebenarnya.

### ENT-P03 `relaxplan_tasks` (Fase 1)

| Kolom | Tipe | Keterangan |
|---|---|---|
| id | uuid PK | |
| user_id | FK | |
| category_id | uuid nullable | |
| plan_id | uuid nullable | Terisi untuk tugas hasil Terapkan |
| plan_part | smallint nullable | Urutan bagian (1..N) |
| portion_percent | tinyint nullable | 1..100 |
| source | varchar(8) | `manual` atau `ai` |
| title | varchar(255) | Batas isi 120 (validasi) |
| description | text nullable | Batas isi 2.000 (validasi) |
| priority | tinyint | 1 Tinggi, 2 Sedang, 3 Rendah |
| status | tinyint | 0 Belum, 1 Dikerjakan, 2 Selesai |
| due_date | date nullable | Hari tugas harus selesai atau dikerjakan (untuk bagian AI: hari bagian itu) |
| due_time | time nullable | Hanya bila `due_date` terisi |
| estimate_minutes | smallint nullable | 1..1440 |
| completed_at | timestamp nullable | UTC; diisi saat status 2 |
| start_time, end_time | time nullable | **F2 (server sejak TASK-P070):** blok pada timeline Jadwal (hari = `due_date`). Aturan server: `start_time` butuh `due_date`; `end_time` butuh `start_time` dan harus setelah `start_time` pada hari yang sama (tidak melewati tengah malam) `[Assumption, OQ-P36]`; nilai yang tidak dikirim memakai nilai lama. Pull selalu `H:i`. **Klien (TASK-P072):** formulir tugas mengisi keduanya; klien selalu mengirim berpasangan, mengosongkan keduanya bila `due_date` kosong, dan membuang `end_time` bila `start_time` kosong |
| is_important, is_urgent | boolean nullable | **F4 (FR-P040a):** penilaian Eisenhower; kosong = belum dinilai. Kolom server ada sejak TASK-P130; Drift skema 11 (TASK-P131) menambah kolom lokal nullable, kursor pull direset |
| created_at, updated_at, deleted_at | | |

Indeks tambahan: `(user_id, due_date)`, `(user_id, plan_id)`, `(user_id, status)`. Aturan: `due_time` tanpa `due_date` ditolak (422); `status = 2` mengisi `completed_at`, kembali ke 0 atau 1 mengosongkannya.

### ENT-P04 `relaxplan_subtasks` (Fase 1)

| Kolom | Tipe | Keterangan |
|---|---|---|
| id | uuid PK | |
| user_id | FK | Disimpan juga di sini agar sinkron per pengguna tanpa gabungan tabel |
| task_id | uuid | Tugas induk (harus milik pengguna yang sama) |
| title | varchar(255) | Batas isi 120 (validasi) |
| done | boolean | |
| sort_order | smallint | Maks. `subtasks_max` (20) per tugas |
| created_at, updated_at, deleted_at | | |

### ENT-P05 `relaxplan_settings` (Fase 1; satu baris per pengguna)

| Kolom | Tipe | Bawaan | Keterangan |
|---|---|---|---|
| user_id | FK PK | | Entitas sinkron `settings` memakai `id = user_id` |
| bedtime | time | 21:00 | Mengambang |
| sleep_target_minutes | smallint | 480 | 240..720 |
| sleep_reminder_enabled | boolean | true | |
| midsleep_affirmation_enabled | boolean | true | Pengingat titik tengah tidur, tanpa suara |
| sleep_conflict_hint_enabled | boolean | true | Dialog bentrok jam tidur |
| reminder_offsets | varchar(40) | `1440,60,0` | Menit sebelum tenggat, dipisah koma |
| hide_title_on_lockscreen | boolean | false | OQ-P11 |
| day_start_hour | tinyint | 4 | 0..6 |
| default_view | varchar(12) | `schedule` | `schedule`, `matrix`, `kanban`; `list` hanya nilai lama (dibaca sebagai `schedule`) |
| priority_method | varchar(8) | `level` | `level` atau `matrix` (F4) |
| pomodoro_focus_minutes | tinyint | 25 | **F2**, 5..90 |
| pomodoro_short_break_minutes | tinyint | 5 | **F2**, 1..30 |
| pomodoro_long_break_minutes | tinyint | 15 | **F2**, 5..60 |
| pomodoro_cycles | tinyint | 4 | **F2**, 2..8 |
| theme | varchar(12) | `lavender` | `lavender`, `ungu`, `mawar`, `mint`, `langit`, `persik` (FR-P036). Migration web `000036` (TASK-P136) |

Kolom Pomodoro ada di server sejak TASK-P070 dan ikut `settings` pada push dan pull; baris pengaturan lama mendapat bawaan tanpa mengubah `updated_at`, dan klien memakai bawaan yang sama.
| created_at, updated_at | | | Tanpa `deleted_at` |

Saklar per perangkat (izin notifikasi, getar, suara) **tidak** disimpan di server; ada di perangkat.

### ENT-P06 `relaxplan_mutations` (Fase 1; catatan idempotensi)

| Kolom | Tipe | Keterangan |
|---|---|---|
| user_id | FK | PK gabungan dengan `mutation_id` |
| mutation_id | uuid | |
| entity | varchar(24) | |
| applied_at | timestamp | Dibersihkan setelah 30 hari |

### ENT-P07 `relaxplan_focus_sessions` (Fase 2)

| Kolom | Tipe | Keterangan |
|---|---|---|
| id | uuid PK | |
| user_id | FK | |
| task_id | uuid nullable | Opsional |
| kind | varchar(12) | `focus`, `short_break`, `long_break` |
| planned_seconds | int | |
| actual_seconds | int | |
| started_at, ended_at | timestamp | UTC |
| completed | boolean | Selesai penuh atau dihentikan lebih awal |
| created_at, updated_at, deleted_at | | |

**Implementasi server (TASK-P070) `[Unverified: belum dijalankan founder]`:** `task_id` `ON DELETE SET NULL` (sesi menjadi riwayat; menghapus tugas tidak mengubah sesinya, dan saat tugas kedaluwarsa dibuang server mengosongkan `task_id` serta menaikkan `updated_at` sesi agar ikut pull). Aturan push: `kind` wajib (`focus`, `short_break`, `long_break`); `planned_seconds` wajib 1..86400; `actual_seconds` wajib 0..86400; `started_at` dan `ended_at` wajib (UTC) dan `ended_at` tidak sebelum `started_at`; `completed` boolean (bawaan false); `task_id` uuid tugas milik pengguna atau null. Sesi hanya disinkron setelah berakhir atau dihentikan; timer yang sedang berjalan hanya ada di perangkat `[Assumption, OQ-P36]`. Batas 86400 ada di `config/relaxboss.php` (`relaxplan.focus_max_seconds`).

### ENT-P08 `relaxplan_notes` (Fase 3)

| Kolom | Tipe | Keterangan |
|---|---|---|
| id | uuid PK | |
| user_id | FK | |
| task_id, category_id | uuid nullable | |
| note_date | date | Mengambang |
| topic | varchar(255) | Batas isi 120 (validasi) |
| body | longtext nullable | Maks. `note_max_chars` (10.000) |
| understanding | tinyint nullable | 1 Masih bingung, 2 Cukup paham, 3 Paham sekali; hanya refleksi, tidak pernah dinilai |
| is_pinned | boolean | Bawaan false (TASK-P091) |
| created_at, updated_at, deleted_at | | |

Isi catatan tidak boleh muncul di log, analitik, atau tampilan admin (RULE-P040).

### ENT-P09 `relaxplan_attachments` (Fase 3)

| Kolom | Tipe | Keterangan |
|---|---|---|
| id | uuid PK | |
| user_id | FK | |
| owner_type | varchar(8) | `task` atau `note` |
| owner_id | uuid | Harus milik pengguna yang sama |
| original_name | varchar(200) | |
| mime | varchar(100) | Daftar putih (OQ-P81): `image/jpeg`, `image/png`, `application/pdf`, xlsx (`application/vnd.openxmlformats-officedocument.spreadsheetml.sheet`), docx (`...wordprocessingml.document`); dideteksi server dari isi berkas |
| size_bytes | int | Maks. 5.242.880; maks. 3 berkas per pemilik; kuota total 50 MB (52.428.800) per pengguna, berkas terhapus tidak dihitung `[Assumption: OQ-P81d]` |
| storage_path | varchar(255) | Disk privat server (`relaxplan/attachments/{user_id}/{id}`); tidak pernah tautan publik; tidak dikirim ke klien |
| created_at, updated_at, deleted_at | | Hapus = tombstone (berkas dibuang); ikut pull sebagai entitas `attachment` (hanya baca) |

Penyimpanan di hosting bersama: OQ-P8 (dijawab sebagian OQ-P81). Backend: TASK-P099 (web, migration `2026_12_17_000032`).

### ENT-L07 `sleep_logs` (lokal, Fase 3, TASK-P122)

Cermin ENT-P12 server (FR-P035). Kolom: `id`, `sleep_date` (tanggal bangun, `YYYY-MM-DD`), `bedtime`, `wake_time` (`HH:mm`; bangun lebih awal dari tidur berarti lewat tengah malam), `created_at`, `updated_at`, `is_deleted`. Indeks `idx_sleep_logs_sleep_date`. Satu catatan per tanggal dijaga repository; bila dua baris hidup memiliki tanggal sama (dua perangkat), tampilan memakai yang `updated_at`-nya terbaru. Durasi tidak disimpan: dihitung (batas 1 sampai 16 jam, OQ-P116). Tanpa kunci asing.

### ENT-L08 `sleep_conflicts` (lokal, Fase 3, TASK-P125)

Riwayat pilihan pada dialog bentrok jam tidur (OQ-P117); tidak ada padanan server dan tidak disinkron. Kolom: `id`, `conflict_date` (tanggal lokal pilihan, `YYYY-MM-DD`), `action` (`shifted` atau `kept`), `created_at`. Indeks `idx_sleep_conflicts_date`. Tanpa ID atau judul tugas (RULE-P040).

### ENT-P11 `relaxplan_links` (Fase 3)

Tautan lampiran, dipakai saat kuota berkas penuh atau tautan lebih praktis (OQ-P81).

| Kolom | Tipe | Keterangan |
|---|---|---|
| id | uuid PK | Dibuat klien |
| user_id | FK | |
| owner_type | varchar(8) | `task` atau `note` |
| owner_id | uuid | Tugas atau catatan hidup milik pengguna yang sama |
| url | varchar(2000) | Hanya `http` atau `https` |
| description | varchar(200) | Wajib |
| created_at, updated_at, deleted_at | | Entitas sinkron penuh (`link`): upsert dan hapus lewat `push`, ikut `pull`; maks. 10 aktif per pemilik, terpisah dari batas berkas `[Assumption: OQ-P81c, P81e]` |

Hapus tugas atau catatan menaruh tombstone pada tautan dan lampiran pemiliknya. Url dan deskripsi adalah isi pengguna: tidak boleh masuk log atau analitik (RULE-P040).

### ENT-P10 `relaxplan_split_requests` (Fase 1; hanya untuk kuota dan pemantauan teknis)

| Kolom | Tipe | Keterangan |
|---|---|---|
| id | bigint PK | |
| user_id | FK | |
| created_at | timestamp | Kuota harian dihitung dari sini menurut hari berjalan |
| success | boolean | |
| ai_text | boolean | |
| days_count | smallint | |
| duration_ms | int | |

**Tidak menyimpan judul, catatan, atau keluaran** (ADR-P10). Implementasi TASK-P013: satu baris per permintaan yang dijawab 200; `success` selalu true pada baris itu; `ai_text` true bila judul dan deskripsi dari AI, false bila teks cadangan; `days_count` jumlah item; `duration_ms` lama seluruh permintaan. Kuota harian = jumlah baris `ai_text = true` sejak 00.00 WIB hari ini; baris cadangan tidak dihitung. Tabel ini satu-satunya yang menghitung kuota **per pengguna**: `ai_usage_daily` di web (ENT-010) hanya agregat per tanggal, model, dan fitur tanpa identitas, dan fitur `todo` akan muncul di sana lewat pencatat yang sama bila pencatatan berada di `GroqClient` `[Assumption: cek di TASK-P013]`.

### ENT-P11 `users` (kolom tambahan consent AI Relaxplan; Fase 1, TASK-P022)

Bukan tabel baru: dua kolom di tabel `users` milik RelaxBoss (migration `2026_12_11_000025`, hanya menambah, `down()` menghapus).

| Kolom | Tipe | Keterangan |
|---|---|---|
| relaxplan_ai_consent_at | timestamp, null | Waktu persetujuan pertama pada versi yang tercatat (UTC); null = belum pernah setuju |
| relaxplan_ai_consent_version | smallint unsigned, null | Versi teks yang disetujui; dianggap setuju hanya bila >= `relaxboss.relaxplan_ai_consent_version` |

Terpisah dari `ai_consent_*` milik RelaxMate (ADR-P16); tanpa kolom pilihan pelatihan (OQ-P13). Hanya yang terakhir disimpan (ADR-P18). Ikut terhapus bersama baris pengguna.

---

### ENT-P13 `relaxplan_event_reminders` (server: migration `2026_12_21_000037`, TASK-P158; mobile: Drift skema 13, TASK-P159)

Pengingat acara (FR-P055), **terpisah dari `relaxplan_tasks`**. Kolom bersama entitas sinkron mengikuti bagian 1. `[Assumption]` Semua kolom di bawah bisa berubah; tiap butir yang belum pasti ada di OQ-P155.

| Kolom | Tipe | Keterangan |
|---|---|---|
| id | uuid PK | Dibuat klien |
| user_id | FK | |
| title | string | Batas panjang sama dengan judul tugas (`title_max_chars`) |
| note | text nullable | Catatan opsional |
| starts_on | date | Tanggal acara (waktu mengambang, ADR-P05) |
| starts_at | time nullable | Kosong = seharian (pengingat pukul 09.00 seperti OQ-P24) |
| reminder_offsets | string(40) nullable | Menit sebelum acara dipisah koma, format sama dengan tugas; kosong = bawaan acara: `30,0` bila berjam, `1440,0` bila seharian (OQ-P155) |
| repeat_rule | string(255) nullable | Aturan pengulangan (FR-P056) sebagai teks JSON objek; server hanya memeriksa JSON objek sah, bentuk isinya diputuskan di TASK-P161 |

Disinkron sebagai entitas `event_reminder` (outbox seperti tugas; ADR-P19). Pengulangan tugas (FR-P056) menambah kolom `repeat_rule` (json, nullable) di ENT-P03 (server: migration `2026_12_21_000038`, TASK-P158). Cermin lokal (Drift) bernama `event_reminders`, sengaja berbeda dari ENT-L03 `scheduled_reminders` (cache alarm) agar tidak rancu.

---

## 3. Entitas Lokal (Drift, di perangkat)

Tabel lokal untuk entitas yang disinkron mencerminkan kolom server (nama `camelCase` di Dart, `snake_case` di SQLite) tanpa `user_id` (satu akun per instalasi). Tabel yang sudah ada di kode (TASK-P030; skema versi 2 sejak TASK-P031, versi 3 sejak TASK-P040, versi 4 sejak TASK-P071): `categories`, `plans`, `tasks`, `subtasks`, `user_settings`, `outbox`, `sync_state`, `scheduled_reminders`, `focus_sessions`. Kolom Fase 2 untuk tugas (`start_time`, `end_time`) dan pengaturan (empat kolom Pomodoro) sudah ada; kolom Fase 3 dan 4 belum. Aturan penyimpanan lokal:

- Cap waktu (`created_at`, `updated_at`, `completed_at`) disimpan sebagai **teks ISO-8601 UTC**, agar presisi dari server tidak hilang. Tanggal (`due_date`, `start_date`, `end_date`) dan jam (`due_time`, `start_time`, `end_time`, `bedtime`) disimpan sebagai teks mengambang `YYYY-MM-DD` dan `HH:mm`.
- Setiap tabel entitas memiliki kolom lokal `is_deleted` (tanda hapus sampai mutasi hapus diterapkan; baris lalu dibuang). Kolom ini tidak dikirim.
- `user_settings` selalu satu baris dengan `id = 'me'`, dibuat saat basis data dibuat; sama dengan ID entitas `settings` di protokol sinkron (OQ-P12, pilihan B). Skema versi 2 (TASK-P031) memigrasi baris lama `settings` menjadi `me`, termasuk `entity_id` mutasi `settings` di `outbox` (`AppDatabase.renameSettingsIdToMe`). Server tetap memakai `user_id` dari token sebagai kunci baris.
- `created_at` tidak ikut di data pull server; baris yang pertama kali datang dari server memakai `updated_at` sebagai `created_at` lokal (OQ-P20).
- Kategori bawaan tidak diisi lokal; datang dari pull pertama (ADR-P11).
- **Skema versi 4 (TASK-P071) `[Unverified: belum dijalankan founder]`:** `tasks` mendapat `start_time` dan `end_time` (teks `HH:mm` nullable); `user_settings` mendapat `pomodoro_focus_minutes` (25), `pomodoro_short_break_minutes` (5), `pomodoro_long_break_minutes` (15), dan `pomodoro_cycles` (4), bawaan sama dengan server dan baris lama mendapat bawaan tanpa mengubah `updated_at`; tabel baru `focus_sessions` mencerminkan ENT-P07 (`id`, `task_id` nullable, `kind`, `planned_seconds`, `actual_seconds`, `started_at`, `ended_at` teks UTC, `completed`, `created_at`, `updated_at`, `is_deleted`). `focus_sessions.task_id` tidak memakai kunci asing: sesi tetap menjadi riwayat walau tugasnya dihapus, sama dengan server (menghapus tugas tidak menghapus sesinya). Kolom tidur di `user_settings` sudah ada sejak versi 1. Hanya angka dan cap waktu; tanpa judul atau isi (RULE-P040).
- **Skema versi 12 (TASK-P139) `[Unverified: kode ditulis 2026-12-19, belum dijalankan founder]`:** `user_settings.theme` (teks, bawaan `lavender`); ikut push dan pull entitas `settings`; kursor pull dibuang saat migrasi.

Tambahan khusus lokal:

### ENT-L01 `outbox`

| Kolom | Tipe | Keterangan |
|---|---|---|
| mutation_id | uuid PK | |
| seq | int unik | Urutan kirim yang pasti, naik satu per mutasi (ditambahkan di TASK-P030; cap waktu saja tidak membedakan mutasi dalam satu transaksi) |
| entity, op, entity_id | text | |
| payload_json | text | Berisi data pribadi; diperlakukan sama dengan tabel utama |
| created_at | datetime | Menentukan urutan kirim |
| attempts | int | Dihitung untuk diagnosis, bukan untuk percobaan ulang tanpa batas |
| status | text | `pending` atau `failed`. `failed` = ditolak server; dibuang setelah barisnya dipulihkan dari server (Architecture 6.10) |
| last_error_code | text nullable | Hanya kode galat |

### ENT-L02 `sync_state`

Pasangan kunci dan nilai: `device_id` (UUID instalasi, dibuat saat sinkron pertama), `cursor` (buram, ditulis bersama halaman pull dalam satu transaksi), `last_synced_at` (UTC ISO-8601). `schema_version` tidak dipakai (versi skema dikelola Drift).

### ENT-L03 `scheduled_reminders`

| Kolom | Tipe | Keterangan |
|---|---|---|
| reminder_key | text PK | Contoh: `task:<id>:offset:60`, `sleep:bedtime:<tanggal>`, `sleep:mid:<tanggal>` |
| notif_id | int unik | Diturunkan stabil dari kunci |
| fire_at | text | Waktu lokal mengambang (ISO tanpa zona) |
| channel | text | `deadline`, `focus`, `sleep`, `sleep_affirmation` |
| task_id | text nullable | Kosong untuk pengingat tidur (TASK-P077) |
| signature | text | Sidik jari isi (waktu, judul, teks, saluran, mode tepat, visibilitas); berubah bila pengingat harus dijadwalkan ulang. Ditambahkan di TASK-P040 (skema Drift 3, migrasi `createTable`); judul tugas tidak disalin ke sini |

`notif_id` unik. Kunci: `task:<id>:offset:<menit>` (tugas berjam) dan `task:<id>:day:<hari>` (tugas hanya bertanggal); pengingat tidur: `sleep:bedtime:<YYYY-MM-DD>` dan `sleep:mid:<YYYY-MM-DD>` (tanggal jam tidurnya). Ikut terhapus oleh `clearAllData` (keluar akun).

### ENT-L04 `inbox_notifications` (Fase 2, TASK-P079, skema Drift 5)

| Kolom | Tipe | Keterangan |
|---|---|---|
| id | text PK | `<reminder_key>@<fired_at>`, mis. `task:<id>:offset:60@2026-12-13T09:00:00` |
| reminder_key | text | Kunci pengingat asal (ENT-L03); ditambahkan di TASK-P079 untuk mengganti atau membuang baris yang belum berbunyi. Indeks `idx_inbox_reminder_key` |
| kind | text | Saluran: `deadline`, `sleep`, `sleep_affirmation` |
| title, body | text | Sama dengan isi notifikasi (mengikuti pengaturan sembunyikan judul saat dijadwalkan) |
| payload | text | Hanya ID (RULE-P045): `task:<id>` atau `sleep`; ditambahkan di TASK-P079 untuk tujuan ketukan |
| fired_at | text | Waktu tembak, lokal mengambang `YYYY-MM-DDTHH:mm:ss` (RULE-P033). Baris hanya tampil setelah waktu ini lewat. Indeks `idx_inbox_fired_at` |
| is_read | boolean | Bawaan false (di rancangan awal bernama `read`) |
| snoozed_until | text nullable | Waktu berbunyi lagi, format sama dengan `fired_at`; null bila tidak ditunda |

Ditulis `ReminderScheduler` saat pengingat dijadwalkan (bukan saat berbunyi; tanpa proses latar belakang). Pengingat yang dibatalkan sebelum berbunyi dibuang; riwayat dibuang otomatis setelah 30 hari (kecuali masih ditunda ke masa depan) dan saat keluar akun (`clearAllData`). Tidak disinkron. Migrasi 4 ke 5 hanya membuat tabel.

### ENT-L05 `attachments` dan ENT-L06 `attachment_links` (Fase 3, TASK-P100, skema Drift 8)

`attachments`: `id` PK, `owner_type` (`task`, `note`), `owner_id`, `original_name`, `mime`, `size_bytes`, `transfer_state` (`synced`, `queued`, `failed`, `deleting`; bawaan `synced`), `last_error_code` nullable, `created_at`, `updated_at`. Indeks `idx_attachments_owner`. Hanya metadata; isi berkas di folder privat aplikasi bernama sama dengan `id`. Tanpa `is_deleted`: hapus lewat `deleting` lalu baris dibuang. Disinkron hanya-baca lewat pull (entitas `attachment`).

`attachment_links`: `id` PK, `owner_type`, `owner_id`, `url`, `description`, `created_at`, `updated_at`, `is_deleted`. Indeks `idx_attachment_links_owner`. Entitas sinkron penuh `link`. Tanpa kunci asing, sama dengan server.

---

### Preferensi: tugas yang sudah ditanya dialog jam tidur (`shared_preferences`, TASK-P078)

Kunci `sleep_prompted_ids`: daftar teks berisi ID tugas (UUID) yang sudah pernah ditanya dialog bentrok jam tidur (FR-P026), maksimum 500 (yang paling lama dibuang). Hanya ID, tanpa judul atau isi (RULE-P031); lokal per perangkat, tidak disinkron, dibuang saat keluar akun. Pengaturan `sleep_conflict_hint_enabled` (ENT-P05) mengatur apakah dialog tampil; tanpa perubahan skema Drift atau server.

### Preferensi: salinan kontak bantuan (`shared_preferences`, TASK-P054)

Kunci `crisis_contacts`: teks JSON `{version, contacts[{name, phone, url, note, dummy}]}`, sama dengan `data` pada API-M011. Bukan data pengguna; tidak masuk Drift, tidak disinkronkan, dan tidak dihapus saat keluar akun.

## 4. Relasi dan Penghapusan

- Kategori 1..N tugas; rencana 1..N tugas; tugas 1..N subtugas, lampiran, dan (F3) catatan terkait lewat `task_id`.
- Hapus tugas: subtugas ikut ditandai hapus; lampiran ikut dihapus; `plan` ditandai hapus bila tidak ada tugas hidup tersisa.
- Hapus kategori kustom: tugasnya menjadi tanpa kategori.
- **Hapus akun:** semua baris `relaxplan_*` pengguna hilang lewat ON DELETE CASCADE saat `DELETE users` (`DeleteUserAccount`, TASK-P016); berkas lampiran (Fase 3) belum ada dan nanti dihapus oleh Action yang sama.
- Tombstone (`deleted_at`) dibersihkan permanen setelah 90 hari oleh `relaxplan:prune-tombstones` (harian 03:30 WIB, TASK-P016); `relaxplan_mutations` setelah 30 hari. Tugas hidup yang menunjuk rencana atau kategori yang dibuang dikosongkan rujukannya lebih dulu (ikut pull); subtugas hidup di bawah tugas kedaluwarsa ditandai hapus dan tugasnya dibuang pada pembersihan berikutnya.

## 5. Bentuk Data Sinkron (ringkas)

Bentuk `data` untuk entitas yang disinkron sama dengan kolom di atas dalam `snake_case`, tanpa `user_id`, `created_at`, `updated_at`, dan `deleted_at` (diisi atau dikembalikan server). Contoh `task`:

```
{ "category_id": "<uuid>|null", "plan_id": "<uuid>|null", "plan_part": 2, "portion_percent": 20,
  "source": "ai", "title": "Olah data praktikum", "description": "...", "priority": 1, "status": 0,
  "due_date": "2026-12-04", "due_time": null, "start_time": null, "end_time": null,
  "estimate_minutes": 120, "completed_at": null }
```

Objek di balasan `pull` menambah `updated_at` (ISO UTC 6 digit) di tingkat perubahan.

---

## Assumptions

- A-S1: UUID dibuat klien untuk semua entitas yang disinkron (kecuali kategori bawaan).
- A-S2: Teks pribadi di server disimpan polos (OQ-S1 diputuskan: tanpa cast `encrypted`); pola web (`encrypted`) hanya untuk Percakapan, mood, dan Asesmen.
- A-S3: Kolom F2, F3, F4 ditambahkan bersama task fiturnya; skema Fase 1 sengaja kecil.
- A-S4: Daftar putih tipe lampiran dan batas ukuran dapat berubah setelah OQ-P8.

## Open Questions

| ID | Pertanyaan | Status |
|---|---|---|
| OQ-S1 | Apakah cast terenkripsi Laravel dipakai di tabel Relaxplan seperti di web, atau cukup enkripsi disk | **Closed 2026-12-06:** tanpa cast `encrypted` (keputusan founder) |
| OQ-S2 | Apakah `reminder_offsets` perlu per tugas (bukan hanya global) | **Closed 2026-12-16:** per tugas (keputusan founder, mockup 11); kolom `reminder_offsets` pada `relaxplan_tasks`, kosong mengikuti pengaturan (OQ-P77) |

## Change Log

| Versi | Tanggal | Perubahan |
|---|---|---|
| 0.7 | 2026-12-08 | TASK-P016 (server): retensi dan hapus akun diselaraskan dengan implementasi (pembersihan harian, cascade FK, berkas lampiran menunggu Fase 3). Tanpa perubahan tabel. Menunggu uji founder. |
| 0.6 | 2026-12-08 | TASK-P031: skema lokal versi 2 (ID pengaturan `me`), aturan `created_at` dari pull, status `failed` outbox, isi `sync_state`. Belum diuji founder. |
| 0.1 | 2026-12-06 | Draf awal: ENT-P01 s.d. P10 (server), ENT-L01 s.d. L04 (lokal), relasi, penghapusan, bentuk data sinkron. |
| 0.2 | 2026-12-06 | Catatan hubungan ENT-P10 dengan `ai_usage_daily` web (hasil pembacaan kode repo web). |
| 0.3 | 2026-12-06 | TASK-P030: tabel lokal Drift sudah dibuat; aturan penyimpanan lokal (cap waktu teks UTC, tanggal dan jam mengambang, `is_deleted`, satu baris `user_settings`); kolom `seq` pada `outbox`. |
| 0.4 | 2026-12-06 | TASK-P010: migration server Fase 1 ditulis; OQ-S1 ditutup (teks pribadi polos); `title` menjadi `varchar(255)`; catatan FK, presisi 6 digit, dan kepemilikan. |
| 0.5 | 2026-12-07 | OQ-P12 diputuskan (pilihan B): ID entitas `settings` di protokol sinkron adalah konstanta `me`; tanpa perubahan tabel server. |
| 0.8 | 2026-12-09 | TASK-P040: ENT-L03 `scheduled_reminders` mendapat kolom `signature`, kunci `day`, dan dibuat di skema lokal versi 3. |
| 0.9 | 2026-12-10 | TASK-P054: salinan kontak bantuan di `shared_preferences`; tanpa perubahan skema Drift atau server. |
| 0.10 | 2026-12-10 | `method_key` final `even_spread` (OQ-P1). Hanya docs. |
| 0.11 | 2026-12-10 | ENT-P10: arti `success`, `ai_text`, dan cara kuota dihitung (TASK-P013). Tanpa perubahan kolom. |
| 0.12 | 2026-12-11 | ENT-P11: kolom consent AI Relaxplan di `users` (TASK-P022). Tanpa perubahan skema lokal. |
| 0.13 | 2026-12-12 | ENT-P02: catatan pemotongan `minutes_per_day` (OQ-P34, TASK-P052). Tanpa perubahan skema. |
| 0.14 | 2026-12-12 | TASK-P070: ENT-P03 `start_time` dan `end_time`, ENT-P05 kolom Pomodoro, dan ENT-P07 sudah menjadi migration server beserta aturan push (OQ-P36). Skema lokal (Drift) belum berubah; itu TASK-P071. |
| 0.15 | 2026-12-12 | TASK-P070 **Done** (uji Postman dan uji manual lolos, dikonfirmasi founder). TASK-P071: skema lokal versi 4 (`start_time`, `end_time`, empat kolom Pomodoro, tabel `focus_sessions`); contoh `task` di bagian 5 memuat jam blok. Belum diuji founder. |
| 0.16 | 2026-12-13 | TASK-P077: ENT-L03 memuat kunci dan saluran pengingat tidur (`sleep:bedtime:<tanggal>`, `sleep:mid:<tanggal>`; `task_id` kosong). Tanpa perubahan skema. |
| 0.17 | 2026-12-13 | TASK-P079: ENT-L04 dibangun (skema lokal 5): kolom `reminder_key` dan `payload` ditambahkan, `read` menjadi `is_read`, waktu berbentuk teks lokal mengambang. |
| 0.18 | 2026-12-13 | TASK-P072: catatan ENT-P03 bahwa formulir tugas klien mengisi `start_time` dan `end_time` (berpasangan, dibuang bila tanggal atau jam mulai kosong). Tanpa perubahan skema. |
| 0.19 | 2026-12-14 | TASK-P078: preferensi lokal `sleep_prompted_ids` (tugas yang sudah ditanya dialog jam tidur). Tanpa perubahan skema Drift atau server. |
| 0.20 | 2026-12-14 | TASK-P091: ENT-P08 `is_pinned`; skema lokal versi 6 (`notes`, kursor pull direset). |
| 0.21 | 2026-12-17 | TASK-P099: ENT-P09 (xlsx dan docx, kuota 50 MB, tombstone, ikut pull) dan ENT-P11 `relaxplan_links` (server). Skema Drift menyusul di TASK-P100. |
| 0.22 | 2026-12-17 | TASK-P100: ENT-L05 `attachments` dan ENT-L06 `attachment_links` (skema lokal 8, kursor pull direset). |
| 0.23 | 2026-12-18 | TASK-P122: ENT-L07 `sleep_logs` (skema lokal 9, kursor pull direset). |
| 0.24 | 2026-12-19 | TASK-P125: ENT-L08 `sleep_conflicts` (skema lokal 10, tanpa sinkron). |
| 0.25 | 2026-12-19 | ENT-P03 `is_important`, `is_urgent` ditugaskan (P130 server, P131 Drift skema 11); `priority_method` dipakai di P132. Hanya docs. |
| 0.26 | 2026-12-19 | TASK-P131: ENT-P03 `is_important`, `is_urgent` di Drift (skema lokal 11, kursor pull direset); ikut push dan pull. |
| 0.27 | 2026-12-19 | TASK-P135: bawaan `default_view` menjadi `schedule` (migration web `000035`, Drift); `list` tidak ditawarkan lagi. |
| 0.28 | 2026-12-19 | ENT-P05 `theme` (FR-P036) dan Drift skema 12 direncanakan; belum ada migration atau kode. |
| 0.29 | 2026-12-19 | TASK-P139: Drift skema 12 (`user_settings.theme`). Belum dijalankan. |
| 0.30 | 2026-12-21 | ENT-P13 `relaxplan_event_reminders` direncanakan (FR-P055, FR-P056), disinkron; `repeat_rule` direncanakan juga di ENT-P03. Belum ada migration atau kode. Hanya dokumen. |
| 0.32 | 2026-12-23 | TASK-P159: tabel lokal `event_reminders`; bawaan selisih acara diputuskan. |
| 0.31 | 2026-12-21 | TASK-P158: migration server ENT-P13 dan `relaxplan_tasks.repeat_rule` ditulis (belum dijalankan founder); `reminder_offsets` dan `repeat_rule` memakai kolom teks. |
