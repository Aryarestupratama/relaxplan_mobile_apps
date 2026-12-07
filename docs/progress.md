# Relaxplan Mobile - Progress
Version: 2.2 | Status: Living document | Last updated: 2026-12-07
Owner: Founder (solo developer)

Dokumen ini dibaca pertama setiap mulai bekerja (RULE-P001). Perbarui di akhir setiap task atau sesi (RULE-P005). Catatan pemeriksaan per task dan log sesi ditulis di sini, bukan di Rules.

---

## 1. Status Proyek

| Hal | Status terbaru |
|---|---|
| Tahap | Fondasi selesai. TASK-P004 dan TASK-P025 **Done**: flavor, `AppConfig`, router, token `Rb*`, `RbTheme`, font Plus Jakarta Sans, komponen dasar, pratinjau desain di flavor dev. TASK-P020 (`ApiClient`, galat, token) dan TASK-P005 (keputusan `*.g.dart`) **Done**. TASK-P030 (Drift, `Outbox`, repository) dan TASK-P011 (backend `X-App-Id`, token per aplikasi) **Done**. TASK-P010 (migration `relaxplan_*`, repo web) **Done** (migrate dan rollback lulus, dikonfirmasi founder). TASK-P032 (Tugas: tambah, ubah, selesaikan, hapus; layar Tugas) **Done** (`analyze`, `test`, dan uji manual lolos, dikonfirmasi founder). TASK-P033 (Detail tugas dan subtugas) **Done** (`analyze`, `test`, dan uji manual lolos, dikonfirmasi founder 2026-12-07). TASK-P034 (Beranda) **Done** (`analyze`, `test`, dan uji manual lolos, dikonfirmasi founder 2026-12-07). TASK-P021 (daftar, verifikasi email, masuk, keluar, lupa sandi) **Done** (`analyze`, `test`, dan uji manual lolos, dikonfirmasi founder 2026-12-07). TASK-P026 (rapikan fondasi) **Doing**: kode dan docs sudah diserahkan 2026-12-07, menunggu uji founder. |
| Identitas | Paket Dart `relaxplan`; ID aplikasi `id.my.relaxboss.relaxplan`; Android dulu. Nama final masih menunggu OQ-P9 (TASK-P002). |
| Berikutnya | **`Doing`: TASK-P026** (rapikan fondasi; kode dan docs sudah diserahkan, menunggu uji founder; belum Done). **Antrean `Next`: TASK-P012** (sinkron di repo web; dikerjakan hanya setelah P026 dikonfirmasi). Alasan (ditetapkan asisten 2026-12-07): P012 membuka blokir P031 (`SyncEngine`), yang butuh P010 (Done), P012, dan P030 (Done). OQ-P12 sudah diputuskan sehingga P012 tidak lagi terblokir, dan P031 menutup risiko kehilangan data di OQ-P16. Kandidat lain setelah itu: P035 (onboarding; kini terbuka karena masuk ada), P023 (cek versi), P024 (hapus akun; butuh P016 di web). |
| Pemblokir | OQ-P1 (metode pembagian) memblokir TASK-P013; OQ-P2 (consent AI) memblokir TASK-P022. OQ-P12 sudah diputuskan (2026-12-07), jadi P012 dan P031 tidak lagi terblokir. |
| Keputusan terbaru | 2026-12-07: OQ-P12 pilihan B (ID tetap `me` untuk `settings`). 2026-12-06: OQ-S1 tanpa cast `encrypted` (teks tugas polos di server); OQ-P6 tenggat mengambang. Kuota AI 10 permintaan per pengguna per hari, terpisah dari kuota chat; kunci Groq dari `GROQ_KEYS_TODO` (ADR-P14). |
| Alur kerja | Kerja di `main`, commit lalu push, pesan commit bahasa Inggris. Dokumen di `docs/` ikut di-commit. Manual test wajib; tanpa CI. Setelah sebuah task `Done`, asisten menetapkan sendiri `Next` berikutnya di Task Board beserta alasannya; founder tidak perlu memilih. |
| Versi dokumen | PRD 0.3, Architecture 0.15, Schema 0.5, Design 0.6, Rules 0.1, progress 2.2, TODO-LATER 0.4. |

> Task yang butuh uji manual atau konfirmasi founder tidak dianggap terverifikasi hanya karena catatannya sudah ditulis.

---

## 2. Roadmap

Tanggal belum ditetapkan (`[Assumption]`: diisi setelah TASK-P004 selesai dan kecepatan kerja terlihat).

| Milestone | Isi | Task |
|---|---|---|
| P0 | Persiapan: repo, identitas, uji kelayakan izin alarm | TASK-P001 s.d. P005 |
| P1a | Backend Fase 1: tabel, token per aplikasi, sinkron, pembagian AI, kuota | TASK-P010 s.d. P015 |
| P1b | Mobile fondasi dan akun: jaringan, masuk, consent AI, cek versi, hapus akun, tema | TASK-P020 s.d. P025 |
| P1c | Mobile inti: basis data lokal, antrean, sinkron, tugas, Beranda | TASK-P030 s.d. P036 |
| P1d | Pengingat deadline lokal | TASK-P040 s.d. P042 |
| P1e | Bagi dengan AI + Terapkan, Pengaturan dasar | TASK-P050 s.d. P053 |
| P1f | Audit privasi dan uji perangkat nyata (rilis Fase 1) | TASK-P060 s.d. P062 |
| Fase 2 s.d. 4 | Jadwal, Pomodoro, tidur, Notifikasi; catatan dan statistik; Eisenhower dan Kanban | Dirinci setelah Fase 1 selesai |

---

## 3. Task Board

Status: `Next`, `Todo`, `Doing`, `Done`, `Blocked`. Satu task `Doing` pada satu waktu (RULE-P002). Task backend (`TASK-P01x`) dikerjakan di repo web dan mengikuti Rules web.

### P0 - Persiapan

| ID | Task | Rujukan | Status |
|---|---|---|---|
| TASK-P001 | Buat repo mobile, project Flutter, `.gitignore`, dan masukkan docs ke `docs/` | RULE-P013, P014 | Done |
| TASK-P002 | Cek ketersediaan nama "Relaxplan" (Play Store, domain, media sosial); logo placeholder | OQ-P9, Design | Todo (founder) |
| TASK-P003 | Uji kelayakan pengingat: `SCHEDULE_EXACT_ALARM` vs kebijakan Play, perilaku Android 12 s.d. 15, perilaku Oppo/Xiaomi | OQ-AP1, OQ-AP2, FR-P010, FR-P011 | Todo |
| TASK-P004 | Fondasi proyek: dependensi dasar (`flutter_riverpod`, `go_router`, `flutter_localizations`, `intl`), `analysis_options.yaml` ketat, flavor `dev` dan `prod` (Dart dan Android), `AppConfig` (`--dart-define=API_BASE_URL`), `AppConstants`, router dasar, bahasa Indonesia, hapus kode contoh. Dependensi lain dipasang pada task yang memakainya | Architecture 2, 4, 10, 12, RULE-P020 s.d. P026 | Done |
| TASK-P005 | Putuskan berkas Drift terbangkit (`*.g.dart`) di-commit atau tidak | OQ-AP3 | Done (diputuskan: di-commit) |

### P1a - Backend Fase 1 (repo web)

| ID | Task | Rujukan | Status |
|---|---|---|---|
| TASK-P010 | Migration `relaxplan_*` Fase 1 (ENT-P01 s.d. P06, P10); putuskan cast terenkripsi (diputuskan: tanpa cast) | Schema, OQ-S1, OQ-P6 | Done (`migrate` dan `migrate:rollback` lulus, dikonfirmasi founder 2026-12-06) |
| TASK-P011 | `X-App-Id`, nama dan kemampuan token per aplikasi, middleware kemampuan rute | ADR-P02, Architecture 7 | Done |
| TASK-P012 | Sinkron: `GET /relaxplan/sync/pull`, `POST /relaxplan/sync/push`, `SeedDefaultCategories`, limiter `relaxplan-sync`; `settings` memakai ID tetap `me` (OQ-P12) | API-P001, P002 | **Next** (antrean, ditetapkan asisten 2026-12-07; dikerjakan setelah P026 dikonfirmasi) |
| TASK-P013 | `POST /relaxplan/split`: `TaskSplitPlanner`, `TaskSplitTextWriter`, kuota 10 per hari, 3 per menit, fallback | API-P003, FR-P013, P016, ADR-P04, ADR-P14 | Blocked (OQ-P1) |
| TASK-P014 | `AiFeature::Todo` (pool kunci `ai.keys.todo` dari `GROQ_KEYS_TODO`, blok `ai.features.todo`, berkas prompt), `GET /config` blok `limits.relaxplan`, `config/relaxboss.php`, `.env.example` dan `.env.production.example` | Architecture 5, 9, ADR-P14 | Todo |
| TASK-P015 | Doc Sync web: Architecture, Schema, `progress.md` web, koleksi Postman (dikerjakan terakhir di P1a) | RULE-P005 | Todo |
| TASK-P016 | `DeleteUserAccount` ikut menghapus data Relaxplan dan berkas lampiran; perintah `relaxplan:prune-tombstones` (tombstone 90 hari, catatan mutasi 30 hari) | US-P08, FR-P003, Architecture 9, Schema 4 | Todo |

### P1b - Mobile fondasi dan akun

| ID | Task | Rujukan | Status |
|---|---|---|---|
| TASK-P020 | `ApiClient` (dio), pemetaan galat, penyimpanan token aman | Architecture 5, 5.3, 7 | Done |
| TASK-P021 | Daftar, verifikasi email, masuk, keluar, reset sandi | FR-P001 | Done (`analyze`, `test`, uji manual lolos, dikonfirmasi founder 2026-12-07) |
| TASK-P022 | Consent AI (widget pembungkus hanya untuk Bagi dengan AI) | FR-P002, ADR-P12 | Blocked (OQ-P2) |
| TASK-P023 | Cek versi minimum dan layar "Perbarui aplikasi" | FR-P052 | Todo |
| TASK-P024 | Hapus akun dengan konfirmasi sandi; tautan Privasi dan Ketentuan | FR-P003 | Todo |
| TASK-P026 | Rapikan fondasi (tidak mengubah perilaku): hapus baris `EOF` di akhir `.gitignore`; ganti komentar `TODO` bawaan template di `build.gradle.kts` menjadi `TODO(TASK-P062)` (RULE-P027); `intl` memakai batas `^` bukan `any` (RULE-P060); hapus `cupertino_icons` bila tidak dipakai; putuskan versi awal (`0.1.0+1`); hapus `features/startup/ui/dev_category_seed_button.dart` (duplikat tak terpakai) | RULE-P027, P060 | **Doing** (diserahkan 2026-12-07; menunggu uji founder) |
| TASK-P025 | Tema dan token desain (`RbColors`, `RbText`, `RbSpace`, `RbRadius`, `RbSize`, `RbShadow`, `RbMotion`, `RbTheme.light()`), font Plus Jakarta Sans, komponen dasar (`SurfaceCard`, `EmptyState`, `ErrorAlert`, `Snack`) | Design 2 s.d. 5, RULE-P050 s.d. P053, ADR-P09 | Done |

### P1c - Mobile inti

| ID | Task | Rujukan | Status |
|---|---|---|---|
| TASK-P030 | Drift: tabel lokal (kategori, rencana, tugas, subtugas, pengaturan, `outbox`, `sync_state`) dan repository | Schema 3, RULE-P034 | Done |
| TASK-P031 | `SyncEngine`: kirim antrean, tarik perubahan, kursor, penanganan 410 dan 429 | FR-P019, P020, Architecture 6.1 | Todo |
| TASK-P032 | Tugas: tambah, ubah, selesaikan, hapus (prioritas, kategori bawaan, tenggat, estimasi) | FR-P004, P006, P008 | Done (`analyze`, `test`, uji manual lolos, dikonfirmasi founder 2026-12-06) |
| TASK-P033 | Detail tugas dan subtugas | FR-P005, SCR-P11 | Done (`analyze`, `test`, uji manual lolos, dikonfirmasi founder 2026-12-07) |
| TASK-P034 | Beranda: sapaan, progres harian, "Sedang dikerjakan", pintasan kategori, daftar hari ini, jam awal hari | FR-P007, P009 | Done (`analyze`, `test`, uji manual lolos, dikonfirmasi founder 2026-12-07) |
| TASK-P035 | Onboarding dan status layar (memuat, kosong, galat, sukses, offline) | Design 4, RULE-P053 | Todo |
| TASK-P036 | Aksesibilitas dasar (TalkBack, target 48dp, skala teks 200%) | NFR-P03 | Todo |

### P1d - Pengingat deadline

| ID | Task | Rujukan | Status |
|---|---|---|---|
| TASK-P040 | Penjadwal pengingat lokal: jendela bergulir 30 hari, maks. 200, `replan()`, tahan hidup ulang; ketuk notifikasi membuka detail tugas (payload hanya ID) | FR-P010, ADR-P06 | Todo |
| TASK-P041 | Penjelasan izin sebelum diminta (termasuk layar Penyiapan SCR-P07 untuk notifikasi) dan panduan penghemat baterai (putuskan `android_intent_plus`) | FR-P011, OQ-AP2 | Todo |
| TASK-P042 | Uji batas 200 pengingat dan jendela 30 hari untuk pengguna dengan banyak tugas | OQ-AP5 | Todo |

### P1e - Bagi dengan AI dan Pengaturan

| ID | Task | Rujukan | Status |
|---|---|---|---|
| TASK-P050 | Formulir Bagi dengan AI dan validasi | FR-P012, P018 | Todo |
| TASK-P051 | Pratinjau yang dapat diedit (porsi, pindah hari, hapus hari; total 100%), label "Saran AI", teks metode terverifikasi | FR-P014, P017 | Todo |
| TASK-P052 | Terapkan (satu transaksi lokal), Batalkan 10 detik, sisa kuota, pesan 429 ramah | FR-P015, P016 | Todo |
| TASK-P053 | Pengaturan dasar (profil, notifikasi, tampilan awal, bantuan, tentang) | FR-P051 | Todo |
| TASK-P054 | Kontak bantuan (API-M011, cache `shared_preferences` + aset fallback) dan catatan "saran gaya hidup, bukan layanan medis" | FR-P050, RULE-P046 | Todo |

### P1f - Rilis Fase 1

| ID | Task | Rujukan | Status |
|---|---|---|---|
| TASK-P060 | `tool/privacy_audit.mjs` dan tinjauan izin manifest | NFR-P01, Architecture 8 | Todo |
| TASK-P061 | Uji pengingat di >= 2 perangkat nyata (termasuk Oppo dan Xiaomi) | RULE-P076, NFR-P06 | Todo |
| TASK-P062 | Persiapan rilis: penandatanganan (keystore di luar repo), formulir keamanan data, kebijakan toko | NFR-P08 | Todo |

### Urutan dan ketergantungan antar task

| Task | Butuh lebih dulu | Catatan |
|---|---|---|
| TASK-P021 (masuk) | TASK-P011 (`X-App-Id`; Done) | Tanpa P011 token Relaxplan memakai nama `mobile-android` dan saling mencabut dengan RelaxMate. Sebelum P011 selesai, uji hanya dengan akun uji dan `tool/mock_api.mjs` (belum dibuat; dibuat saat dibutuhkan pertama kali) |
| TASK-P022 (consent AI) | OQ-P2, rute consent di web | |
| TASK-P030 (Drift) | - | Tidak butuh backend |
| TASK-P031 (`SyncEngine`) | TASK-P010, TASK-P012, TASK-P030 | Dapat diuji lebih dulu dengan `tool/mock_api.mjs` |
| TASK-P032 s.d. P034 | TASK-P030 | Boleh berjalan lokal sebelum sinkron siap |
| TASK-P040 s.d. P042 | TASK-P003, TASK-P032 | Hasil uji kelayakan menentukan izin manifest |
| TASK-P050 s.d. P052 | TASK-P013, TASK-P022, TASK-P030 | Dapat dibangun lebih dulu dengan `tool/mock_api.mjs` |
| TASK-P061 | TASK-P040 s.d. P042 | Perangkat nyata |

---

## 4. Pertanyaan Terbuka yang Memblokir

| ID | Pertanyaan | Memblokir | Status |
|---|---|---|---|
| OQ-P1 | Metode pembagian tugas dan rujukannya (time blocking, spaced distribution) | TASK-P013, FR-P017 | Open |
| OQ-P2 | Consent AI bersama RelaxMate atau terpisah | TASK-P022 | Open |
| OQ-P13 | Apakah `POST /account/training-consent` (persetujuan pelatihan data AI) juga dipakai Relaxplan? Sementara hanya `relaxmate` (Architecture 7 tidak menyebutnya sebagai rute bersama); Relaxplan tidak menyimpan data untuk pelatihan | TASK-P021 / consent | Open |
| OQ-P16 | Keluar dan 401 menghapus seluruh data lokal (Architecture 6.5, RULE-P037), padahal sebelum `SyncEngine` (TASK-P031) belum ada salinan di server: tugas yang dibuat sebelum itu hilang selamanya. Implementasi P021 mengikuti Architecture 6.5 apa adanya (keluar sukarela memberi peringatan "Ada perubahan yang belum tersimpan"; 401 tidak memberi peringatan). Pilihan: terima selama data masih dummy (RULE-P008), atau 401 hanya menghapus token dan menyimpan data lokal | TASK-P031; tidak memblokir P021 | Open, tidak memblokir |
| OQ-P17 | Kotak persetujuan di Daftar berbunyi setuju dengan Ketentuan dan Privasi, tetapi teksnya baru bisa dibuka setelah TASK-P024 (tautan). Server mewajibkan `terms=true`. Usulan: biarkan sampai P024, wajib selesai sebelum rilis (RULE-P049) | TASK-P024, TASK-P062 | Open, tidak memblokir |
| OQ-P9 | Nama final "Relaxplan" | TASK-P002 | Open |
| OQ-P15 | Kategori bawaan dibuat server pada pull pertama (ADR-P11), padahal sinkron baru ada di TASK-P012 dan P031. Sampai itu, pemilih kategori hanya memuat "Tanpa kategori" (sesuai ADR-P11) dan, di flavor dev, kategori contoh dari tombol seed. Apakah klien perlu menyediakan keempat kategori bawaan secara lokal sebelum sinkron pertama? Usulan asisten: tidak (hindari duplikat dengan `SeedDefaultCategories`) | Pengujian kategori di perangkat sebelum P031; tidak memblokir | Open, tidak memblokir |
| OQ-P14 | Apakah hosting menyediakan enkripsi disk atau cadangan terenkripsi? Teks tugas polos di database (OQ-S1), jadi sampai terkonfirmasi, teks Privasi dan toko tidak boleh menyebut enkripsi data tugas (RULE-P049) | TASK-P062 (klaim publik) | Open, tidak memblokir |

Ditutup: **OQ-P12** diputuskan 2026-12-07 (pilihan B): ID entitas `settings` adalah konstanta `me`. Server menerima hanya `me` untuk `settings`, menolak ID lain dengan `validation_failed`, selalu menulis ke pengguna dari token, dan mengirim `settings` dengan ID `me` saat pull. Tabel `relaxplan_settings` tidak berubah (PK `user_id`, tanpa migration), `/me` tidak berubah, RelaxMate tidak terpengaruh. Klien mengganti `AppConstants.settingsLocalId` dari `settings` menjadi `me` dan menghapus `TODO(TASK-P031)` di `SettingsRepository` pada TASK-P031 (perlu migrasi Drift kecil atau pembaruan baris lokal; putuskan di P031 dan uji dari versi sebelumnya, RULE-P037); aturan sisi server dikerjakan di TASK-P012. **OQ-P3** (kuota AI) diputuskan 2026-12-06: 10 permintaan per pengguna per hari, terpisah dari kuota chat. **OQ-S1** diputuskan 2026-12-06: tanpa cast `encrypted`. **OQ-P6** diputuskan 2026-12-06: tenggat mengambang (ADR-P05).

---

## 5. Catatan Teknis

- Dart SDK `^3.13.1` (dari Flutter terpasang) kini tertulis di Architecture 2. Android minimum 26 diterapkan di `build.gradle.kts`.
- Flavor: `flutter run --flavor dev -t lib/main_dev.dart --dart-define=API_BASE_URL=http://10.0.2.2:8000`. Flavor dev memakai ID `id.my.relaxboss.relaxplan.dev` dan nama "Relaxplan Dev"; cleartext hanya di manifest debug; `allowBackup=false`.
- Tema: token ada di `lib/core/theme` (`RbColors`, `RbText`, `RbSpace` sebagai ThemeExtension; `RbRadius`, `RbSize`, `RbShadow`, `RbMotion` sebagai kelas konstanta). Widget memakai `context.rbColors`, `context.rbText`, `context.rbSpace`. Pastel sky, mint, dan peach masih beralias lavender (OQ-DP1, OQ-P7). Tombol memakai tema Material; komponen tombol bernama (CMP-P01) tidak dibuat.
- Font Plus Jakarta Sans (400 s.d. 800) dibundel di `assets/fonts` (lisensi SIL OFL, berkas `OFL.txt` disertakan).
- Komponen dasar menerima `IconData` dari pemanggil. Ikon Lucide (`lucide_icons_flutter`) dipasang pada layar nyata pertama (TASK-P032); pratinjau desain memakai ikon Material sementara (dihapus di TASK-P034, selesai).
- Izin manifest selain `INTERNET` (notifikasi, alarm tepat waktu, boot) sengaja belum ditambahkan; diputuskan setelah TASK-P003.
- Kuota AI dihitung per permintaan pembagian (tabel `relaxplan_split_requests`), bukan per pesan chat. Batas Groq berlaku per akun atau organisasi, jadi respons `busy` dan fallback tanpa AI tetap wajib (ADR-P04, ADR-P14).
- Belum diputuskan: apakah permintaan yang gagal atau berakhir fallback mengurangi kuota harian (usulan: hanya yang berhasil dihitung). Putuskan di TASK-P013.
- **Diperiksa terhadap repo web (2026-12-06, baca kode):** (1) `AiFeature` baru berisi `Chat` dan `Assessment`; kunci dibaca dari `relaxboss.ai.keys.{nilai}` dan konfigurasi dari `relaxboss.ai.features.{nilai}`, jadi `GROQ_KEYS_TODO` cocok dengan pola bila enum diberi case `Todo` (`'todo'`). `ProductionReadiness` dan `AdminStatsService` mengiterasi `AiFeature::cases()`, sehingga fitur baru otomatis ikut preflight (butuh berkas prompt dan key) dan statistik admin. (2) `ai_usage_daily` hanya agregat per tanggal, model, dan fitur **tanpa identitas pengguna**; hitungan per pengguna untuk kuota memang harus di `relaxplan_split_requests` (Schema ENT-P10). (3) `IssueMobileToken` membaca satu `token_name` (`mobile-android`) dan `token_abilities` (`['relaxmate']`) dari config lalu menghapus token bernama sama; rute `/api/v1` belum memeriksa kemampuan token. TASK-P011 mengubah kode bersama dengan RelaxMate, jadi uji regresi login dan token RelaxMate (koleksi Postman yang ada) wajib. (4) `mobile.day_cutoff_hour` sudah 4, sama dengan `AppConstants.defaultDayStartHour`.
- **TASK-P020 (ApiClient):** `lib/core/api` (`ApiClient`, `AppHeadersInterceptor`, `AuthInterceptor`, `SessionExpiredSignal`, `api_providers`), `lib/core/error` (`ApiException`, `ApiErrorKind`, `error_mapper`), `lib/core/storage` (`TokenStorage`, `SecureTokenStorage`). Detail perilaku di Architecture 5.3. Paket baru: `dio ^5.9.0`, `flutter_secure_storage ^10.0.0`, `package_info_plus ^9.0.0` (nomor versi ditulis dari ingatan karena pub.dev tidak terjangkau di sandbox; bila `pub get` menolak, sesuaikan dan catat di sini). `pubspec.lock` harus dibangkitkan dan di-commit oleh founder. Kontrak galat dibaca dari kode repo web (`ApiError`, `ApiExceptionRenderer`, 2026-12-06); `ApiClient` ditulis dari Architecture 5, bukan disalin dari RelaxMate (repo RelaxMate tidak tersedia di sesi ini). Server belum membaca `X-App-Id` (TASK-P011). Jenis galat `accountInactive` (403, token dicabut server) belum punya penanganan layar; ditangani di TASK-P021.
- **TASK-P030 (Drift):** `lib/core/db` (`AppDatabase`, tabel per berkas di `tables/`, `db_providers`), `lib/core/sync/outbox.dart`, repository di `features/{tasks,categories,settings}/data` dan provider di `state/`. Berkas `app_database.g.dart` **di-commit** (TASK-P005) dan harus dibangkitkan founder: `dart run build_runner build --delete-conflicting-outputs`. Paket baru (nomor versi dari ingatan): `drift ^2.28.0`, `drift_flutter ^0.2.4`, `uuid ^4.5.1`, dev `drift_dev ^2.28.0`, `build_runner ^2.5.0`. Keputusan desain: cap waktu disimpan sebagai teks ISO-8601 UTC (presisi server terjaga), tanggal dan jam tenggat sebagai teks mengambang; hapus lokal memakai `is_deleted` sampai mutasi hapus diterapkan; `outbox` mendapat kolom `seq` agar urutan kirim pasti. Rencana (`plans`) baru berupa tabel; repository-nya ditulis di TASK-P052. Validasi panjang dan jumlah ada di layar (TASK-P032) dan server. Tes memakai `NativeDatabase.memory()` sehingga butuh pustaka `sqlite3` di mesin pengembang.
- **TASK-P010 (migration, repo web):** tujuh migration `2026_12_06_000018` sampai `000024` (`relaxplan_categories`, `_plans`, `_tasks`, `_subtasks`, `_settings`, `_mutations`, `_split_requests`), masing-masing punya `down()`. Hanya kolom Fase 1; `priority_method` ikut karena sudah ada di tabel lokal `user_settings`. Keputusan desain: PK `uuid` dari klien; cap waktu 6 digit; `title` `varchar(255)` (batas isi 120 di validasi); FK `user_id` cascade, `category_id` dan `plan_id` set null, `subtasks.task_id` cascade; teks polos tanpa `encrypted`. Konsekuensi untuk TASK-P012: model wajib `$dateFormat = 'Y-m-d H:i:s.u'`, pemeriksaan kepemilikan `id` dan induk dilakukan aplikasi, bukan FK. Detail di Schema web 1.17 dan Schema mobile 0.4. Tabel `relaxplan_settings` tidak punya `id` (PK `user_id`); keputusan OQ-P12 tetap terbuka dan tidak berubah oleh task ini.
- **TASK-P032 (Tugas):** layar `features/tasks/ui/tasks_screen.dart` di rute `/tasks` (dibuka dari tombol "Buka daftar tugas" pada layar sementara sampai Beranda, TASK-P034). Belum ada navigasi bawah (OQ-DP2 terbuka). Isi: `TaskCard` (CMP-P03), `TaskCheckbox`, formulir `TaskFormSheet` (SCR-P10: nama, deskripsi, kategori, prioritas, tenggat tanggal dan jam, estimasi, dan status saat ubah; subtugas menyusul di P033, "Bagi dengan AI" di P050), grup "Selesai" terlipat, konfirmasi hangat dengan "Batalkan", dialog hapus. Komponen bersama baru di `shared/widgets`: `AppChip`, `InputField`, `DateTimePill`, `AppSegmentedControl`, `AppBottomSheet`, `AppConfirmDialog`; `SurfaceCard` mendapat `onTap`. Logika murni diuji: `core/time` (`FloatingTime`, `DayClock`), `TaskListModel`, `TaskFormValidator`, `TaskLabels`; `TaskActions` membungkus `TaskRepository` dan mengubah kegagalan menjadi `false`. Paket baru: `lucide_icons_flutter ^3.0.0` (nomor versi dan nama ikon dari ingatan karena pub.dev tidak terjangkau; semua ikon dipusatkan di `core/theme/rb_icons.dart`, jadi bila ada nama yang tidak cocok cukup diperbaiki di satu berkas). Tema: `RbTheme` mendapat `appBarTheme`, `bottomSheetTheme`, `floatingActionButtonTheme`; token baru `RbSize.borderWidth*`, `checkbox`, `dragHandle*`, `RbRadius.sheet`.
  - **Keputusan (`[Assumption]`, ubah bila tidak cocok):** (1) tugas tanpa jam terlambat setelah "hari" tenggat berakhir menurut jam awal hari (04.00), tugas berjam terlambat setelah jam dinding lewat; (2) "Geser jadwal?" membuka formulir ubah (tenggat diubah di sana); (3) mengetuk kartu membuka formulir ubah sampai layar Detail (P033) ada; (4) Lucide tidak punya ikon terisi, jadi prioritas Tinggi dibedakan dengan teks dan latar lavender, bukan ikon terisi; (5) urutan daftar: tenggat terdekat (tanpa tenggat paling bawah), lalu jam, prioritas, waktu dibuat; (6) status "Dikerjakan" diatur lewat segmen di formulir ubah; (7) layar Tugas sepenuhnya lokal sehingga banner offline tidak berlaku (RULE-P053: offline = N/A); (8) estimasi 1 sampai 1440 menit (Schema ENT-P03).
  - **Kategori:** lihat OQ-P15. Flavor dev punya tombol "Isi kategori contoh (dev)" di layar sementara; kategori itu bersifat kustom dan lokal, dan dihapus bersama pratinjau desain di P034.
  - **Verifikasi:** `flutter analyze`, `flutter test` (104 tes), dan uji manual lolos di mesin founder. Satu tes gagal pada uji pertama (label semantik kotak centang melebur ke kartu); diperbaiki dengan `container: true` di `TaskCheckbox`.
- **TASK-P033 (Detail tugas dan subtugas):** layar `features/tasks/ui/task_detail_screen.dart` di rute `/tasks/:id` (`AppRoutes.taskDetail`); ketuk kartu membuka Detail, formulir ubah dibuka dari tombol pensil. Baru: `SubtaskProgress`, `SubtaskValidator`, `SubtaskActions`, `SubtaskRow`, `SubtaskAddField`, `TaskMetaChips`, `TaskOverdueRow`, `ProgressBar` (`shared/widgets`); `SubtaskRepository` mendapat `watchAll` dan `countForTask`; provider `taskByIdProvider`, `subtasksOfTaskProvider`, `subtaskActionsProvider`, `allSubtasksProvider`, `subtaskProgressProvider`. `TaskCard` dirapikan memakai `TaskMetaChips` dan `TaskOverdueRow` (perilaku sama) dan menampilkan chip "n/m subtugas" serta bilah progres. Tanpa paket baru, tanpa perubahan skema, tanpa perubahan backend. Ikon baru `LucideIcons.listChecks` dan `LucideIcons.pencil` ditulis dari ingatan (dipusatkan di `rb_icons.dart`; bila `analyze` menolak salah satu, perbaiki di sana).
  - **Keputusan (`[Assumption]`, ubah bila tidak cocok):** (1) subtugas dikelola di Detail, bukan di sheet tambah tugas (Design SCR-P10 semula menyebut "Tambah subtugas" di sheet); (2) maks. 20 subtugas dijaga di `SubtaskActions.add` (bukan transaksi yang sama dengan penulisan) dan server; (3) nama subtugas 1 sampai 120 karakter; (4) hapus subtugas langsung berlaku tanpa konfirmasi dan tanpa "Batalkan" (TL-P19); ubah nama dan urutan subtugas tidak ada di UI (TL-P18); (5) menyelesaikan semua subtugas tidak otomatis menyelesaikan tugas; (6) Status tugas di Detail lewat `AppSegmentedControl`, menyelesaikan menampilkan Snack hangat dengan "Batalkan" seperti di daftar.
  - **Tes diperbarui:** `tasks_screen_test` memakai `GoRouter` dan menimpa `subtaskProgressProvider`; tes "ubah tugas" dan "hapus tugas" pindah ke `task_detail_screen_test` (alurnya kini lewat Detail). Tes baru: `subtask_progress_test`, `subtask_validation_test`, `subtask_actions_test`, `subtask_repository_test`, `task_detail_screen_test`, dan dua tes di `task_card_test`.
  - **Verifikasi:** `flutter analyze`, `flutter test`, dan uji manual lolos di mesin founder (dikonfirmasi 2026-12-07).
- **TASK-P034 (Beranda):** layar `features/home/ui/home_screen.dart` di rute `/` (`AppRoutes.home`), menggantikan layar sementara (`StartupPlaceholderScreen`) dan pratinjau desain, yang dihapus beserta teks `preview*`. Logika murni: `TodayModel` (`features/home/state`), `CategoryTaskCounts`, `HomeLabels`; provider `todayModelProvider` dan `categoryTaskCountsProvider`. Komponen baru: `ProgressRing` (`shared/widgets`, CMP-P05), `ProgressCard`, `InProgressCarousel`, `CategoryTile` (CMP-P04). Aksi bersama layar Tugas dan Beranda dipindah ke `features/tasks/ui/task_screen_actions.dart` (`openTaskForm`, `toggleTaskDone`; perilaku layar Tugas tidak berubah). Layar Tugas menerima `categoryId` opsional (rute `/tasks?category=<id>`, provider `categoryTaskListProvider`). Token ukuran baru di `RbSize`. Tanpa paket baru, tanpa perubahan skema, tanpa perubahan backend.
  - **Keputusan (`[Assumption]`, ubah bila tidak cocok):** (1) "Tugas hari ini" = tugas bertenggat hari ini (semua status) ditambah tugas belum selesai yang tenggatnya sudah lewat hari; tugas terlambat yang diselesaikan hilang dari daftar Beranda (tetap ada di layar Tugas). (2) Progres harian (n/m dan persentase) hanya menghitung tugas bertenggat hari ini, jadi tumpukan tugas terlambat tidak menekan persentase (RULE-P046); kartu progres tidak muncul bila tidak ada tugas bertenggat hari ini. (3) "Sedang dikerjakan" memuat semua tugas berstatus Dikerjakan, apa pun tenggatnya. (4) Sapaan "Halo!" tanpa nama karena nama pengguna belum ada (masuk di P021, profil di P053); menjadi "Halo, {nama}" setelah itu. (5) Kartu ajakan "Bagi dengan AI" (AiHintCard, CMP-P11) **ditunda ke TASK-P050**: tombolnya belum punya tujuan dan nama metode menunggu OQ-P1 (RULE-P084); FR-P007 baru lengkap setelah itu. (6) Ubin kategori membuka layar Tugas terfilter menurut kategori; jumlah di ubin = tugas belum selesai di kategori itu; baris kategori tersembunyi bila belum ada kategori. (7) Tanpa avatar, lonceng, `SyncStatusChip`, dan navigasi bawah (belum ada fiturnya; OQ-DP2); "Lihat semua" dan tombol Tambah tugas jadi jalan masuk. (8) Pergantian hari (melewati jam awal hari) tanpa perubahan data baru terlihat saat layar dibangun ulang, mis. aplikasi dibuka lagi (TL-P20).
  - **Penyimpangan dari rencana:** tombol "Isi kategori contoh (dev)" **tidak dihapus**, tetapi dipindah ke Beranda (hanya flavor dev, hanya selama belum ada kategori). Tanpa itu pemilih kategori dan ubin kategori tidak dapat diuji di perangkat sebelum sinkron (P031) menyediakan kategori bawaan (OQ-P15). Dihapus di P031. Koreksi bila ingin dihapus sekarang.
  - **Verifikasi:** `flutter analyze`, `flutter test`, dan uji manual lolos di mesin founder (dikonfirmasi 2026-12-07). Satu tes gagal pada `flutter test` pertama (`home_screen_test`: teks terlambat gabungan "Terlambat 1 hari · tanggal" dicari dengan `find.text`); diperbaiki dengan `find.textContaining`, tanpa perubahan kode aplikasi.
- **TASK-P021 (Akun, Done):** `features/auth/{data,state,ui}`; rinci di Architecture 6.9 dan Design 4 (SCR-P03 s.d. P06). Baru: `AuthRepository`, `SessionProfile`, `ProfileStorage` (`SecureProfileStorage`), `SessionController` (+ `SessionState`, `VerificationOutcome`, `AuthValidator`), `authRedirect` dan router berpengalihan sesi, layar Masuk, Daftar, Lupa kata sandi, Cek email, layar tunggu, `PasswordField`, `confirmAndSignOut`, `AppDatabase.clearAllData`; `InputField` mendapat `obscureText`, `autocorrect`, `autofillHints`, `suffix`, `onSubmitted`. Beranda: sapaan "Halo, {nama}" dan tombol ikon Keluar (sementara sampai P053). Tanpa paket baru, tanpa perubahan skema Drift (jadi tanpa `build_runner`), **tanpa perubahan backend** (rute `/auth/*` dan `/me` sudah ada sejak TASK-M013; X-App-Id sejak P011; tidak ada ZIP web). Ikon baru `LucideIcons.mail`, `mailCheck`, `logOut`, `eye`, `eyeOff` ditulis dari ingatan (dipusatkan di `rb_icons.dart`; bila `analyze` menolak, perbaiki di sana).
  - **Keputusan (`[Assumption]`, ubah bila tidak cocok):** (1) aplikasi **wajib masuk** untuk membuka Beranda (Design: urutan awal Daftar atau Masuk lalu Beranda); data lokal yang dibuat sebelum P021 tetap ada di perangkat sampai keluar. (2) Akun belum terverifikasi hanya melihat layar Cek email (US-P01; server juga mewajibkan `api.verified` untuk sinkron). (3) Reset sandi: aplikasi hanya meminta tautan (API-M004); sandi baru dibuat di halaman web, sama dengan RelaxMate; di Architecture API-M004 adalah lupa sandi dan tidak ada rute reset JSON. (4) Ringkasan akun (nama, email, status verifikasi) disimpan di `flutter_secure_storage` agar sesi dan sapaan bekerja offline. (5) `invalid_credentials` memakai teks bank Design, bukan pesan server. (6) Batas isian di klien (sandi 8 sampai 255, nama 100, email 255) hanya nilai cadangan bernama `AppConstants.fallback*` (RULE-P026); server tetap menentukan. (7) Keluar tidak mencoba sinkron dulu karena `SyncEngine` belum ada (P031); peringatan memakai isi `outbox`. (8) Bila `POST /auth/logout` gagal (offline), token server dibiarkan kedaluwarsa dan data lokal tetap dihapus. (9) `accountInactive` saat `GET /me` membuat pengguna keluar dengan pesan server; `accountInactive` pada panggilan lain (sinkron) ditangani di P031.
  - **Catatan:** `lib/features/startup/ui/dev_category_seed_button.dart` masih ada di samping versi di `features/home/ui` (tidak diimpor di mana pun; kemungkinan sisa P034); tidak disentuh task ini; dihapus di TASK-P026.
  - **Verifikasi:** `flutter analyze` dan `flutter test` lolos setelah perbaikan (3 temuan `analyze` dan 2 tes yang salah: panjang email uji 255 bukan 256, dan `StateError` bukan `Exception`), uji manual lolos di mesin founder (dikonfirmasi 2026-12-07). Di sandbox semula hanya keseimbangan tanda kurung, pemeriksaan impor yang hilang, dan tinjauan membaca kode terhadap kontrak controller, request, dan resource Laravel. **Belum dijalankan**: `pub get`, `analyze`, `test`, build, uji manual (Flutter dan Dart tidak terpasang di sandbox).
- **TASK-P026 (Rapikan fondasi, Doing):** tanpa perubahan perilaku, skema, atau backend. (1) `.gitignore`: baris `EOF` di akhir dihapus (bukan pola ignore yang dimaksud, RULE-P013). (2) `android/app/build.gradle.kts`: komentar `TODO` bawaan template tentang Application ID dihapus (ID sudah final: `id.my.relaxboss.relaxplan`, bukan pekerjaan tertunda); komentar `TODO` penandatanganan rilis menjadi `TODO(TASK-P062)` (RULE-P027). Penandatanganan dengan kunci debug tetap sampai P062. (3) `pubspec.yaml`: `intl: any` menjadi `^0.20.3`, sama dengan versi di `pubspec.lock` (0.20.3), jadi hasil resolusi tidak berubah; `cupertino_icons` dihapus (tidak ada `CupertinoIcons` di `lib/` maupun `test/`; aplikasi memakai Lucide dan Material). `pubspec.lock` hanya kehilangan entri `cupertino_icons`; dibangkitkan founder lewat `flutter pub get` dan di-commit. (4) Versi awal diputuskan **`0.1.0+1`** `[Assumption]` (semula `1.0.0+1` bawaan template); naik ke `1.0.0` saat rilis Fase 1 (TASK-P062). Angka `1.0.0` tidak tertulis di kode `lib/`; versi dibaca lewat `package_info_plus`, dan `auth_repository_test` memakai `'1.0.0'` sebagai versi palsu sehingga tidak terpengaruh. (5) `lib/features/startup/ui/dev_category_seed_button.dart` dihapus (tidak diimpor di mana pun; versi yang dipakai ada di `features/home/ui`); folder `features/startup` ikut hilang karena kosong. (6) **Tidak disentuh:** pemformatan `rb_context.dart`, `rb_theme.dart`, dan `empty_state_test.dart` (log 2026-12-06 menyebut `dart format` mengubahnya); `dart format` tidak tersedia di sandbox sehingga tidak dapat diperiksa. Founder menjalankan `dart format --output=none --set-exit-if-changed .` pada uji. Docs: Architecture 12 disesuaikan (`intl`, `flutter_lints`, `cupertino_icons` dihapus).
- Kode mobile ditinjau secara statis (token `RbColors` cocok dengan Design 2, `AppConfig` sesuai RULE-P026, `analysis_options.yaml` sesuai RULE-P020). Catatan kebersihan yang tidak memblokir ada di TASK-P026.

---

## 6. Log Sesi

| Tanggal | Ringkasan |
|---|---|
| 2026-12-07 | TASK-P026 (rapikan fondasi) kode dan docs ditulis; status **Doing** sampai founder mengonfirmasi. Antrean `Next` ditetapkan asisten: TASK-P012 (dikerjakan setelah P026 dikonfirmasi). Docs: Architecture 0.15 (bagian 12), progress 2.2. Repo web tidak berubah (hanya dibaca). Terverifikasi di sandbox hanya: tinjauan `git diff`, pencarian rujukan (tidak ada impor ke berkas yang dihapus, tidak ada `CupertinoIcons`, tidak ada `TODO` tanpa ID task di `lib/` dan `build.gradle.kts`), dan `.gitignore` kini berakhir dengan baris baru. **Belum dijalankan**: `pub get`, `analyze`, `test`, `dart format`, build, uji manual (Flutter dan Dart tidak terpasang di sandbox). |
| 2026-12-07 | OQ-P12 diputuskan founder: pilihan B (ID tetap `me` untuk `settings`); pilihan A (`/me` kirim ID) dan C (kolom `id` baru) ditolak dengan alasan di percakapan (risiko, perubahan tabel terverifikasi, duplikat antar perangkat). P012 dan P031 tidak lagi terblokir. `Next` tetap TASK-P026. Hanya docs yang berubah. |
| 2026-12-07 | TASK-P021 **Done** (`analyze`, `test`, dan uji manual lolos, dikonfirmasi founder). Perbaikan setelah uji pertama: tiga temuan `analyze` dan dua tes yang salah (batas panjang email uji, tipe galat uji). `Next` ditetapkan asisten: TASK-P026. Hanya `progress.md` yang berubah pada langkah ini. |
| 2026-12-07 | TASK-P021 (daftar, verifikasi email, masuk, keluar, lupa sandi) kode, tes, dan docs ditulis; status **Doing** sampai founder mengonfirmasi. Docs: Architecture 0.14 (6.9 baru, 6.8 terverifikasi), Design 0.6 (SCR-P03 s.d. P06), TODO-LATER 0.4 (TL-P21, TL-P22), progress 1.9; OQ-P16 dan OQ-P17 dicatat. Repo web tidak berubah. `Next` (antrean) ditetapkan asisten: TASK-P026. Terverifikasi di sandbox hanya keseimbangan tanda kurung, impor, dan tinjauan kode terhadap kontrak backend. `flutter analyze` pertama di mesin founder: 3 temuan (`unawaited_return_in_try_block` di `SessionController.resendVerification`, dua impor `services.dart` berlebih di layar Masuk dan Daftar), sudah diperbaiki. **Belum dijalankan**: `analyze` ulang, `test`, uji manual. |
| 2026-12-07 | TASK-P034 **Done** (`analyze`, `test`, dan uji manual lolos, dikonfirmasi founder). Perbaikan setelah `flutter test` pertama: tes keterlambatan memakai `find.textContaining`. `Next` ditetapkan asisten: TASK-P021. Hanya `progress.md` yang berubah pada langkah ini. |
| 2026-12-07 | TASK-P033 **Done** (`analyze`, `test`, dan uji manual lolos, dikonfirmasi founder). TASK-P034 (Beranda) kode, tes, dan docs ditulis; status **Doing** sampai founder mengonfirmasi. Docs: Architecture 0.13 (6.7 terverifikasi, 6.8 baru), Design 0.5 (SCR-P09), TODO-LATER 0.3 (TL-P20), progress 1.7. `Next` (antrean) ditetapkan asisten: TASK-P021. Terverifikasi di sandbox hanya keseimbangan tanda kurung dan tinjauan impor. **Belum dijalankan**: `pub get`, `analyze`, `test`, build, uji manual. |
| 2026-12-07 | TASK-P033 (Detail tugas dan subtugas) kode, tes, dan docs ditulis; status **Doing** sampai founder mengonfirmasi. Docs: Architecture 0.12 (6.7), Design 0.4 (SCR-P11), TODO-LATER 0.2 (TL-P18, TL-P19), progress 1.6. `Next` (antrean) ditetapkan asisten: TASK-P034. Terverifikasi di sandbox hanya keseimbangan tanda kurung dan tinjauan impor (Flutter dan Dart tidak terpasang; pub.dev dan parser Dart tidak terjangkau). **Belum dijalankan**: `pub get`, `analyze`, `test`, build, uji manual. |
| 2026-12-06 | TASK-P032 **Done** (dikonfirmasi founder). Perbaikan setelah `flutter test` pertama: `TaskCheckbox` memakai `container: true` agar menjadi node semantik sendiri (sebelumnya melebur ke kartu sehingga TalkBack tidak dapat memfokuskannya terpisah). `Next` tetap TASK-P033. |
| 2026-12-06 | TASK-P010 **Done** (dikonfirmasi founder: `migrate`, `migrate:rollback`, `migrate` ulang). TASK-P032 (Tugas) kode dan tes ditulis; docs: Architecture 0.10, Design 0.3, progress 1.4; web: Schema 1.18, progress 1.91. `Next` ditetapkan asisten: TASK-P033. Terverifikasi di sandbox hanya pemeriksaan bentuk berkas Dart. **Belum dijalankan**: `pub get`, `analyze`, `test`, build, uji manual. |
| 2026-12-06 | TASK-P010 (repo web): tujuh migration `relaxplan_*` Fase 1 ditulis; OQ-S1 (tanpa `encrypted`) dan OQ-P6 (mengambang) diputuskan founder; docs: Schema mobile 0.4, PRD 0.3, progress 1.3, Schema web 1.17, progress web 1.90. Terverifikasi di sandbox hanya: `php -l` (PHP 8.3.6) pada ketujuh berkas, dan skrip yang mencocokkan nama kolom migration dengan Schema ENT-P01 s.d. P06 dan P10. **Belum dijalankan**: `php artisan migrate`, `migrate:rollback`, uji cascade hapus akun, regresi database lokal (Composer dan `vendor` tidak ada di sandbox; packagist tidak terjangkau). Status tetap **Doing** sampai founder mengonfirmasi. |
| 2026-12-06 | TASK-P011 **Done**: koleksi Postman `Relaxplan-P011` dan regresi koleksi RelaxMate lulus (dikonfirmasi founder). |
| 2026-12-06 | TASK-P011 (repo web): `X-App-Id` memilih nama dan kemampuan token (`relaxmate` bawaan bila header kosong, `relaxplan`, lainnya 422 sebelum akun dibuat); middleware `mobile.app` dan alias `ability` (Sanctum); rute akun bersama menerima kedua kemampuan, rute RelaxMate hanya `relaxmate`; koleksi Postman `Relaxplan-P011` (27 langkah). Terverifikasi di sandbox hanya: sintaks PHP (`php -l`, PHP 8.6) dan JSON koleksi. **Belum dijalankan**: aplikasi Laravel, Postman, regresi koleksi RelaxMate M017/M077/M078. Catatan: `Architecture.md` web di repo menyebut Sanctum tidak dipasang padahal kode memakainya (dicatat OQ-19 di progress web). |
| 2026-12-06 | TASK-P030 **Done**: `build_runner`, `analyze`, `test`, build, dan run lulus (dikonfirmasi founder). Perbaikan setelah `analyze` pertama: bentrok nama `isNull` di tes dan lint `prefer_initializing_formals`. Catatan: peringatan Gradle "Built-in Kotlin" dari `package_info_plus` (hanya peringatan; pantau versi plugin sebelum menaikkan Flutter). |
| 2026-12-06 | TASK-P005 **Done**: keputusan founder, `*.g.dart` di-commit. TASK-P030: kode Drift, `Outbox`, repository tugas/subtugas/kategori/pengaturan, dan 17 tes ditulis (docs: Architecture 0.7, Schema 0.3, progress 0.9). Terverifikasi di sandbox hanya `dart format` dan penguraian sintaks. **Belum dijalankan**: `pub get`, `build_runner` (berkas `app_database.g.dart` belum ada), `flutter analyze`, `flutter test`, build, uji manual. |
| 2026-12-06 | TASK-P020 **Done**: `pub get`, `analyze`, `test`, build debug, dan uji jalan lulus (dikonfirmasi founder). |
| 2026-12-06 | TASK-P020: kode `ApiClient`, pemetaan galat, `TokenStorage`, dan tes ditulis (docs: Architecture 0.6, progress 0.7). Terverifikasi di sandbox hanya: `dart format` dan penguraian sintaks dengan analyzer Dart 3.14.2 (tanpa galat sintaks). **Belum dijalankan**: `pub get`, `flutter analyze`, `flutter test`, `flutter build apk --debug`, uji manual (paket pub.dev tidak terjangkau di sandbox). Temuan tambahan: `dart format` mengubah `rb_context.dart`, `rb_theme.dart`, `empty_state_test.dart` (bukan bagian task ini; dapat dirapikan di TASK-P026). |
| 2026-12-06 | Tinjauan konsistensi `progress.md` terhadap PRD, Architecture, Schema, Design, Rules, dan kode kedua repo (baca saja; `flutter analyze` dan `flutter test` **tidak dijalankan** di sandbox karena Flutter tidak terpasang). Menambah TASK-P016, P026, P054 (celah FR-P003 sisi backend, kebersihan fondasi, FR-P050), tabel ketergantungan antar task, dan temuan dari repo web. `TODO-LATER.md` diisi. |
| 2026-12-06 | TASK-P025 **Done**: `pub get`, `analyze`, `test`, dan uji manual di emulator (font, tombol, kartu, `ErrorAlert`, `EmptyState`, Snack, layar galat konfigurasi) lulus (dikonfirmasi founder). |
| 2026-12-06 | TASK-P025: token `Rb*`, `RbTheme`, font, komponen dasar, pratinjau dev, dan tes ditulis; **belum dijalankan** (`analyze`, `test`, `run`). |
| 2026-12-06 | TASK-P004 **Done**: `pub get`, `analyze`, `test`, build debug flavor dev, dan uji jalan (dev, tanpa `API_BASE_URL`, prod http, prod https) lulus tanpa galat (dikonfirmasi founder). |
| 2026-12-06 | TASK-P004: kode fondasi ditulis (flavor, `AppConfig`, router, locale id, lint ketat, tes `AppConfig`); **belum dijalankan** (`pub get`, `analyze`, `test`, `build apk`, `run`). TASK-P025 (tema) ditambahkan ke board karena token desain belum punya task. |
| 2026-12-06 | Repo mobile dan docs dibuat (TASK-P001). Kuota AI diputuskan 10 per hari dan `GROQ_KEYS_TODO` dipilih (PRD 0.2, Architecture 0.2). `progress.md` disusun dari PRD dan Architecture; task berikutnya TASK-P004. |
