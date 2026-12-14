# Relaxplan Mobile - Architecture
Version: 0.74 | Status: Draft | Last updated: 2026-12-14
Depends on: PRD Relaxplan Mobile, Architecture RelaxMate Mobile, Architecture RelaxBoss (web), Schema Relaxplan Mobile, Rules Relaxplan Mobile | Owner: Founder (solo developer)

Label: `[Verified]` ada sumber (untuk bagian yang disalin dari RelaxMate: Architecture RelaxMate Mobile), `[Inference]` kesimpulan, `[Assumption]` bisa diubah. **Belum ada kode Relaxplan**; semua yang tidak berlabel `[Verified]` adalah rencana dan harus diperbarui mengikuti kode begitu ada (bila berbeda dari kode, kode yang benar). Kedalaman: **Lite**. Dokumen ini hanya mengatur sisi mobile dan tambahan di backend. Subsistem AI (rotasi key, `ChatCompletionClient`, `CrisisDetector`), enkripsi, dan admin tetap di Architecture web dan tidak diulang.

---

## 1. Prinsip

1. **Satu backend, tiga produk.** Web, RelaxMate, dan Relaxplan memakai Service dan akun yang sama; controller API hanya lapisan tipis (ADR-001 web, RULE-022 web).
2. **Offline-first.** Basis data lokal adalah sumber yang dibaca UI; server adalah sumber kebenaran antarperangkat. Semua fitur inti bekerja tanpa internet.
3. **Aplikasi tidak memegang secret.** Tidak ada API key Groq di APK (RULE-030, RULE-043 web).
4. **Pengingat lokal.** Tanpa FCM dan tanpa push server (RULE-034 web); pengingat dijadwalkan di perangkat.
5. **Server menghitung hal yang harus konsisten** (porsi pembagian AI, batas, kuota, validasi); klien menghitung hal yang harus bekerja offline (statistik, deteksi bentrok, jadwal pengingat).
6. **Data pribadi tidak bocor ke log, analitik, atau cadangan.** Judul tugas, catatan, dan data tidur diperlakukan sebagai data pribadi.
7. **Sederhana dulu.** Build lokal, tanpa CI, kerja di `main`. Setiap paket punya alasan satu kalimat (bagian 12).

---

## 2. Stack

| Lapisan | Pilihan | Alasan | Label |
|---|---|---|---|
| Klien | Flutter (Dart), Android dulu | Pengalaman founder; sama dengan RelaxMate | Keputusan; Dart SDK `^3.13.1` `[Verified: pubspec.yaml repo mobile]` |
| Android minimum | API 26 (Android 8.0) | Saluran notifikasi tersedia sejak 26; sama dengan RelaxMate | Diterapkan di `build.gradle.kts` (TASK-P004) |
| State | `flutter_riverpod` | Sederhana; sama dengan RelaxMate | Versi mengikuti RelaxMate saat dipasang |
| Navigasi | `go_router` | Deep link ke tugas dan timer dari notifikasi | Sama |
| Jaringan | `dio` | Interceptor token, versi, dan pemetaan galat | Sama |
| Token | `flutter_secure_storage` | Keystore Android | Sama |
| Basis data lokal | `drift` (SQLite) | Kueri bertipe, migrasi bernomor, aliran data reaktif untuk UI offline-first | `[Assumption]` ADR-P01; cek versi saat pasang |
| Notifikasi | `flutter_local_notifications` + `timezone` + `flutter_timezone` | Pengingat lokal terjadwal tanpa server | `[Assumption]` ADR-P06 |
| Ikon | `lucide_icons_flutter` | Satu set ikon (RULE-P051) | Sama |
| Gerak | `flutter_animate` | Dart murni | Sama |
| Analisis statis | `flutter_lints` + lint tambahan | Sama dengan RelaxMate | Sama |
| Server | Laravel yang sama, `/api/v1/relaxplan/*`, Sanctum | ADR-P02 | `[Verified: RelaxMate]` Laravel dan Sanctum terpasang |

---

## 3. Konteks dan Container

| Container | Teknologi | Tanggung jawab |
|---|---|---|
| App Flutter | Dart | UI, basis data lokal, antrean mutasi, mesin sinkron, penjadwal pengingat, timer, statistik |
| Basis data lokal | SQLite via Drift | Tugas, subtugas, kategori, catatan, sesi, pengaturan, antrean, riwayat notifikasi |
| Notifikasi lokal | Android AlarmManager lewat plugin | Pengingat tenggat, jeda fokus, tidur |
| API Laravel `/api/v1` | Laravel + Sanctum | Autentikasi token, sinkron, pembagian tugas AI, lampiran |
| Groq | Lewat `ChatCompletionClient` | Hanya menyusun teks bagian tugas; tidak pernah diakses langsung oleh aplikasi |

Aliran data tugas: `UI → Repository → Drift (tulis lokal) + outbox → SyncEngine → HTTPS → API → Action/Service → database`. Aliran AI: `App → API (/relaxplan/split) → TaskSplitPlanner (hitung porsi) → ChatCompletionClient → Groq (hanya teks)`. Tidak ada jalur lain keluar dari perangkat kecuali ke domain API sendiri.

---

## 4. Struktur Folder (Flutter)

Rencana `[Assumption]`, mengikuti pola RelaxMate (RULE-P024):

```
relaxplan-mobile-apps/              # nama repo; paket Dart: relaxplan
  pubspec.yaml, pubspec.lock, analysis_options.yaml, README.md, .gitignore
  docs/                             # PRD, Architecture, Schema, Design, Rules, progress, TODO-LATER (ikut di-commit)
  tool/                             # alat bantu pengembangan (mock_api.mjs, privacy_audit.mjs, seed_tasks.mjs), tanpa dependensi
  assets/                           # fonts (Plus Jakarta Sans), texts, ilustrasi, kontak bantuan fallback
  lib/
    main_dev.dart, main_prod.dart   # titik masuk per flavor
    bootstrap.dart, app.dart, config_error_app.dart
    core/
      config/     # AppFlavor, AppConfig, AppConstants, AppVersion, AppAssets
      api/        # ApiClient (dio), AppHeadersInterceptor, AuthInterceptor, api_providers, JsonMap, SessionExpiredSignal
      error/      # ApiException, ApiErrorKind, error_mapper
      storage/    # TokenStorage (antarmuka), SecureTokenStorage, LocalFlags (shared_preferences)
      db/         # AppDatabase (Drift), tables/ (satu tabel per berkas), db_providers; migrasi di AppDatabase.migration
      sync/       # Outbox, SyncEngine, SyncStatus, SyncClient (push/pull), conflict rules
      notifications/ # ReminderPlanner (murni), ReminderScheduler, ReminderPlatform (+ LocalNotificationsPlatform), ReminderStore, channel; permission helper menyusul (P041)
      time/       # DayClock (jam awal hari), floating date/time helpers, formatter id
      theme/      # RbColors, RbText, RbSpace (ThemeExtension); RbRadius, RbSize, RbShadow, RbMotion; RbTheme.light()
      router/     # AppRoutes, authRedirect, routerProvider
      texts/      # AppTexts (bank teks UI)
    features/
      startup/    # cek versi, splash, perbarui aplikasi
      onboarding/ # slide pengenalan untuk tamu (penyiapan notifikasi ada di reminders/)
      auth/       # masuk, daftar, lupa sandi, cek email
      consent/    # gerbang consent AI
      home/       # Beranda, kartu progres, kartu AI
      tasks/      # data/ state/ ui/: daftar, tambah, detail, subtugas, prioritas, kategori
      planner/    # Bagi dengan AI: input, loading, pratinjau, terapkan, batalkan
      schedule/   # (Fase 2) minggu, bulan, timeline, bentrok
      focus/      # (Fase 2) Pomodoro, jeda, ringkasan sesi
      sleep/      # (Fase 2) pengingat tidur, dialog bentrok jam tidur
      inbox/      # (Fase 2, TASK-P079) Kotak Notifikasi: riwayat pengingat lokal
      search/     # (Fase 2) pencarian
      shell/      # (Fase 2, TASK-P072) kerangka navigasi bawah: MainShell, NavTab (6.32)
      notes/      # (Fase 3) catatan, tracker; sementara hanya keadaan kosong "Segera hadir" (TASK-P072)
      attachments/# (Fase 3) lampiran
      stats/      # (Fase 3) statistik dan rekap
      categories/ # (Fase 3) kategori kustom
      matrix/     # (Fase 4) Eisenhower
      kanban/     # (Fase 4) Kanban
      settings/   # pengaturan, profil
      legal/      # teks Ketentuan dan Privasi dari aset (data/ state/ ui/)
      crisis/     # kontak bantuan (cache + aset fallback)
  shared/widgets/ # satu widget publik per berkas
```

Setiap fitur: `data/` (model, repository), `state/` (controller/provider), `ui/` (layar dan widget). Widget tidak memanggil `dio` atau Drift langsung (RULE-P022).

---

## 5. Kontrak API `/api/v1`

Semua endpoint JSON, HTTPS saja. Format sukses `{ "data": {...} }`, gagal `{ "error": { "code": "...", "message": "..." } }` (ADR-M11 RelaxMate), `message` berbahasa Indonesia dan aman ditampilkan. Header: `Authorization: Bearer {token}`, `Accept: application/json`, `X-App-Version`, dan `X-App-Id: relaxplan` (menentukan nama dan kemampuan token saat masuk; ADR-P02). Tidak ada kolom yang membedakan data per aplikasi di pengguna.

**Dipakai ulang dari RelaxMate tanpa perubahan bentuk** `[Verified: Architecture RelaxMate 5]`

| ID | Method dan path | Dipakai untuk |
|---|---|---|
| API-M001 | `POST /auth/register` | Daftar |
| API-M002 | `POST /auth/login` | Masuk (token bernama menurut `X-App-Id`) |
| API-M003 | `POST /auth/logout` | Keluar |
| API-M004 | `POST /auth/forgot-password` | Lupa sandi |
| API-M005 | `POST /auth/resend-verification` | Kirim ulang verifikasi |
| API-M006 | `GET /me` | Profil, status consent, batas |
| API-M007 | `GET /config` | `min_app_version` dan, ditambah untuk Relaxplan, `limits.relaxplan` (bagian bawah) |
| API-M008 | `GET /consent` | Teks dan status consent RelaxMate (milik RelaxMate; Relaxplan memakai API-P010) |
| API-M009 | `POST /relaxmate/consent` | Catat consent AI RelaxMate (Relaxplan: API-P010, ADR-P16) |
| API-M010 | `POST /account/training-consent` | Persetujuan pelatihan |
| API-M011 | `GET /crisis-contacts` | Kontak bantuan (di-cache) |
| API-M017 | `DELETE /account` | Hapus akun |

**Baru untuk Relaxplan**

| ID | Method dan path | Akses | Fungsi | Kegagalan utama |
|---|---|---|---|---|
| API-P001 | `GET /relaxplan/sync/pull?cursor=&limit=` | Token (kemampuan `relaxplan`) + `api.verified`, `api-user` | Ambil perubahan sejak kursor (semua entitas milik pengguna, termasuk yang dihapus). `cursor` kosong = tarik penuh | 410 `cursor_expired`; 429 |
| API-P002 | `POST /relaxplan/sync/push` | Sama, limiter `relaxplan-sync` (30/menit) | Kirim antrean mutasi (maks. 100 per permintaan, maks. 256 KB); idempoten lewat `mutation_id` | 422 `validation_failed`; 413 `payload_too_large`; 429 |
| API-P003 | `POST /relaxplan/split` | Sama + `relaxplan.consent` (TASK-P022; sebelumnya penahan sementara `ai.consent`), limiter `relaxplan-split` (3/menit) + kuota harian | Hitung pembagian tugas per hari dan susun teks (bagian 6.2). Tidak menyimpan isi permintaan | 403 `consent_required`; 422 `validation_failed` (`range_too_long`, `deadline_in_past`); 429 `daily_limit`/`busy`; 503 `ai_unavailable` (jarang, karena fallback) |
| API-P010 | `GET` dan `POST /relaxplan/consent` | Token (kemampuan `relaxplan`) + `api.verified`, `api-user`; tanpa gerbang consent | `GET`: teks (`ai.title`, `ai.text`, `ai.version`) dan status (`state.granted`, `accepted_version`, `required_version`). `POST`: catat persetujuan versi terbaru (idempoten), jawab `data.consent` berisi status. Tanpa pilihan pelatihan (OQ-P13). Bagian 6.22 | 401; 403 `forbidden` (token RelaxMate), `unverified` |
| API-P004 | `POST /relaxplan/attachments` (multipart) | Sama (Fase 3) | Unggah lampiran, kembalikan objek lampiran | 413; 415 `unsupported_type`; 422 |
| API-P005 | `GET /relaxplan/attachments/{id}` | Sama, milik sendiri (Fase 3) | Unduh berkas privat | 404 |
| API-P006 | `DELETE /relaxplan/attachments/{id}` | Sama, milik sendiri (Fase 3) | Hapus berkas dan baris | 404 |

`GET /config` ditambah blok `limits.relaxplan` `[Assumption]`: `title_max_chars` (120), `description_max_chars` (2000), `note_max_chars` (10000, Fase 3), `split_max_days` (31), `split_note_max_chars` (500), `split_per_day` (10), `subtasks_max` (20), `attachment_max_bytes` (5242880), `attachments_per_item` (3). Klien memakai konstanta `AppConstants` hanya sebagai nilai cadangan bila server belum mengirim (RULE-P026). **TASK-P014 (web, Done, dikonfirmasi founder 2026-12-10):** server mengirim enam batas Fase 1 (`title_max_chars`, `description_max_chars`, `subtasks_max`, `split_max_days`, `split_note_max_chars`, `split_per_day`); batas catatan dan lampiran Fase 3 belum dikirim; klien membaca tiga di antaranya sejak TASK-P050 (`title_max_chars`, `split_note_max_chars`, `split_max_days`; `SplitLimits`, cadangan `AppConstants.fallback*`). `split_minutes_max` (1440) dan `default_day_start_hour` (4) hanya di config server dan **tidak ditambahkan** ke blok ini `[Assumption]`: batas waktu per hari klien memakai `AppConstants.estimateMax*` (sehari = 1440 menit), dan server tetap yang memutuskan (pesan 422 tampil di kolomnya).

### 5.1 Sinkron

Entitas yang disinkron: `category`, `task`, `subtask`, `plan`, `settings` (Fase 1); `focus_session` (Fase 2); `note` (Fase 3). Lampiran memakai API-P004..P006 dan metadatanya ikut `pull` sebagai entitas `attachment`. Bentuk kolom ada di Schema.

**Push** (API-P002), badan:

```
{ "device_id": "<uuid per instalasi>",
  "mutations": [
    { "mutation_id": "<uuid>", "entity": "task", "op": "upsert", "id": "<uuid>",
      "data": { "title": "...", "category_id": "<uuid>", "priority": 1, "status": 0,
                "due_date": "2026-12-09", "due_time": "16:00", "estimate_minutes": 120,
                "client_updated_at": "2026-12-06T09:30:00Z" } },
    { "mutation_id": "<uuid>", "entity": "subtask", "op": "delete", "id": "<uuid>" }
  ] }
```

Urutan mutasi dijaga klien: induk sebelum anak (kategori dan rencana, lalu tugas, lalu subtugas). Balasan 200:

```
{ "data": { "results": [
    { "mutation_id": "<uuid>", "status": "applied" | "duplicate" | "rejected",
      "entity": "task", "id": "<uuid>", "updated_at": "2026-12-06T09:30:01.123456Z",
      "error": null | { "code": "validation_failed", "message": "...", "errors": { "title": ["..."] } } } ],
    "server_time": "2026-12-06T09:30:01Z" } }
```

Aturan: `duplicate` berarti `mutation_id` sudah pernah diterapkan (aman, dianggap sukses). `rejected` tidak diulang otomatis: klien menandai mutasi `failed`, lalu membuang perubahan lokal itu pada `pull` berikutnya dan menampilkan pesan ramah satu kali. Penulis terakhir menang per baris; `updated_at` diisi **server** pada setiap tulis (ADR-P03). `client_updated_at` hanya informasi.

**Pull** (API-P001), balasan 200:

```
{ "data": { "changes": [
    { "entity": "task", "id": "<uuid>", "deleted": false,
      "updated_at": "2026-12-06T09:30:01.123456Z", "data": { ... } } ],
    "next_cursor": "<buram>", "has_more": false, "server_time": "..." } }
```

Kursor buram (berisi `updated_at` dan `id` terakhir); klien meneruskannya apa adanya. Urutan perubahan: `updated_at` naik, lalu `id`. Baris dengan `updated_at` sama dapat terkirim dua kali; klien menerapkan hanya bila `updated_at` lebih baru atau sama (idempoten). Tombstone disimpan 90 hari; kursor yang lebih tua dibalas 410 `cursor_expired` dan klien mendorong antreannya dulu, lalu tarik penuh dan mengganti data lokal.

**Rincian implementasi server (TASK-P012, kode selesai, menunggu uji):**

- Pull: `limit` bawaan 200, maksimum 500. `data` bernilai `null` bila `deleted` true. Kursor berisi `{u, i}` (`updated_at` mikrodetik dan `id`) dalam base64url; kursor lebih tua dari 90 hari dijawab 410 `cursor_expired`; kursor rusak dijawab 422 `validation_failed` pada kolom `cursor` (dibaca dari kode server dan kini tercatat sama di Architecture web bagian 5, TASK-P015; lihat OQ-P19). Klien memperlakukan keduanya sebagai kursor tidak berlaku. Perubahan lebih baru dari 2 detik (`settle_seconds`) ditahan sampai pull berikutnya supaya transaksi yang telat commit tidak terlewat. Pull pertama membuat empat kategori bawaan (cap waktu mundur sehingga ikut terkirim di pull itu).
- Push: maksimum 100 mutasi dan 256 KB per permintaan (413 `payload_too_large`); amplop tidak valid 422 `validation_failed`; limiter `relaxplan-sync` 30 per menit (429 `rate_limited`, `Retry-After`). Mutasi bermasalah dilaporkan per item (`rejected`) tanpa membatalkan item lain; entitas `focus_session` (Fase 2) diterima sejak TASK-P070, entitas yang belum ada (mis. `note`, Fase 3) ditolak.
- `updated_at` selalu dari server (ADR-P03); `client_updated_at` hanya informasi; terakhir menulis menang. `settings` memakai ID tetap `me` (OQ-P12) dan tidak punya tombstone. Kategori bawaan hanya diatur server. Server menerapkan kaskade: hapus tugas menandai subtugasnya; hapus kategori mengosongkan `category_id` tugas dan rencana (baris itu ikut berubah pada pull berikutnya). Maksimum 20 subtugas per tugas.
- Angka-angka itu ada di `config/relaxboss.php` blok `relaxplan` (repo web) dan belum diumumkan lewat `GET /config` (TASK-P014).
- **Kontrak Fase 2 di server (TASK-P070, `[Verified: uji Postman dan uji manual lolos, dikonfirmasi founder 2026-12-12]`):** tugas membawa `start_time` dan `end_time` (`H:i`; butuh `due_date`, selesai setelah mulai), entitas `focus_session` (bentuk dan batas di Schema ENT-P07), dan `settings` membawa empat kolom Pomodoro. Klien memakainya sejak TASK-P071 (6.26). Rincian ada di Architecture web bagian 5 dan Schema ENT-P03, ENT-P05, ENT-P07.

### 5.2 Pembagian tugas (API-P003)

Badan:

```
{ "title": "Laporan Praktikum Termodinamika", "category_id": "<uuid>|null",
  "start_date": "2026-12-03", "deadline": "2026-12-09",
  "minutes_per_day": 120, "skip_weekdays": [7], "note": "butuh data dan 3 grafik" }
```

Balasan 200:

```
{ "data": { "method": "even_spread", "ai_text": true, "total_days": 5,
    "items": [ { "date": "2026-12-03", "portion_percent": 20, "minutes": 120,
                 "title": "Kerangka laporan dan kumpulkan data",
                 "description": "..." } ],
    "skipped": [ { "date": "2026-12-06", "reason": "skip_weekday" } ],
    "remaining_today": 4 } }
```

`method` adalah kunci metode di server (nilai final `even_spread`, OQ-P1 diputuskan 2026-12-10). `portion_percent` dijumlahkan tepat 100 oleh server. Bila AI gagal, `ai_text` bernilai `false` dan `title` berbentuk "Bagian n dari N" dengan `description` kosong. Klien tidak pernah menampilkan nama teori atau klaim ilmiah; hanya teks netral seperti "Dibagi rata ke hari-hari yang tersedia" (FR-P017, RULE-P084).

**Implementasi server (TASK-P013, web) `[Unverified: logika diuji di sandbox dengan stub; belum di Laravel oleh founder]`:** `skip_weekdays` memakai nomor hari ISO (1 Senin sampai 7 Minggu, tanpa duplikat). `minutes_per_day` 1 sampai 1440; `note` maks. 500 karakter (`split_note_max_chars`); `title` maks. 120. Porsi: 100 dibagi jumlah hari tersedia, sisa satu poin per hari mulai dari hari awal; `minutes` tiap item sama dengan `minutes_per_day`. "Hari ini" mengikuti jam awal hari pengguna terhadap WIB; tenggat sebelum itu ditolak 422 (`errors.deadline`), tanggal mulai yang sudah lewat dipotong ke hari ini (pakai `items[].date` sebagai kebenaran, jangan tanggal yang dikirim), rentang maks. 31 hari dihitung sesudah dipotong (422 `errors.deadline`), semua hari dilewati 422 (`errors.skip_weekdays`), kategori bukan milik pengguna atau terhapus 422 (`errors.category_id`). Sub-kode `range_too_long` dan `deadline_in_past` bukan nilai respons; klien menampilkan pesan server. 429 `busy` = batas 3 per menit (`Retry-After` detik); 429 `daily_limit` = jatah 10 per hari WIB habis (`Retry-After` sampai 00.00 WIB); `remaining_today` = sisa jatah sesudah permintaan ini. Hanya permintaan dengan `ai_text = true` mengurangi jatah. Selama prompt `todo` placeholder atau kunci kosong, jawaban selalu `ai_text=false`. 403 `consent_required` memakai middleware `relaxplan.consent` sejak TASK-P022.

**Batas waktu (OQ-P33):** FR-P013 menyebut 20 detik, tetapi `GroqClient` memberi 20 detik per percobaan dan mencoba model utama lalu model cadangan, jadi satu permintaan bisa berlangsung sampai sekitar 40 detik sebelum teks cadangan dikirim. Klien menunggu `AppConstants.splitTimeout` = 50 detik; dengan 20 detik, klien akan memutus sambungan tepat saat server masih bekerja dan permintaan yang berhasil tidak sampai ke pengguna.

### 5.3 Klien API (implementasi TASK-P020) `[Unverified: kode ditulis 2026-12-06, belum dijalankan]`

`ApiClient` (`core/api`) adalah satu-satunya jalur HTTP aplikasi; hanya repository dan `SyncEngine` yang memakainya (RULE-P022). Metode: `get`, `post`, `delete`; sukses mengembalikan isi `data` (objek JSON), badan kosong menjadi objek kosong, bentuk lain menjadi `invalidResponse`. Parameter `withAuth: false` untuk rute tanpa token (masuk, daftar, lupa sandi, `GET /config`).

| Hal | Perilaku |
|---|---|
| Header | `Accept: application/json`, `X-App-Id: relaxplan`, `X-App-Version` (dari `package_info_plus`, nilai cadangan `0.0.0`), `Authorization: Bearer` bila ada token |
| Batas waktu | Sambung 10 detik; kirim dan terima 20 detik; dapat diganti per permintaan (`receiveTimeout`) |
| Percobaan ulang | Tidak ada (RULE-P044) |
| Log | Tidak ada interceptor log; tidak ada pencatatan permintaan atau respons (RULE-P040) |
| 401 | Bila permintaan membawa token dan token tersimpan masih sama: hapus token lalu kirim `SessionExpiredSignal`. Tanpa token (mis. salah sandi saat masuk): tidak ada yang dihapus. Router dan `SessionController` menanggapi sinyal sejak TASK-P021 (bagian 6.9) |
| Galat | Selalu `ApiException` (`kind`, `message` aman tampil, `statusCode`, `code`, `fieldErrors`, `retryAfter`); tanpa galat `dio` asli, header, atau badan permintaan |

Pemetaan galat (`error_mapper.dart`): `error.code` menentukan jenis lebih dulu, lalu status HTTP bila kode tidak dikenal. `validation_failed` (422) `validation`; `unauthenticated` (401); `consent_required`, `unverified`, `account_inactive` (403) masing-masing punya jenis sendiri; `cursor_expired` (410) hanya dikenali lewat kode; `payload_too_large` (413); `rate_limited`, `daily_limit`, `busy` (429) semuanya `rateLimited` (bedakan lewat `code`) dengan `retryAfter` dari header `Retry-After`; `ai_unavailable` dan 503 `serviceUnavailable`; 5xx lain `server`; tanpa jaringan `offline`; melewati batas waktu `timeout`. `message` diambil dari `error.message` server (<= 300 karakter) bila ada; bila tidak, pesan umum dari `AppTexts`. Badan respons selain `error` dan `errors` (misalnya `message` mentah Laravel) tidak pernah ditampilkan.

Catatan kondisi server: `X-App-Id` dibaca server sejak TASK-P011 (terverifikasi uji Postman; sebelum itu token bernama `mobile-android` dengan kemampuan `relaxmate`); `X-App-Version` belum dibaca server (hanya `min_app_version` di `GET /config`). Kode galat yang sudah ada di server: `validation_failed`, `unauthenticated`, `forbidden`, `not_found`, `rate_limited`, `unverified`, `account_inactive`, `http_error`; kode `payload_too_large` dan `cursor_expired` ada sejak TASK-P012, dan `consent_required` (middleware `relaxplan.consent` sejak TASK-P022; sebelumnya `ai.consent`), `daily_limit`, dan `busy` dipakai API-P003 sejak TASK-P013 `[Unverified: belum diuji founder]`; `ai_unavailable` tidak dipakai API-P003 karena selalu ada teks cadangan.

---

## 6. Alur Kunci

### 6.1 Sinkron

1. Setiap perubahan pengguna: tulis ke Drift dan sisipkan baris ke tabel `outbox` dalam **satu transaksi** (UI langsung terbarui).
2. `SyncEngine` berjalan saat: aplikasi dibuka atau kembali ke depan, setelah mutasi (ditunda 2 detik agar digabung), setelah masuk, dan saat pengguna menarik untuk menyegarkan. Tidak ada proses latar belakang.
3. Urutan: kirim `outbox` (push) lalu tarik perubahan (pull) sampai `has_more=false`; terapkan hasil pull ke Drift dalam satu transaksi per halaman, lalu panggil `ReminderScheduler.replan()`.
4. Gagal jaringan: antrean tetap; coba lagi pada pemicu berikutnya (tanpa pengulangan otomatis tanpa batas; RULE-P044). Status sinkron: `synced`, `pending`, `offline`, `failed`.
5. Penghapusan: baris diberi tanda hapus lokal dan mutasi `delete` dikirim; setelah `applied` baris lokal dibuang.

### 6.2 Bagi dengan AI

> Implementasi klien: bagian 6.23 (TASK-P050: formulir, permintaan, galat), 6.24 (TASK-P051: pratinjau yang dapat diedit), dan 6.25 (TASK-P052: Terapkan, Batalkan, sisa kuota, hitung mundur 429).

1. Klien mengirim API-P003. **Server menghitung porsi per hari secara deterministik** (hari kerja tersedia di antara `start_date` dan `deadline` dikurangi hari dilewati; porsi merata dengan sisa dibagi ke hari-hari awal; nilai akhir dijumlahkan 100%) di `TaskSplitPlanner` `[Diputuskan 2026-12-10, OQ-P1: bagi rata per hari kerja; AI hanya menulis teks]`.
2. Server memanggil `ChatCompletionClient` dengan prompt milik founder (RULE-036 web) **hanya** untuk judul dan deskripsi tiap bagian; keluaran divalidasi (jumlah bagian, panjang, JSON) sebelum dikembalikan. Kunci API diambil dari kumpulan `GROQ_KEYS_TODO` (terpisah dari `GROQ_KEYS_CHAT` milik chat dan `GROQ_KEYS_ASSESSMENT` milik asesmen; ADR-P14). Prompt `todo-split.system.md` (versi `2026-12-11.1`, TASK-P018) ditulis asisten sebagai pengecualian atas RULE-036 web (OQ-P32); AI tidak menulis tanggal, nama hari, persen, atau menit, dan isian berbahaya dijawab judul netral; teks tidak melewati `CrisisDetector` (OQ-P5 diputuskan tidak, 2026-12-12). Gagal atau melewati 20 detik: fallback "Bagian n dari N" dan `ai_text=false`.
3. Klien menampilkan pratinjau yang dapat diedit (state memori, bukan basis data). Hanya saat **Terapkan**: satu transaksi Drift membuat satu `plan` dan N `task` (`source=ai`, `plan_id`, `portion_percent`, `due_date` per hari), menambah `outbox`, lalu `replan()` pengingat.
4. "Batalkan" (10 detik): satu transaksi menghapus semua tugas dengan `plan_id` itu (dan plan-nya) selama belum ada yang berstatus selain Belum; mutasi `delete` dikirim bila sudah sempat sinkron.
5. Kuota harian dihitung server dari tabel permintaan tanpa isi (Schema ENT-P10), bukan dari klien; hanya permintaan yang memakai teks AI dihitung. Teks AI harus berupa JSON dengan jumlah bagian tepat sama dengan jumlah hari; selain itu server memakai teks cadangan. Tanggal mulai yang sudah lewat dipotong ke hari ini.

### 6.3 Pengingat

1. `ReminderPlanner.build(tasks, settings, now)` adalah fungsi **murni** yang menghasilkan daftar `PlannedReminder` (kunci stabil, waktu tembak, saluran, judul, isi). Tugas selesai atau terhapus tidak menghasilkan pengingat.
2. `ReminderScheduler.replan()` membandingkan daftar itu dengan tabel lokal `scheduled_reminders`, membatalkan yang tidak lagi diperlukan dan menjadwalkan yang baru. ID notifikasi (int) diturunkan stabil dari kunci pengingat.
3. **Jendela bergulir:** hanya pengingat dalam 30 hari ke depan dan paling banyak 200 buah yang dijadwalkan (batas alarm per aplikasi); sisanya dijadwalkan pada `replan()` berikutnya. `replan()` dipanggil: setelah mutasi lokal, setelah pull yang mengubah tugas atau pengaturan, saat aplikasi dibuka, dan saat zona waktu perangkat berubah.
4. Alarm tepat waktu: bila izin alarm tepat waktu diberikan, pakai mode tepat; bila tidak, pakai mode tidak tepat dan tampilkan kartu penjelasan di Pengaturan (FR-P011). Teks pengingat tidak menjanjikan ketepatan menit. `canScheduleExactNotifications()` diperiksa pada setiap `replan()` (izin dapat dicabut; pencabutan membatalkan semua alarm tepat, 6.12). Penerima boot plugin menjadwalkan ulang setelah HP dihidupkan.
5. Notifikasi memuat judul tugas secara bawaan; bila "sembunyikan judul" aktif, `ReminderPlanner` memakai judul netral `AppTexts.reminderTitleHidden` ("Ada tugas yang menunggu") pada **semua** pengingat, termasuk saat HP terbuka (plugin tidak punya versi publik terpisah; OQ-P30, TASK-P063). Isi pengingat hanya memuat waktu, tanpa judul tugas.
6. Ketuk notifikasi membuka rute dalam aplikasi (detail tugas atau timer) lewat `go_router`; payload hanya berisi ID.

### 6.4 Pomodoro dan tidur (Fase 2)

- **Timer (implementasi: 6.27):** sesi menyimpan `started_at` (cap waktu) dan `planned_seconds`; sisa waktu dihitung dari jam sistem, bukan dari hitungan mundur proses, sehingga benar setelah aplikasi di latar belakang atau layar mati. Saat sesi dimulai dijadwalkan satu notifikasi lokal pada saat berakhir (saluran `focus`). Tidak ada foreground service (ADR-P07).
- **Jeda:** kartu pengingat (minum, regang, mata) hanyalah tampilan; menandainya tidak mengubah apa pun selain tampilan.
- **Tidur (implementasi: 6.29):** `ReminderPlanner` menambah pengingat harian pada jam tidur (saluran `sleep`) dan afirmasi pada titik tengah tidur (saluran `sleep_affirmation`, tingkat penting rendah: tanpa suara, tanpa getar, tanpa heads-up). Kedua pengingat dapat dimatikan terpisah.
- **Bentrok blok (implementasi: 6.34):** blok yang bertumpuk pada satu hari dihitung di klien oleh fungsi murni `BlockConflicts`; hasilnya hanya tanda dan tautan, tidak memblokir (FR-P022).
- **Bentrok jam tidur (implementasi: 6.35):** dihitung di klien dari blok jadwal dan jam tidur oleh fungsi murni `SleepWindow` dan `SleepConflictCheck`; hasilnya hanya saran (FR-P026).

### 6.5 Keluar dan hapus akun

Keluar atau 401 yang sah: batalkan semua pengingat terjadwal, hapus basis data lokal dan antrean, hapus token, kembali ke Masuk. Antrean yang belum terkirim ikut hilang; sebelum keluar sukarela, aplikasi mencoba sinkron dulu dan memberi tahu bila gagal ("Ada perubahan yang belum tersimpan. Keluar tetap?"). Hapus akun memakai API-M017 lalu membersihkan lokal dengan cara sama, tanpa sinkron lebih dulu (data memang dihapus); rincian di 6.11.

### 6.6 Tugas, "hari", dan keterlambatan (implementasi TASK-P032) `[Verified: analyze, test, dan uji manual founder, 2026-12-06]`

- **Waktu:** `core/time/floating_time.dart` (`FloatingTime`: format, parse, selisih hari untuk `YYYY-MM-DD` dan `HH:mm`) dan `core/time/day_clock.dart` (`DayClock`) adalah satu-satunya tempat logika tanggal tugas (RULE-P033). `DayClock.displayDate(now)` mengurangi jam awal hari dari `now` (pukul 01.00 masih hari sebelumnya bila jam awal 04.00). Jam sistem diberikan pemanggil (`clockProvider`); jam awal dari `settingsProvider` lewat `dayClockProvider`.
- **Terlambat** `[Assumption]`: tugas tanpa jam terlambat bila hari tampilan sudah lebih besar dari `due_date`; tugas berjam terlambat bila jam dinding melewati jam itu. Tugas selesai tidak pernah ditandai terlambat. Teks: "Terlambat n hari" bila n >= 1, selain itu "Sudah lewat jamnya"; tanpa warna merah (RULE-P052).
- **Daftar:** `TaskListModel.from` memisahkan tugas belum selesai (tenggat terdekat dulu, tanpa tenggat paling bawah, lalu jam, prioritas, waktu dibuat) dan selesai (terakhir diselesaikan dulu). UI membaca `tasksProvider` (aliran Drift) dan tidak memanggil Drift langsung.
- **Aksi:** `TaskActions` (`features/tasks/state`) membungkus `TaskRepository`; setiap metode mengembalikan `bool` dan tidak melempar, sehingga UI cukup menampilkan pesan umum tanpa isi galat (RULE-P040). `update` dengan status yang berubah memanggil `update` lalu `setStatus` (dua transaksi lokal, masing-masing atomik dengan baris `outbox`-nya).
- **Kategori:** pemilih memuat "Tanpa kategori" dan kategori dari Drift; kategori bawaan tetap dibuat server (ADR-P11, OQ-P15).

---

### 6.7 Detail tugas dan subtugas (implementasi TASK-P033) `[Verified: analyze, test, dan uji manual founder, 2026-12-07]`

- **Rute:** `AppRoutes.taskDetail` (`/tasks/:id`, dibuka dengan `context.push`; `AppRoutes.taskDetailPath(id)` membangun jalurnya). `TaskDetailScreen(taskId)` membaca `taskByIdProvider(id)` (aliran Drift `TaskRepository.watchById`) dan `subtasksOfTaskProvider(id)`. Tugas yang tidak ada atau sudah dihapus menampilkan `EmptyState`, bukan galat. Mengetuk kartu di layar Tugas membuka Detail; formulir ubah (SCR-P10) dibuka dari tombol pensil di bar atas Detail dan dari tautan "Geser jadwal?".
- **Subtugas:** `SubtaskActions` (`features/tasks/state`) membungkus `SubtaskRepository` dan tidak melempar (RULE-P040). `add` memeriksa `SubtaskRepository.countForTask` lebih dulu dan mengembalikan `limitReached` pada subtugas ke-21 (`AppConstants.fallbackSubtasksMax`, FR-P005) tanpa menulis apa pun; server tetap memvalidasi batas yang sama (RULE-P023). Pemeriksaan jumlah dan penulisan bukan satu transaksi (satu pengguna, satu perangkat; sinkron dari perangkat lain yang menambah subtugas bersamaan ditolak server). Nama subtugas: 1 sampai 120 karakter (`SubtaskValidator`, `AppConstants.fallbackSubtaskTitleMaxChars`).
- **Kemajuan di kartu:** `SubtaskRepository.watchAll` -> `allSubtasksProvider` -> `subtaskProgressProvider` (`Map<String, SubtaskProgress>` lewat fungsi murni `SubtaskProgress.byTask`). Kartu menampilkan chip "n/m subtugas" dan bilah progres tipis (`shared/widgets/progress_bar.dart`) hanya bila tugas punya subtugas.
- **Komponen UI:** `TaskMetaChips` dan `TaskOverdueRow` dipisah dari `TaskCard` agar kartu dan Detail memakai kode yang sama (perilaku kartu tidak berubah).
- **Hapus tugas** tetap `TaskRepository.delete` (subtugas ikut ditandai hapus tanpa mutasi `subtask` sendiri; server menghapus berantai lewat FK `subtasks.task_id`, Schema ENT-P04).

---

### 6.8 Beranda (implementasi TASK-P034) `[Verified: analyze, test, dan uji manual lolos, dikonfirmasi founder 2026-12-07]`

- **Rute:** `AppRoutes.home` (`/`) memuat `HomeScreen`. Semua data dibaca dari Drift lewat `tasksProvider`, `categoriesProvider`, dan `subtaskProgressProvider`; tidak ada panggilan jaringan, jadi layar bekerja penuh offline.
- **Model:** `TodayModel.from(tasks, clock, now)` (fungsi murni, `features/home/state`) menghitung hari tampilan lewat `DayClock` (RULE-P033). Daftar "Tugas hari ini" = tugas bertenggat hari ini (semua status) + tugas belum selesai yang tenggatnya sudah lewat hari, dikelompokkan per status dan diurutkan dengan aturan `TaskListModel`. Progres harian memakai hanya tugas bertenggat hari ini. "Sedang dikerjakan" = semua tugas berstatus Dikerjakan. `todayModelProvider` dihitung ulang saat daftar tugas atau jam awal hari berubah; jam sistem dibaca saat dihitung.
- **Kategori:** `CategoryTaskCounts.of` menghitung tugas belum selesai per kategori; ubin membuka `/tasks?category=<id>` (`AppRoutes.tasksPath`), dan `TasksScreen(categoryId)` memfilter lewat `categoryTaskListProvider`.
- **UI:** `ProgressRing` (`shared/widgets`), `ProgressCard`, `InProgressCarousel`, `CategoryTile`, dan `HomeLabels` (teks tanggal dan kalimat progres) di `features/home/ui`. `openTaskForm` dan `toggleTaskDone` (`features/tasks/ui/task_screen_actions.dart`) dipakai bersama layar Tugas dan Beranda.
- **Belum ada:** kartu ajakan "Bagi dengan AI" (TASK-P050), avatar (nama pada sapaan sudah ada sejak TASK-P021), lonceng, `SyncStatusChip`. Navigasi bawah dibangun di TASK-P072 (6.32); tombol "Tambah tugas" mengambang dan ikon timer di bar atas dihapus saat itu.

---

### 6.9 Akun dan sesi (implementasi TASK-P021) `[Unverified: kode ditulis 2026-12-07, belum dijalankan]`

- **Berkas:** `features/auth/{data,state,ui}`. `AuthRepository` (satu-satunya tempat JSON akun diparse) memanggil API-M001 s.d. M006 lewat `ApiClient`; `SessionProfile` (nama, email, `email_verified`) disimpan di `flutter_secure_storage` lewat `ProfileStorage` (kunci `auth_profile`), bersama token (`TokenStorage`). `SessionController` (Riverpod `Notifier<SessionState>`) memegang sesi; layar hanya memanggilnya (RULE-P022).
- **`SessionState`:** `SessionLoading` (membaca penyimpanan, tanpa jaringan), `SignedOut(notice)`, `SignedIn(profile, mailNotSent)`. Aplikasi dibuka offline dengan akun yang sudah masuk (NFR-P05): tidak ada panggilan jaringan saat pemulihan sesi. Token tanpa ringkasan akun (penyimpanan rusak) diperlakukan sebagai belum masuk dan token dibuang.
- **Router:** `authRedirect` (fungsi murni, `core/router/auth_redirect.dart`) dipasang sebagai `redirect` go_router dan dipicu ulang setiap `SessionState` berubah. Memuat: layar tunggu `/splash`; belum masuk: hanya `/sign-in`, `/sign-up`, `/forgot-password`; masuk tetapi email belum terverifikasi: hanya `/verify-email`; masuk dan terverifikasi: layar akun tamu dialihkan ke `/`.
- **Alur:** Masuk atau Daftar menyimpan token dan ringkasan akun, lalu `SignedIn`. Akun belum terverifikasi dibawa ke Cek email: "Saya sudah verifikasi" memanggil `GET /me` dan memperbarui sesi bila `email_verified` true; "Kirim ulang email" memanggil API-M005; tautan verifikasi dibuka di email (web). Lupa kata sandi (API-M004) hanya meminta tautan; kata sandi baru dibuat di halaman web `/reset-sandi/{token}` (sama dengan RelaxMate), bukan di aplikasi. Galat 422 per kolom tampil di bawah kolomnya; `invalid_credentials` memakai teks Design ("Email atau kata sandi belum cocok. Coba lagi ya.").
- **Keluar dan 401:** keluar sukarela (`confirmAndSignOut`): konfirmasi (peringatan "Ada perubahan yang belum tersimpan..." bila `outbox` tidak kosong), `POST /auth/logout` (kegagalan jaringan diabaikan, token server dibiarkan kedaluwarsa), `AppDatabase.clearAllData()` (semua tabel lalu baris pengaturan bawaan dibuat ulang, satu transaksi), hapus token dan ringkasan akun. Bila data lokal gagal dihapus, keluar sukarela berhenti dan melapor. Sinyal 401 (`SessionExpiredSignal`, hanya bila sesi `SignedIn`): sama, tanpa konfirmasi, tetap keluar walau data lokal gagal dihapus, lalu Masuk menampilkan "Sesimu sudah berakhir. Silakan masuk lagi." `account_inactive` pada `GET /me`: keluar dengan pesan server. Pembatalan pengingat dilakukan di `SessionController._resetLocal` setelah data lokal dihapus (`reminderCancellerProvider`, TASK-P040, 6.14); kegagalannya tidak menahan keluar. **Risiko diketahui:** sebelum `SyncEngine` (TASK-P031) ada, data tugas belum punya salinan di server, jadi keluar atau 401 menghapusnya untuk selamanya (OQ-P16).
- **Sementara:** tombol "Keluar" ada di pojok kanan atas Beranda dan di layar Cek email sampai layar Pengaturan (TASK-P053). Tombol Keluar sementara itu menjadi menu akun (6.11) dan kini digantikan layar Pengaturan (6.17). Persetujuan Ketentuan dan Privasi di Daftar kini bertautan ke teksnya (TASK-P024, 6.11; OQ-P17). Tanpa paket baru, tanpa perubahan skema Drift, tanpa perubahan backend.

### 6.12 Hasil uji kelayakan pengingat (TASK-P003) `[Riset: sumber resmi dibaca 2026-12-09; uji perangkat: satu perangkat, dikonfirmasi founder 2026-12-09]`

**Kebijakan Play.** `USE_EXACT_ALARM` hanya untuk aplikasi yang fungsi inti-nya alarm, timer, atau kalender dengan notifikasi acara; selain itu Play menyarankan `SCHEDULE_EXACT_ALARM` (diberikan pengguna). Relaxplan adalah aplikasi tugas, jadi tidak memakai `USE_EXACT_ALARM` (Pomodoro di Fase 2 bukan fungsi inti). Tidak ditemukan formulir deklarasi untuk `SCHEDULE_EXACT_ALARM`; **periksa lagi di Play Console saat TASK-P062**.

**Perilaku Android (dokumentasi resmi).**
- Android 12 (API 31): `SCHEDULE_EXACT_ALARM` dibutuhkan untuk alarm tepat; pengguna mengaturnya di "Alarms & reminders".
- Android 13 (API 33): tidak diberikan otomatis pada pemasangan baru yang menargetkan 13+; ada `POST_NOTIFICATIONS` (izin runtime).
- Android 14 (API 34): ditolak secara bawaan untuk pemasangan baru; aplikasi lama yang sudah memilikinya tetap diberikan saat pembaruan; hasil pulihkan data ke perangkat 14 ditolak. Pencabutan oleh pengguna atau sistem membatalkan semua alarm tepat aplikasi dan menghentikannya.
- Android 15: tidak ditemukan perubahan khusus alarm tepat di sumber yang dibaca; dicek di uji perangkat.
- Tanpa izin: alarm tidak tepat; di Android 12+ dapat tertunda hingga sekitar satu jam di luar penghematan baterai, dan `setAndAllowWhileIdle` maupun `setExactAndAllowWhileIdle` tidak lebih dari sekali per sembilan menit per aplikasi saat Doze. Beberapa tugas bertenggat sama dapat tertunda berurutan.
- Hentikan paksa (force stop) menghapus semua alarm sampai aplikasi dibuka lagi (semua Android).

**Plugin `flutter_local_notifications` 23.0.4** (pub.dev): butuh Flutter SDK >= 3.44, `compileSdk` >= 37, AGP >= 9.1.1 (proyek memakai 9.1.0, naik di TASK-P040), desugaring (`desugar_jdk_libs:2.1.4`, `multiDexEnabled`), penerima `ScheduledNotificationReceiver` dan `ScheduledNotificationBootReceiver` di manifest, `RECEIVE_BOOT_COMPLETED`. API memakai parameter bernama (`id:`, `title:`, `scheduledDate:`, `notificationDetails:`, `androidScheduleMode:`); contoh README-nya tidak konsisten, jadi tanda tangan pasti diverifikasi saat `analyze`. Mode tepat tanpa izin hanya mencatat galat dan tidak menjadwalkan: **cek `canScheduleExactNotifications()` sebelum memilih mode**. Batas alarm: README menyebut batas 500 alarm pada Samsung; jendela 200 aman.

**OEM (Xiaomi, Oppo).** Tidak ada dokumentasi resmi pengembang; sumber komunitas (dontkillmyapp.com dan panduan lain) sepakat: Xiaomi (MIUI, HyperOS) paling tidak andal; perlu Autostart, Battery saver "No restrictions", kunci di recents. Oppo, realme, OnePlus (ColorOS): "Do not optimize" atau izinkan aktivitas latar belakang, aktifkan auto-launch, matikan pembekuan latar belakang. Komponen layar OEM tidak dipublikasikan dan dapat berubah, jadi `android_intent_plus` hanya dipakai untuk layar publik (detail aplikasi, pengecualian baterai) dan panduan OEM berupa teks. Menyapu aplikasi dari recents atau pembersih bawaan dapat menghentikan paksa.

**Hasil uji perangkat (founder, 2026-12-09, satu perangkat; model dan versi Android tidak dicatat).** Izin notifikasi diberikan; `canScheduleExactNotifications()` bernilai true. Mode INEXACT, +5 menit: muncul sekitar 2 menit setelah jadwal (layar mati). Mode EXACT setelah izin alarm tepat diaktifkan, +5 menit: tepat waktu. Uji lain (termasuk ketahanan restart) dilaporkan aman; +60 menit tidak diuji. **Keputusan akhir:** karena founder ingin pengingat saat tenggat tepat, `SCHEDULE_EXACT_ALARM` dipertahankan sebagai opsi (ADR-P15). **Batas kesimpulan:** satu perangkat, layar mati hanya beberapa menit (belum Doze dalam), belum diuji di Android 14+ dengan izin ditolak bawaan, dan belum di OEM dengan pengaturan bawaan Xiaomi atau Oppo; perilaku Android 14+ dan OEM dicek di TASK-P061.

**Hasil TASK-P061 (founder, 2026-12-10).** Founder menguji pengingat di perangkat nyata sesuai butir panduan (termasuk Xiaomi dan Oppo, judul netral dengan dua setelan layar kunci) dan melaporkan "sesuai butir dan aman". Angka per perangkat (model, versi, selisih menit) **tidak dilaporkan**, jadi aturan ADR-P15 di bawah tidak dapat dievaluasi dengan angka; ADR-P15 dipertahankan apa adanya (izin alarm tepat tetap opsional).

**Aturan keputusan ADR-P15.** Bila di >= 2 perangkat nyata (termasuk satu Xiaomi atau Oppo) mode `INEXACT` menampilkan notifikasi dalam kira-kira 10 menit pada layar mati dan Doze: buang `SCHEDULE_EXACT_ALARM` dan kartu izinnya (lebih sederhana, tanpa risiko Play). Bila tidak: pertahankan sebagai peningkatan opsional di Pengaturan. Alat uji: spike sekali pakai di luar repo (tidak di-commit).

### 6.14 Penjadwal pengingat lokal (implementasi TASK-P040) `[Verified: analyze, test, build debug, dan uji manual perangkat lolos, dikonfirmasi founder 2026-12-09]`

Lapisan: `core/notifications/` (tanpa Flutter kecuali `local_notifications_platform.dart`) dan `features/reminders/{state,ui}`.

- **`ReminderPlanner.build(tasks, reminderOffsets, now)`** (murni, 6.3 langkah 1): tugas berjam menghasilkan satu pengingat per selisih menit (`task:<id>:offset:<menit>`); tugas **hanya bertanggal** memakai selisih yang dibulatkan ke hari (`menit ~/ 1440`) dan berbunyi pukul `AppConstants.reminderDateOnlyHour` (09.00) di hari itu, selisih yang jatuh di hari sama digabung (`task:<id>:day:<hari>`) `[Assumption]` OQ-P24. Yang waktunya sudah lewat atau lebih jauh dari 30 hari dibuang; sisanya diurut (waktu, kunci) dan dipotong 200. Teks isi: "Tenggat besok pukul 16.00." (tanpa janji ketepatan menit). Payload `task:<id>` (RULE-P045).
- **`ReminderScheduler.replan({force})`**: membaca masukan lewat `loadInput` (tugas belum selesai berTenggat dan pengaturan, dari repository), membandingkan dengan tabel `scheduled_reminders` (Schema ENT-L03, skema Drift 3), lalu: membatalkan alarm yang tidak lagi diperlukan (yang sudah berbunyi hanya dihapus dari catatan agar notifikasi yang sudah tampil tidak hilang), menjadwalkan yang baru atau berubah (dibandingkan lewat `signature`: sidik jari waktu, judul, teks, saluran, mode tepat, dan visibilitas), lalu menulis catatan dalam satu transaksi. Pengingat yang gagal dijadwalkan tidak dicatat sehingga dicoba lagi. ID notifikasi = FNV-1a 32 bit dari kunci (31 bit), tabrakan diselesaikan dengan ID berikutnya. Panggilan bersamaan diserialkan dengan satu putaran lanjutan.
- **Penyegaran penuh** (semua dijadwalkan ulang, idempoten): putaran pertama setiap proses, perubahan zona waktu, atau `force`. Ini memulihkan alarm yang hilang karena hentikan paksa, pembersih OEM, atau pencabutan izin alarm tepat. Mode (tepat atau tidak) dipilih dari `canScheduleExactNotifications()` pada setiap putaran (ADR-P15) dan ikut dalam `signature`, jadi pencabutan atau pemberian izin menjadwalkan ulang otomatis.
- **Pemicu**: `ReminderTriggers` (ditunda 600 ms) dipanggil saat dibuat (aplikasi dibuka), saat aliran Drift tugas atau pengaturan berubah (mutasi lokal dan hasil pull), saat kembali ke depan (`ReminderLifecycleGate`); `SyncEngine.onRemoteChanges` juga memanggil `replan()` setelah pull. Keluar akun dan 401 memanggil `cancelAll()` setelah data lokal dihapus (`reminderCancellerProvider`).
- **Plugin** (`LocalNotificationsPlatform`, API diperiksa terhadap sumber `flutter_local_notifications` 23.0.4): `zonedSchedule(id:, scheduledDate:, notificationDetails:, androidScheduleMode:, ...)`; mode `exactAllowWhileIdle` bila izin tepat aktif, selain itu `inexactAllowWhileIdle`; saluran `deadline` (penting tinggi, kategori `reminder`); ikon kecil `ic_stat_reminder` (+ `res/raw/keep.xml` untuk R8). Waktu dinding mengambang diubah ke `TZDateTime` zona perangkat (`flutter_timezone`). Plugin menolak waktu yang sudah lewat, jadi `schedule` mengembalikan `false` bila kurang dari 5 detik dari sekarang.
- **Judul di notifikasi (RULE-P045, OQ-P30; TASK-P063) `[Verified: analyze, test, dan uji manual perangkat lolos, dikonfirmasi founder 2026-12-10]`**: saat "sembunyikan judul" aktif, `ReminderPlanner.build(hideTitle: true)` mengganti judul notifikasi dengan `AppTexts.reminderTitleHidden` ("Ada tugas yang menunggu"); judul tugas tidak ada di judul, isi, maupun payload. `ReminderScheduler` meneruskan `input.hideTitleOnLockscreen`; judul masuk ke sidik jari, jadi mengubah saklar menjadwalkan ulang semua pengingat (alarm yang sudah berbunyi tidak berubah). `NotificationVisibility.private` tetap dipakai sebagai lapis tambahan di layar kunci; bila mati, `public`. Alasan: `private` hanya menyamarkan bila layar kunci sistem menyembunyikan konten sensitif `[Inference]`, jadi tidak cukup sendirian. Konsekuensi: judul juga tersembunyi saat HP terbuka (tanpa `publicVersion`, tidak ada dua versi). Ini menutup penyimpangan dari 6.3 langkah 5 yang dicatat TASK-P040. Teks saklar: "Sembunyikan judul di notifikasi". OQ-P11 (bawaan tampil atau sembunyi) tetap terbuka; bawaan kolom tetap `false`.
- **Ketuk notifikasi**: `reminderNavigationProvider` menerima payload (saat berjalan lewat `taps`, saat dibuka dari mati lewat `takeLaunchPayload`), menunggu sesi masuk dan terverifikasi, lalu `go('/')` dan `push('/tasks/<id>')` sehingga kembali berakhir di Beranda. Belum masuk: tujuan dibuang.
- **Tidak termasuk (P041)**: meminta izin notifikasi atau alarm tepat dan kartu penjelasannya (RULE-P041, P074). Selama itu, di Android 13+ izin notifikasi harus diaktifkan manual di pengaturan sistem agar pengingat tampil; tanpanya alarm tetap dijadwalkan tetapi sistem menyembunyikan notifikasinya.
- **Build Android**: AGP 9.1.1, `compileSdk = max(flutter, 37)`, desugaring `desugar_jdk_libs:2.1.4`, `multiDexEnabled`, izin dan penerima di manifest (6.12, bagian 10).
- **Verifikasi:** founder menjalankan `analyze`, `test` (325), `build apk --debug`, dan uji perangkat (lolos); Android 14+ izin ditolak bawaan, Doze dalam, dan OEM Xiaomi atau Oppo tetap di TASK-P061. Di sandbox: `dart format`; `ReminderPlanner`, `ReminderOffsets`, `ReminderHash`, `ReminderPayload`, dan `ReminderScheduler` (dengan platform dan penyimpanan palsu) dijalankan dengan Dart 3.14.3 lewat shim `flutter_test`: 33 tes lolos. 

---

### 6.15 Penyiapan pengingat dan izin (implementasi TASK-P041) `[Verified: analyze, test, build debug, dan uji manual lolos, dikonfirmasi founder 2026-12-09]`

Lapisan: `core/notifications/{reminder_permissions,local_notification_permissions,android_settings_launcher}.dart` dan `features/reminders/{data,state,ui}`.

- **Antarmuka.** `ReminderPermissions` (baca status, minta notifikasi, minta alarm tepat, buka pengaturan notifikasi) diimplementasi `LocalNotificationPermissions` dengan `flutter_local_notifications` 23.0.4 (`areNotificationsEnabled`, `requestNotificationsPermission`, `canScheduleExactNotifications`, `requestExactAlarmsPermission`, `openAppNotificationSettings`, ditambahkan di 22.3.0; API dibaca dari sumber). `SystemSettingsLauncher` (daftar pengecualian baterai, info aplikasi) diimplementasi `AndroidSettingsLauncher` dengan `android_intent_plus`.
- **Alur.** `ReminderSetupController` membaca izin saat dibuat dan saat aplikasi kembali ke depan (`ReminderLifecycleGate`, layar Penyiapan). Izin hanya diminta dari tombol di kartu yang penjelasannya sudah tampil (RULE-P041, P074). Setelah dialog notifikasi pernah tampil (`notificationAsked`, `shared_preferences`), tombol berubah menjadi "Buka pengaturan notifikasi" `[Assumption]`: dialog kedua tidak ditawarkan, karena sistem membatasi dialog dan jalur pengaturan selalu bekerja. Setelah izin berubah, `replan()` diminta supaya mode tepat atau tidak tepat ikut berubah (6.14).
- **Layar SCR-P07** (`ReminderSetupScreen`, rute `/setup` dan `/reminders`): kartu Notifikasi, kartu Pengingat tepat waktu (opsional, ADR-P15), kartu panduan baterai (teks, tombol ke layar baterai dan info aplikasi, tips Xiaomi dan Oppo dapat dibuka). `/setup` dibuka sekali setelah masuk dan terverifikasi: `authRedirect(setupPending: true)` mengarahkan hanya dari Beranda, jadi tautan notifikasi tidak terhalang. "Mulai pakai" dan "Nanti saja" sama-sama menandai selesai. `/reminders` membuka layar yang sama dari Pengaturan (TASK-P053, 6.17; sebelumnya dari menu akun sementara).
- **Beranda.** `ReminderHintCard` (peach, bukan merah) tampil bila notifikasi mati, Penyiapan selesai, dan belum ditutup (hanya untuk sesi proses); tombol "Atur pengingat" membuka `/reminders`.
- **`android_intent_plus` diputuskan dipakai** (6.1.0, butuh AGP >= 8.12.1, Gradle >= 8.13; proyek AGP 9.1.1 dan Gradle 9.3.1 memenuhi): hanya membuka `ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS` dan `ACTION_APPLICATION_DETAILS_SETTINGS`. `ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` **tidak dipakai** (butuh izin yang dibatasi Play dan dilarang RULE-P041). Tanpa `<queries>` karena tidak ada `canResolveActivity`; bila layar tidak ada, jatuh ke info aplikasi, lalu petunjuk manual. Layar OEM tidak dibuka (komponen tidak terdokumentasi).
- **Penanda** `reminder_setup_done` dan `notification_permission_asked` per perangkat (bukan per akun; izin milik perangkat), dibaca sekali di `bootstrap` (`sharedPreferencesProvider`). Tanpa perubahan skema Drift, manifest, atau backend.
- **Teks panduan OEM** bersumber komunitas (6.12), bernada saran; diuji di TASK-P061. Jam tidur di SCR-P07 menunggu Fase 2. Teks Design "dari Pengaturan" sempat diganti "dari menu akun"; dikembalikan di TASK-P053.

### 6.16 Uji skala pengingat (TASK-P042, OQ-AP5) `[Verified: analyze, test, dan uji manual perangkat lolos, dikonfirmasi founder 2026-12-10]`

Tanpa perubahan kode aplikasi, skema, izin, atau backend. Baru: `test/core/notifications/reminder_scale_test.dart` (17 tes) dan `tool/seed_tasks.mjs` (mengisi akun uji `@example.test` dengan tugas dummy lewat `POST /relaxplan/sync/push`; `--cleanup` menghapusnya).

**Temuan (diverifikasi dengan tes murni di sandbox, Dart 3.14.3):**
- Kapasitas 200 = 66 tugas berjam (3 selisih bawaan) atau 100 tugas hanya bertanggal (2 pengingat) atau 20 tugas dengan 10 selisih (batas server) yang semuanya jatuh di jendela 30 hari. Di atas itu daftar dipotong **murni menurut waktu**: yang terdekat dijadwalkan, yang terjauh menunggu.
- Pemotongan dapat memisahkan pengingat satu tugas (mis. "1 hari sebelum" terjadwal, "saat tenggat" belum); ini perilaku yang dipilih (ADR-P06), bukan galat.
- Jendela bergulir bekerja: setelah alarm berbunyi dan `replan()` jalan, pengingat berikutnya masuk; jumlah alarm tidak pernah melebihi 200, catatan lokal selalu sama dengan alarm sistem, dan alarm yang sudah berbunyi tidak dibatalkan. Tugas baru yang lebih dekat menyingkirkan alarm paling akhir (dibatalkan) tepat sebanyak pengingat barunya.
- Putaran tanpa perubahan tidak memanggil sistem sama sekali. Batas 30 hari tepat di batas ikut, semenit lewat tidak. 10.000 tugas dihitung dalam waktu jauh di bawah 5 detik.
- Batas alarm sistem tercapai (disimulasikan): tidak ada galat yang keluar, hanya yang berhasil dicatat, dan sisanya dicoba lagi pada putaran berikutnya (satu panggilan gagal per pengingat yang tertinggal).

**Batas yang tidak bisa dihilangkan tanpa kerja latar belakang (RULE-P032, P060):** jadwal hanya dihitung ulang saat aplikasi dibuka, tugas berubah, atau kembali ke depan. Pengguna dengan lebih dari 200 pengingat dalam jendela yang tidak membuka aplikasi selama jangkauan 200 pengingat itu (mis. 10 hari) tidak akan menerima pengingat setelah pengingat ke-200 berbunyi, dan tugas bertenggat lebih dari 30 hari baru dijadwalkan saat aplikasi dibuka dalam jendelanya. Untuk pemakaian normal (aplikasi dibuka tiap hari) ini tidak terasa; dicatat sebagai batas yang diketahui.

**Batas sistem Android:** AOSP menetapkan maksimum 500 alarm bersamaan per aplikasi (`MAX_ALARMS_PER_UID`, tidak dapat diatur di bawah 500; dilaporkan juga sebagai `Maximum limit of concurrent alarms 500` pada plugin ini), jadi 200 menyisakan 300. Galat itu datang sebagai `PlatformException`, yang ditangkap `ReminderScheduler`. `[Verified: sumber AOSP dan laporan masalah plugin; bukan diuji di perangkat]`

**Biaya penyegaran penuh (temuan dari sumber `flutter_local_notifications` 23.0.4, belum diukur):** setiap `zonedSchedule` membaca lalu menulis ulang seluruh cache JSON jadwal (`SharedPreferences`) di thread platform. Penyegaran penuh pada putaran pertama setiap proses (6.14) berarti 200 panggilan, masing-masing menulis ulang hingga 200 entri (kira-kira 20.000 serialisasi). Dampak pada HP lambat (Oppo, Xiaomi) harus diukur di perangkat; bila terasa (patah-patah atau ANR saat aplikasi dibuka dengan 200 pengingat), opsi perbaikan dicatat di TL-P24. Tidak ada perubahan perilaku dibuat sebelum ada ukuran nyata.

**Keputusan OQ-AP5 (ditutup 2026-12-10):** batas 200 dan jendela 30 hari dipertahankan; uji perangkat founder lolos. Tinjau ulang setelah TASK-P052, karena rencana AI membuat banyak tugas sekaligus (hingga 31 per rencana) dan lebih mudah mencapai batas. **Tinjauan TASK-P077 (2026-12-13):** pengingat tidur mengambil jatah tetap dari batas 200 (lihat 6.29); batas 200 dan jendela 30 hari untuk tugas tidak diubah.


### 6.17 Pengaturan (implementasi TASK-P053) `[Verified: analyze, test, dan uji manual lolos, dikonfirmasi founder 2026-12-10]`

- **Berkas:** `features/settings/state/{settings_choices,settings_actions}.dart`, `features/settings/ui/{settings_screen,profile_card,reminder_offsets_sheet,day_start_sheet,about_sheet}.dart`, `shared/widgets/{settings_tile,settings_group}.dart` (CMP-P13). Rute `/settings` (`AppRoutes.settings`), dibuka dari ikon di Beranda. `account_menu_button.dart` (menu akun sementara, 6.11) dihapus.
- **Alur data (RULE-P022, RULE-P034):** layar membaca `settingsProvider` (aliran Drift, satu baris `me`) dan menulis lewat `SettingsActions` yang membungkus `SettingsRepository.update`; setiap tulis adalah satu transaksi baris lokal + mutasi `outbox` (`settings`, ID `me`), lalu `SyncEngine` mengirimnya. Kegagalan menjadi `false` dan layar menampilkan "Belum bisa menyimpan. Coba lagi, ya." tanpa isi galat (RULE-P040).
- **Pengaturan yang tersedia (Fase 1):** profil (nama dan email dari `SessionProfile`, hanya baca; OQ-P25); izin notifikasi dan baterai (membuka `/reminders`, 6.15); waktu pengingat tenggat (`reminder_offsets`); sembunyikan judul di notifikasi (`hide_title_on_lockscreen`, 6.14); jam awal hari (`day_start_hour`, FR-P009); tampilan awal (informasi "Daftar"); Ketentuan, Privasi, Tentang, Keluar (6.5), Hapus akun (6.11). Kontak bantuan ditambahkan di TASK-P054 (6.18). Tidak ada: Bantuan dan umpan balik (OQ-P26), tidur dan istirahat, Pomodoro, kategori, cara menilai prioritas, Hubungkan Relaxmate (fase berikutnya).
- **`SettingsChoices` (fungsi murni):** `offsetOptions(text)` = pilihan bawaan {1440, 60, 0} ditambah selisih lain yang sudah ada di pengaturan, urut terbesar dahulu (agar selisih dari perangkat lain tidak hilang diam-diam); `serializeOffsets(set)` = terbesar dahulu dipisah koma, kosong = tanpa pengingat; `offsetLabel` dan `offsetsSummary` untuk teks; `dayStartHours` = 0..6 (sama dengan batas server `between:0,6`). `SettingsActions.setDayStartHour` menolak jam di luar 0..6.
- **Efek samping:** `ReminderTriggers` sudah mendengarkan `settingsProvider`, jadi mengubah selisih pengingat atau "sembunyikan judul" memicu `replan()` (RULE-P072) tanpa kode baru; mengubah jam awal hari langsung memengaruhi `dayClockProvider` (Beranda, daftar tugas).
- **Server:** tanpa perubahan. Entitas `settings` dan validasinya ada sejak TASK-P012 (`reminder_offsets` maks 40 karakter dan hanya angka dipisah koma, `day_start_hour` 0..6, `hide_title_on_lockscreen` boolean). Teks kosong untuk `reminder_offsets` bergantung pada `ConvertEmptyStringsToNull` lalu `ApplySyncMutations` yang mengubah `null` menjadi teks kosong; **belum diuji ke server nyata** (uji manual P053).
- **Status layar (RULE-P053):** memuat = tanpa spinner (data lokal, hampir seketika); kosong = tidak berlaku; galat membaca = `ErrorAlert` dengan "Coba lagi" (`ref.invalidate`); sukses = perubahan terlihat seketika dari aliran Drift; offline = tidak berlaku (sepenuhnya lokal). Aksesibilitas: baris minimal 56dp dan tumbuh dengan skala teks, target sentuh >= 48dp, baris saklar digabung menjadi satu node semantik (`MergeSemantics`); TalkBack dan skala 200% diperiksa manual.

### 6.18 Kontak bantuan (implementasi TASK-P054) `[Verified: analyze, test, dan uji manual lolos, dikonfirmasi founder 2026-12-10]`

- **Layar** `CrisisContactsScreen` (`features/crisis/ui`, rute `/crisis-contacts`, SCR-P21): dibuka dari Pengaturan; `authRedirect` mengizinkannya di semua keadaan sesi.
- **Sumber data** (`CrisisContactsRepository`): salinan di `shared_preferences` (`crisis_contacts`); bila belum ada atau rusak, aset `assets/crisis/contacts.json`. Layar tidak menunggu jaringan.
- **Penyegaran:** `GET /crisis-contacts` (API-M011) hanya saat sudah masuk: sekali ketika sesi masuk terbaca (`crisisContactsPrefetchProvider`) dan setiap layar dibuka. Gagal atau daftar tanpa kontak sah tidak menimpa salinan. `crisis_contacts_version` dari `/config` dan `/me` tidak dipakai.
- **Aksi:** `ContactLauncher` membuka `ACTION_DIAL` (`tel:`, ekstensi menjadi jeda koma, sama dengan web) atau `ACTION_VIEW` (hanya `https`) lewat `android_intent_plus`; tanpa izin baru. Bila gagal, pesan memuat nomor atau alamatnya.
- **Catatan gaya hidup:** widget bersama `LifestyleNote` (FR-P050, RULE-P046); wajib dipakai layar tidur dan istirahat Fase 2.

### 6.19 Onboarding dan status layar (implementasi TASK-P035) `[Verified: dijalankan dan diuji founder 2026-12-10]`

- **Onboarding (SCR-P02):** `features/onboarding/{data,state,ui}`. `OnboardingPreferences` (`SharedOnboardingPreferences`, kunci `onboarding_done` di `shared_preferences`, per perangkat, tidak dihapus saat keluar akun) dan `OnboardingPendingNotifier` (`onboardingPendingProvider`, dibaca serempak karena `sharedPreferencesProvider` sudah di-override di `bootstrap`). Isi slide di `onboardingSlides` (satu daftar, teks dari `AppTexts`). Rute `AppRoutes.onboarding` (`/welcome`).
- **Pengalihan:** `authRedirect(onboardingPending:)`. Tamu dengan Onboarding tertunda dibawa ke `/welcome` dari rute mana pun kecuali teks hukum dan Kontak bantuan; setelah selesai, `/welcome` menuju Masuk. Akun yang sudah masuk tidak pernah melihat Onboarding (`/welcome` menuju Beranda atau Cek email). `routerProvider` mendengarkan `onboardingPendingProvider` seperti `setupPendingProvider`. Urutan awal menjadi: layar tunggu, Onboarding (sekali), Masuk atau Daftar, Cek email, Penyiapan (sekali), Beranda.
- **Selesai:** "Lewati", "Buat akun", dan "Saya sudah punya akun" memanggil `complete()` lalu `router.go(...)`; `GoRouter` diambil sebelum menunggu karena perubahan penanda memicu pengalihan yang menutup layar.
- **Status sinkron (CMP-P15):** `features/sync/state/sync_display.dart`: fungsi murni `syncDisplayOf(SyncStatus, pendingCount)` menjadi `SyncDisplay` (`saved`, `pending`, `offline`); `offline` menang, lalu antrean berisi atau status `pending`/`failed` menjadi "Menunggu sinkron". `syncDisplayProvider` membaca `syncControllerProvider` dan `pendingMutationCountProvider`. `SyncStatusChip` di Beranda.
- **Offline (CMP-P16):** `offlineBannerVisibleProvider` benar selama `SyncStatus.offline` dan banner belum ditutup (`OfflineBannerDismissed`, hanya dalam memori; terbuka lagi setelah status keluar dari offline lalu offline kembali). Tidak ada pemantau koneksi: offline baru terdeteksi pada putaran sinkron berikutnya (masuk, kembali ke depan, mutasi, tarik untuk menyegarkan) dan banner hilang setelah putaran yang berhasil `[Assumption]`. Tanpa paket baru.
- **Status per layar:** tabel Design bagian 4 dilengkapi untuk semua layar Fase 1 yang sudah ada. Layar yang sepenuhnya lokal mencatat offline sebagai "tidak berlaku"; layar yang memakai jaringan (akun, Hapus akun, Kontak bantuan) sudah menampilkan pesan offline sejak task masing-masing.

### 6.20 Aksesibilitas dasar (implementasi TASK-P036) `[Verified: analyze, test, dan uji manual lolos, dikonfirmasi founder 2026-12-10]`

Tinjauan statis seluruh `lib/` terhadap RULE-P055 dan NFR-P03 (Flutter tidak ada di sandbox, jadi tanpa TalkBack dan tanpa tes yang dijalankan). Temuan dan perbaikannya:

- **Label isian (`InputField`):** label terlihat berupa `Text` terpisah, sehingga TalkBack membaca kolom sebagai "kotak edit" tanpa nama. Kini label itu disembunyikan dari pembaca layar (`ExcludeSemantics`) dan dipasang pada isiannya (`Semantics(label:)`), jadi nama kolom disebut sekali saat fokus. Galat kolom tetap `liveRegion`.
- **Aksi ketuk eksplisit:** `Semantics(excludeSemantics: true)` membuang aksi ketuk milik `InkWell` di dalamnya (`InkWell` hanya memberi `onTap` semantik, tanpa peran tombol). Kontrol yang memakai pola itu (`AppChip`, segmen `AppSegmentedControl`, `DateTimePill`, `TaskCheckbox`, `CategoryTile`, kepala grup "Selesai" di layar Tugas) kini juga mengisi `onTap` pada `Semantics`, agar Switch Access dan Voice Access dapat mengaktifkannya (TalkBack sebelumnya mengandalkan ketukan pada titik tengah).
- **Peran tombol:** `SurfaceCard` dan `SettingsTile` yang bisa diketuk kini berperan `button` (kartu tugas, kartu "Sedang dikerjakan", baris Pengaturan). `SettingsTile` dengan `trailing` (saklar) tidak diberi peran tombol agar gabungan semantik dengan saklar tidak ganda (`MergeSemantics` di baris "Sembunyikan judul").
- **Heading:** judul `EmptyState` ditandai `header`.
- **Pengurangan gerak:** semula hanya animasi centang, titik halaman, dan Onboarding yang menghormati `MediaQuery.disableAnimations` (`RbMotion.resolve`). Kini `ReducedMotionScope` (`shared/widgets`, dipasang di `builder` `MaterialApp` di atas Navigator) mengganti transisi antarlayar dengan tampil langsung, dan `AppBottomSheet` serta `AppConfirmDialog` memakai `AnimationStyle.noAnimation` saat gerak dikurangi.
- **Tanpa perubahan:** target sentuh (tema tombol sudah `minimumSize` 48dp, `IconButton` memakai area 48dp, token `RbSize.touchTarget`), teks utuh pada skala besar (`IntrinsicHeight` pada baris horizontal Beranda, `Flexible` pada chip, judul memotong dua baris tetapi label semantik penuh), dan label progres sudah memadai menurut tinjauan kode.
- **Tes baru:** `test/a11y/a11y_helpers.dart` (`useNarrowScreenWithLargeText`: layar 360dp, teks 200%; `expectAccessibleTargets`: `androidTapTargetGuideline` dan `labeledTapTargetGuideline`) dipakai satu tes baru di Beranda (offline, pengingat mati, kategori berjudul panjang), daftar Tugas (terlambat, prioritas tinggi, subtugas, grup Selesai terbuka), Detail tugas, Pengaturan, Onboarding (slide pertama dan terakhir), Masuk, dan Daftar (dengan galat tampil); `accessibility_semantics_test` (label isian, aksi ketuk, peran tombol, heading); `reduced_motion_test` (transisi layar dan sheet).
- **Belum dicakup tes otomatis:** layar Penyiapan pengingat, Kontak bantuan, teks hukum, dan Cek email; kontras warna (TL-P27); dialog konfirmasi saat gerak dikurangi (hanya tinjauan kode); urutan fokus TalkBack dan keterbacaan nyata hanya lewat uji manual.

### 6.21 Audit privasi dan tinjauan izin manifest (TASK-P060) `[Verified: alat, tes, build prodRelease, dan audit --release dijalankan founder 2026-12-10]`

- **Alat:** `tool/privacy_audit.mjs` (Node 18+, tanpa dependensi, hanya membaca; keluaran memuat lokasi `berkas:baris`, **tidak pernah isi rahasia**) dan `tool/privacy_audit.test.mjs` (`node --test`, 40 tes fixture: tiap pelanggaran disuntikkan satu per satu dan harus tertangkap). Kode keluar 0 bila tanpa FAIL, 1 bila ada, 2 salah pakai. Status per pemeriksaan: `PASS`, `WARN`, `FAIL`, `SKIP` (tidak dijalankan, mis. tanpa manifest gabungan atau `--api-base-url`). Opsi `--release` menaikkan WARN yang menjadi syarat RULE-P048 (kontak dummy, endpoint dev, penandatanganan debug, API non-HTTPS) menjadi FAIL.
- **Pemeriksaan:** manifest utama (izin hanya daftar di bawah, `allowBackup=false`, tanpa cleartext atau `debuggable`, komponen diekspor hanya peluncur, tanpa layanan atau AccessibilityService, `<queries>`); manifest debug dan profile; manifest gabungan hasil build (`--merged`, atau dicari di `build/app/intermediates` varian `prodRelease`); Gradle (application ID, `debuggable`, kata sandi keystore tertanam, kunci debug); berkas terlarang yang akan masuk repo dan pola `.gitignore` (RULE-P013); kunci dan token tertanam; email dan nomor di luar contoh; paket terlarang di `pubspec.yaml` dan `pubspec.lock` (analitik, crash, iklan, latar belakang, izin berat, WebSocket, klien AI); log (`print`, `debugPrint`, `dart:developer`, interceptor HTTP); panggilan AI langsung; URL literal; sisa endpoint atau akun dev; papan klip, berbagi, penyimpanan luar; kunci `shared_preferences`; payload notifikasi hanya ID; lapisan privasi aplikasi terbaru; kontak bantuan bawaan; `API_BASE_URL`. Komentar Dart dan `*.g.dart` tidak dihitung.
- **Batas:** analisis statis atas sumber (dan manifest gabungan bila diberikan). Tidak memeriksa APK atau AAB akhir, perilaku saat berjalan, atau isi lalu lintas jaringan. Lolos bukan bukti bebas kebocoran (TL-P28).
- **Tinjauan izin manifest utama:**

| Izin | Alasan | Catatan |
|---|---|---|
| `INTERNET` | Sinkron dan API | Wajib |
| `POST_NOTIFICATIONS` | Pengingat (Android 13+) | Diminta setelah penjelasan (TASK-P041) |
| `RECEIVE_BOOT_COMPLETED` | Jadwal ulang pengingat setelah boot | Dipakai penerima boot plugin |
| `VIBRATE` | Notifikasi | Juga ditambahkan plugin |
| `SCHEDULE_EXACT_ALARM` | Pengingat tepat waktu, opsional bagi pengguna | ADR-P15; di Android 14+ ditolak bawaan (6.12); `USE_EXACT_ALARM` tidak dipakai |

Manifest debug dan profile hanya menambah `INTERNET`; cleartext hanya di debug. Semua komponen sesuai: `MainActivity` (satu-satunya yang diekspor, peluncur) dan dua penerima notifikasi (`exported=false`); tanpa layanan, penyedia konten, atau `AccessibilityService`.

- **Manifest gabungan `prodRelease` nyata `[Verified: founder 2026-12-10]`:** hanya `INTERNET`, `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE`, `SCHEDULE_EXACT_ALARM`, dan izin tanda tangan AndroidX; komponen `MainActivity` (diekspor), dua penerima notifikasi, `InitializationProvider`, dan `ProfileInstallReceiver` (izin `DUMP`). Alat menemukannya otomatis di `build/app/intermediates/merged_manifest/prodRelease/`. Prediksi sebelum build (dari manifest plugin di GitHub, tidak lagi perlu): manifest plugin dibaca dari GitHub (bukan hasil build). `flutter_local_notifications` (tag v23.0.4) hanya menambah `VIBRATE` dan `POST_NOTIFICATIONS`; `android_intent_plus`, `flutter_secure_storage`, `package_info_plus`, dan `shared_preferences_android` (cabang utama) tidak menambah izin atau komponen; manifest `flutter_timezone`, `drift_flutter` (`sqlite3_flutter_libs`), dan `path_provider_android` tidak berhasil dibaca. AndroidX lazimnya menambah izin tanda tangan `*.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`, penyedia `InitializationProvider` (tidak diekspor), dan `ProfileInstallReceiver` (diekspor, dilindungi izin `DUMP`); alat mengizinkan ketiganya. Ulangi `flutter build apk --release --flavor prod ...` lalu `node tool/privacy_audit.mjs --release` setiap kali plugin atau izin berubah.
- **Hasil pada repo (founder, mode standar):** 14 lolos, 2 dilewati, 3 peringatan, 0 gagal; mode `--release` dengan manifest gabungan dan `--api-base-url`: 16 lolos, 2 peringatan, 1 gagal (kunci debug, TASK-P062). Peringatan: (1) rilis masih ditandatangani kunci debug (diketahui, TASK-P062); (2) lapisan privasi daftar aplikasi terbaru tidak ada, diputuskan tidak dibuat di Fase 1 (OQ-P29, kini hanya INFO di alat); (3) "Sembunyikan judul" bertumpu pada `NotificationVisibility.private`, diputuskan diganti judul netral (OQ-P30); dikerjakan di TASK-P063, setelah itu WARN ini hilang dari alat. Kode `lib/` bersih dari log, URL literal, papan klip, penyimpanan luar, SDK terlarang, dan panggilan AI langsung.
- **Tanpa perubahan kode aplikasi, skema, izin, atau backend.**

### 6.22 Consent AI Relaxplan (implementasi TASK-P022) `[Verified: Postman, tes, dan uji web dan mobile lolos, dikonfirmasi founder 2026-12-11; gerbang belum dipasang ke layar (P050)]`

- **Keputusan:** consent terpisah dari RelaxMate (ADR-P16): teks, versi (`relaxboss.relaxplan_ai_consent_version`), dan catatan sendiri. Tanpa pilihan pelatihan (OQ-P13 diputuskan: Relaxplan tidak mengekspor data untuk pelatihan). Consent RelaxMate tidak berlaku bagi Relaxplan dan sebaliknya.
- **Server (repo web):** kolom `relaxplan_ai_consent_at` dan `relaxplan_ai_consent_version` di tabel `users` (migration `2026_12_11_000025`, hanya tambah kolom, `down()` menghapusnya); `User::hasRelaxplanAiConsent()` (versi lama dianggap belum); Action `GrantRelaxplanAiConsent` (idempoten); `RelaxplanConsentInfo`; middleware `relaxplan.consent` (403 `consent_required`, selalu JSON); rute API-P010. Teks di `config/relaxboss.php` `relaxplan_consent`; mengubah teks berarti menaikkan versi (RULE-049). Hanya `POST /relaxplan/split` digerbang; sinkron dan rute lain tidak (ADR-P12). Hapus akun menghapus kolomnya bersama baris pengguna.
- **Klien:** `features/consent/{data,state,ui}`: `AiConsentRepository` (`GET`/`POST /relaxplan/consent`), `aiConsentProvider` (autoDispose, tanpa percobaan ulang otomatis, dibaca dari server setiap gerbang dibuka), `AiConsentGate({child, onDeclined})`. Gerbang: memuat, galat (pesan dari `ApiException`, "Coba lagi"; offline memakai `errorOffline`), sudah setuju menampilkan `child`, belum setuju menampilkan teks server dengan "Setuju dan lanjut" dan "Nanti saja"; gagal mencatat menampilkan pesan dan teks tetap. Tanpa penyimpanan di perangkat. Klien tidak menyimpan atau menggandakan teks maupun versi (FR-P002).
- **Terpasang di TASK-P050:** `SplitScreen` membungkus seluruh alur (formulir, memuat, galat, hasil) dengan `AiConsentGate`; 403 `consent_required` dari `POST /relaxplan/split` memanggil `ref.invalidate(aiConsentProvider)` sehingga gerbang terbuka lagi dengan isian utuh (6.23).

### 6.23 Bagi dengan AI: formulir dan permintaan (implementasi TASK-P050) `[Verified: analyze, test, dan uji manual lolos, dikonfirmasi founder 2026-12-12]`

- **Berkas:** `features/planner/data/{split_limits,split_request,split_result,planner_repository}.dart`, `state/{split_prefill,split_draft,split_state,split_form_validation,split_controller}.dart`, `ui/{split_screen,split_form,split_loading_view,split_failure_view,split_result_view,split_labels}.dart`; `features/home/ui/ai_hint_card.dart` (CMP-P11); rute `/split` (`AppRoutes.split`, isian awal lewat `extra` `SplitPrefill`); `TaskFormSheet` mendapat parameter `prefill` dan tombol "Bagi dengan AI" (hanya saat tambah tugas); `openTaskForm` mengembalikan hasil formulir. Tanpa paket baru, skema Drift, izin, atau perubahan backend.
- **Alur:** formulir (SCR-P13) -> `SplitController.submit()` memvalidasi di klien (`SplitFormValidator`, hanya kemudahan; RULE-P023) -> `PlannerRepository.split` (`POST /relaxplan/split`, badan tepat tujuh isian: `title`, `category_id`, `start_date`, `deadline`, `minutes_per_day`, `skip_weekdays`, `note`; FR-P018, RULE-P082) -> hasil (`SplitResult`, hanya di memori) atau galat. Seluruh layar berada di balik `AiConsentGate`, jadi consent diperiksa sebelum formulir tampil.
- **Isian:** nama (maks. `title_max_chars`), kategori (chip), tanggal mulai (bawaan hari tampilan ini), tenggat, waktu per hari (1 sampai 1440 menit), hari yang dilewati (tujuh chip Sen sampai Min, nomor ISO 1..7), catatan opsional (maks. `split_note_max_chars`). Validasi: tenggat wajib dan tidak sebelum "hari ini" (jam awal hari, RULE-P033) atau tanggal mulai; rentang dihitung dari mulai yang sudah dipotong ke hari ini (sama dengan server) maksimal `split_max_days`; tidak semua hari dalam rentang dilewati. Batas dari `GET /config` (`splitLimitsProvider`), cadangan bila gagal dibaca.
- **Galat (Architecture 11):** 422 -> pesan server di kolomnya (kunci `title`, `category_id`, `start_date`, `deadline`, `minutes_per_day`, `skip_weekdays`, `note`); 403 `consent_required` -> gerbang terbuka lagi; 429 `daily_limit` -> SCR-P17 tanpa "Coba lagi"; 429 `busy`, offline, timeout, 5xx, jawaban tak dikenal -> SCR-P17 dengan "Coba lagi", "Atur jadwal sendiri" (membuka formulir tugas berisi nama, kategori, tenggat), dan "Ubah isian". Tombol kembali sistem dari hasil atau galat kembali ke formulir. Pesan 429 memakai kalimat server; sisa kuota dan hitung mundur menyusul di P052. Tanpa percobaan ulang otomatis (RULE-P044).
- **Hasil (sementara):** daftar baca-saja per hari (tanggal, porsi, menit, judul, deskripsi), label "Saran AI" hanya bila `ai_text = true` (selain itu catatan bahwa judul sederhana), teks metode netral "Dibagi rata ke hari-hari yang tersedia." (RULE-P084), dan catatan bahwa Terapkan menyusul. Belum membuat tugas atau menulis ke Drift atau `outbox` (RULE-P081). Diganti pratinjau yang dapat diedit di TASK-P051 (bagian 6.24).
- **Keputusan (`[Assumption]`, ubah bila tidak cocok):** (1) Offline: tidak ada pemantau koneksi (TL-P26), jadi "butuh internet" muncul dari gerbang consent (gagal memuat) atau dari galat permintaan, bukan tombol yang dimatikan; isian tetap. (2) Isian hanya di memori selama layar terbuka (autoDispose); keluar layar membuang isian. (3) Validasi tenggat memakai jam perangkat dan jam awal hari lokal; server memakai WIB, jadi di zona yang lebih barat dari WIB server bisa lebih ketat dan menjawab 422 yang ditampilkan di kolomnya. (4) "Atur jadwal sendiri" menutup layar bila tugas jadi dibuat. (5) Waktu per hari tidak dibatasi dari `GET /config` (lihat 5.1). (6) Kartu ajakan di Beranda selalu tampil (tanpa tombol tutup) sampai ada keputusan UX lain. (7) `splitTimeout` 50 detik (OQ-P33).
- **Privasi:** tanpa log isi; hanya `ApiException` aman tampil (RULE-P040); hasil dan isian tidak ditulis ke penyimpanan apa pun (RULE-P031).

### 6.24 Bagi dengan AI: pratinjau yang dapat diedit (implementasi TASK-P051) `[Verified: analyze dan uji manual lolos, dikonfirmasi founder 2026-12-12]`

- **Berkas:** `features/planner/state/split_preview.dart` (`SplitPreview`, Dart murni), `ui/day_plan_card.dart` (`DayPlanCard`, CMP-P12), `ui/split_preview_view.dart` (`SplitPreviewView`, menggantikan `split_result_view.dart`); `SplitItem.copyWith`; `SplitState.preview` dan metode `stepPortion`, `moveDay`, `removeDay`, `evenOut`, `openDatesFor` di `SplitController`; `RbIcons.minus`; konstanta `splitTotalPercent` (100), `splitPortionMin` (1), `splitPortionStep` (5) di `AppConstants`. Tanpa paket baru, skema Drift, izin, atau perubahan backend.
- **Model:** `SplitPreview` adalah salinan jawaban server yang tidak dapat diubah dan terurut menurut tanggal; setiap suntingan menghasilkan salinan baru dan hanya hidup di memori (RULE-P031, RULE-P081). `SplitResult` tetap apa adanya (label "Saran AI", hari dilewati, sisa kuota).
- **Suntingan (FR-P014):** (1) porsi: stepper berlangkah 5 titik, dibatasi 1 sampai 100; (2) pindah hari: pemilih tanggal hanya menerima hari dari "hari ini" (atau tanggal mulai bila lebih akhir) sampai tenggat, bukan hari yang dilewati, dan belum dipakai hari lain; tanggal hari itu sendiri selalu boleh dipilih; daftar diurutkan ulang menurut tanggal; (3) hapus hari: hari terakhir tidak dapat dihapus; (4) "Ratakan porsi": 100 dibagi rata, sisa satu poin per hari mulai dari hari awal (sama dengan server).
- **Total 100%:** dihitung di klien (`isBalanced`, `difference`). Saat menyunting total tidak dipaksa; bila bukan 100 tampil ikon, teks "Total n%, kurang atau lebih m%." dan petunjuk bahwa total harus 100% sebelum diterapkan. Status memakai ikon dan teks, bukan warna merah (RULE-P052). Pemakaian di Terapkan (P052): tombol hanya aktif bila `isBalanced`.
- **Keputusan (`[Assumption]`, ubah bila tidak cocok):** judul dan deskripsi tidak dapat diedit (TL-P33); `minutes` tidak dihitung ulang saat porsi berubah (server memberi `minutes_per_day` yang sama untuk semua hari); hapus hari tanpa dialog dan tanpa urung; kontrol selalu tampil tanpa mode edit terpisah; hari dilewati tetap hanya berupa hitungan, bukan kartu "Hari istirahat" (Design CMP-P12).
- **Terapkan dan Batalkan:** lihat 6.25. Keluar dari pratinjau sebelum Terapkan membuang suntingan.
- **Privasi:** tanpa log isi; tidak ada data baru yang ditulis ke penyimpanan.

### 6.25 Bagi dengan AI: Terapkan dan Batalkan (implementasi TASK-P052) `[Verified: analyze, test, dan uji manual lolos, dikonfirmasi founder 2026-12-12]`

- **Berkas:** `features/planner/data/{plan_draft,applied_plan,plan_sync_mapper,plan_repository}.dart`, `state/plan_draft_builder.dart`, `ui/split_applied_view.dart` (SCR-P16), `shared/widgets/countdown_builder.dart`; diubah: `SplitController` (`apply`, `undo`), `SplitState` (`applying`, `applied`, `applyError`, `undoClosed`; `SplitFailure.retryAt`, `retryAfter`), `SplitPreviewView` (tombol Terapkan, sisa jatah), `SplitFailureView` (hitung mundur), `SplitScreen`, `SplitLabels.wait`. Konstanta `planMinutesPerDayMin/Max`. Tanpa paket baru, skema Drift (tanpa `build_runner`), izin, atau perubahan backend.
- **Terapkan (FR-P015, RULE-P034):** hanya bila total 100% (tombol mati selain itu). `PlanRepository.apply` menulis dalam **satu transaksi Drift** satu baris `plans` dan N baris `tasks` (`source=ai`, `plan_id`, `plan_part` 1..N menurut tanggal, `portion_percent`, `due_date` = hari bagian, tanpa jam, `estimate_minutes` = menit bagian, prioritas Sedang, status Belum, kategori dari formulir) beserta mutasi `outbox`: rencana lebih dulu, lalu tugas berurutan (induk sebelum anak). Gagal di mana pun membatalkan seluruh transaksi. `replan()` pengingat berjalan sendiri lewat pemicu `tasksProvider` (tanpa kode baru). Tanpa menunggu jaringan; sinkron berjalan lewat pemicu `outbox` yang ada.
- **Batalkan (RULE-P085):** tombol "Batalkan (n detik)" di SCR-P16 selama `AppConstants.undoWindow` (10 detik) sejak diterapkan; sisa waktu dihitung dari jam sistem (`CountdownBuilder`, RULE-P075). `PlanRepository.undo` dalam satu transaksi menandai hapus semua tugas hidup rencana itu (dan subtugasnya) lalu rencananya, dan mengantrekan mutasi `delete` (tugas dulu, rencana terakhir). Mutasi `delete` selalu diantrekan walau `upsert`-nya belum terkirim: server menganggap hapus pada baris yang belum ada berhasil (idempoten), dan urutan antrean menjaga hasil akhir; membuang `upsert` dari antrean berisiko meninggalkan baris yatim di server bila sedang dikirim. Berhasil: kembali ke pratinjau dengan suntingan utuh. Bila ada tugas yang statusnya sudah bukan Belum: tidak ada yang dihapus, pesan tampil, tombol hilang (mengikuti langkah 4 di 6.2). Pergi dari layar sebelum 10 detik berarti kesempatan batal hilang; tugas dihapus satu per satu seperti biasa (rencana ditandai hapus otomatis saat tugas terakhirnya dihapus).
- **Isi rencana dan tugas (`[Assumption]`, ubah bila tidak cocok):** (1) `start_date` = tanggal bagian paling awal, `end_date` = tenggat (atau bagian paling akhir bila lebih akhir): selalu di dalam rentang 31 hari yang diterima server. (2) **OQ-P34:** server menerima `minutes_per_day` rencana hanya 15..720 (`RelaxplanEntity::Plan`, Schema ENT-P02), padahal `POST /relaxplan/split` menerima 1..1440; nilai di baris rencana dipotong ke 15..720 supaya mutasi rencana (dan tugas yang menunjuknya) tidak ditolak, sedangkan estimasi tiap tugas memakai menit sebenarnya. (3) Judul tugas: teks AI apa adanya (prompt P018 menulis judul yang berdiri sendiri, dipotong ke `title_max_chars`); bila teks cadangan (`ai_text=false`), judul dibuat klien "<nama tugas>: Bagian n dari N" dengan nomor menurut urutan akhir pratinjau (judul server "Bagian n dari N" bisa usang setelah hari dihapus atau dipindah), dipotong ke batas. (4) Deskripsi dipotong 2000 karakter; kosong menjadi `null`. (5) "Lihat jadwal" (Design) menjadi "Lihat tugas" karena layar Jadwal baru ada di Fase 2; "Kembali ke Beranda" memakai `go('/')`.
- **Sisa kuota dan 429 (FR-P016):** `remaining_today` tampil di pratinjau dan di SCR-P16 ("Sisa jatah Bagi dengan AI hari ini: n kali."; 0 = "sudah habis, besok tersedia lagi"). Teks cadangan tidak mengurangi jatah (5.2). `busy`: pesan server tetap tampil dan "Coba lagi" mati dengan hitung mundur "Coba lagi dalam n detik" sampai `Retry-After` lewat; tidak ada percobaan ulang otomatis (RULE-P044). `daily_limit`: tanpa "Coba lagi"; tambahan "Jatahnya kembali sekitar n jam lagi." dari `Retry-After` (tanpa hitung mundur langsung).
- **Batas 200 pengingat (6.16):** satu rencana paling banyak 31 tugas bertanggal saja, masing-masing 2 pengingat bawaan (OQ-P24) = 62 pengingat, sekitar sepertiga kapasitas 200 dalam jendela 30 hari. Tidak ada perubahan perilaku; yang mendekati batas adalah pengguna yang menerapkan beberapa rencana berdekatan (pemotongan menurut waktu, 6.16). Tinjauan ini tidak diukur di perangkat.
- **Privasi:** tanpa log isi (RULE-P040); isi pratinjau tetap hanya di memori sampai Terapkan; hasil AI tidak pernah diterapkan otomatis (RULE-P081).

### 6.26 Skema lokal 4 dan sinkron Fase 2 (implementasi TASK-P071) `[Verified: build_runner, analyze, test, dan uji manual lolos, dikonfirmasi founder 2026-12-12]`

- **Berkas:** baru `core/db/tables/focus_sessions.dart` dan `features/focus/data/{focus_values,focus_session_draft,focus_session_repository,focus_session_sync_mapper}.dart`. Diubah: `core/db/{app_database,tables/tasks,tables/user_settings}.dart`, `core/sync/{outbox,pull_applier,sync_engine}.dart`, `core/config/app_constants.dart`, `features/tasks/data/{task_sync_mapper,task_repository}.dart`, `features/settings/data/{settings_changes,settings_repository,settings_sync_mapper}.dart`. Berkas terbangkit `app_database.g.dart` harus dibangkitkan ulang oleh founder dan di-commit (TASK-P005). Tanpa paket baru, izin, layar, atau perubahan backend.
- **Skema Drift 4 (RULE-P037):** `tasks` mendapat `start_time` dan `end_time`; `user_settings` mendapat empat kolom Pomodoro (bawaan 25, 5, 15, 4 dari `AppConstants`); tabel baru `focus_sessions` (Schema 3). Migrasi `from < 4`: enam `addColumn` dan satu `createTable`; data lama tidak disentuh, baris pengaturan lama mendapat bawaan tanpa mengubah `updated_at` (sama dengan server). Diuji dari skema 3 di `migration_v4_test`. Pengaturan tidur sudah ada sejak skema 1, jadi tidak ada kolom tidur baru.
- **`SyncEntity`:** kini punya `wireName` karena `focusSession` dikirim sebagai `focus_session`. `Outbox.enqueue`, `Outbox.keyOf`, `PullApplier`, dan `SyncEngine` memakai `wireName` dan `SyncEntity.fromWire` (menggantikan dua salinan `_entityFrom`). Entitas yang belum dikenal (mis. `note`, Fase 3) tetap dilewati.
- **Tarik:** `PullApplier` menerapkan `focus_session` (upsert dengan aturan cap waktu yang sama; tombstone menghapus baris), `start_time` dan `end_time` tugas (server mengirim `H:i`; kunci yang tidak ada dibaca kosong), dan empat kolom Pomodoro (kunci yang tidak ada tidak mengubah nilai lokal). Menghapus tugas, dari server maupun lokal, **tidak** menghapus sesi fokusnya (riwayat, sama dengan server): `task_id` sesi bisa menunjuk tugas yang sudah tidak ada, dan layar yang membaca sesi nanti harus menerimanya. Saat tugas kedaluwarsa dibuang server mengosongkan `task_id` sesi dan menaikkan `updated_at`; pull menerapkannya.
- **Kirim:** mutasi `task` selalu memuat `start_time` dan `end_time` berpasangan (server memakai nilai lama bila salah satu tidak dikirim); mutasi `settings` memuat empat kolom Pomodoro; `SyncEngine` mencakup `focus_session` saat memberi cap server. `TaskRepository.update` mengosongkan jam blok bila tenggat dikosongkan (server menolak jam tanpa tanggal, Schema ENT-P03); selain itu blok tidak disentuh. **Diubah di TASK-P072 (6.32):** formulir tugas kini mengisi blok, jadi `create` dan `update` menulis `start_time` dan `end_time` dari `TaskDraft` (selalu berpasangan; `update` tidak lagi mempertahankan blok lama bila draf tidak membawanya).
- **`FocusSessionRepository.record` (RULE-P034):** satu transaksi menulis baris `focus_sessions` dan mutasi `focus_session`. Sesi hanya dicatat setelah berakhir atau dihentikan, tidak saat berjalan (OQ-P36 b). `[Assumption]` nilai dirapikan agar tidak ditolak server karena hal yang wajar di perangkat: waktu diubah ke UTC; `ended_at` yang mendahului `started_at` (jam sistem diubah) disamakan dengan `started_at`; `planned_seconds` dibatasi 1..86400 dan `actual_seconds` 0..86400 (`AppConstants.fallbackFocusMaxSeconds`, OQ-P36 c); `kind` di luar `FocusKind` adalah kesalahan program (`ArgumentError`, tidak menulis apa pun). Tidak memuat judul atau isi tugas (RULE-P040). Belum dipanggil UI (timer: TASK-P075); provider, `delete`, dan pembacaan sengaja belum dibuat sampai ada layar yang memakainya.
- **Akun uji:** sebelum TASK-P071 klien melewati entitas `focus_session` dan kursor tetap maju, jadi sesi yang sempat dibuat lewat Postman pada akun yang sama baru muncul di klien setelah tarik penuh (keluar lalu masuk lagi, atau kursor kedaluwarsa). Tidak memengaruhi pengguna nyata karena belum ada sesi.
- **Privasi dan pengingat:** tanpa log isi (RULE-P040); `focus_sessions` hanya angka dan cap waktu; tidak ada pengingat baru, jadi batas 200 (6.16) tidak berubah.

### 6.27 Pomodoro: fokus, timer, dan notifikasi akhir (implementasi TASK-P075) `[Verified: analyze, test, dan uji manual lolos, dikonfirmasi founder 2026-12-12]`

- **Berkas:** baru `core/notifications/focus_alarm_platform.dart`; `features/focus/data/{active_focus,focus_active_store}.dart`, `features/focus/state/{focus_state,focus_providers,focus_controller}.dart`, `features/focus/ui/{focus_screen,focus_ready_view,focus_running_view,focus_summary_view,focus_timer_dial,focus_task_card,focus_task_picker,focus_labels}.dart`. Diubah: `local_notifications_platform`, `reminder_channel`, `reminder_payload`, `reminder_providers`, `reminder_navigation`, `auth_providers`, `app_routes`, `router_provider`, `app_texts`, `rb_icons`, `rb_size`, `app_constants`, `task_detail_screen`, `home_screen`. Tanpa paket baru, izin, perubahan skema Drift, atau perubahan backend.
- **Sumber kebenaran (RULE-P075, ADR-P07):** sesi berjalan disimpan sebagai `ActiveFocus` (`started_at` UTC, `planned_seconds`, `task_id` opsional) di `shared_preferences` (`focus_active`, `FocusActiveStore`). Sisa waktu = `planned - (jam sistem - started_at)`, dibatasi 0..rencana; jam sistem yang mundur melewati awal dianggap belum berjalan. `FocusController` (autoDispose) hanya turunan dari penyimpanan itu, jadi dibuang dan dibangun ulang tanpa kehilangan timer, juga setelah proses mati. `[Assumption]` ID tugas dan angka boleh di `shared_preferences` karena bukan data tugas (RULE-P031); judul tidak pernah disimpan di sana. Keluar akun dan 401 membuangnya (`reminderCancellerProvider`: `cancelAll` lalu `FocusActiveStore.clear`).
- **Keadaan:** `FocusIdle` (SCR-P27), `FocusRunning` (SCR-P28), `FocusSummary` (SCR-P30). `start({taskId})` membaca `pomodoro_focus_minutes` dari pengaturan, menyimpan sesi, lalu menjadwalkan notifikasi akhir. `stop()` dan `completeIfDue()` mencatat sesi lewat `FocusSessionRepository.record` (satu transaksi lokal + antrean, RULE-P034; 6.26), baru membuang sesi tersimpan dan membatalkan notifikasi (bila proses mati di antaranya, paling buruk satu catatan ganda, bukan sesi hilang). Waktu habis: `actual = planned`, `ended_at = started_at + planned`, `completed = true` (juga bila aplikasi baru dibuka lama sesudahnya); dihentikan lebih awal: `actual` = waktu berjalan, `completed = false`. `stop()` yang jatuh sesudah waktu habis dicatat sebagai selesai. Tugas yang sudah dihapus selama sesi tidak diikat ke catatan (server tidak menolaknya). Gagal mencatat: sesi tetap berjalan dan dapat dicoba lagi (Snack "Belum bisa menyimpan sesi"). Tidak ada tombol jeda (jeda adalah istirahat, TASK-P076); tidak memblokir progres: layar dapat ditutup kapan saja dan sesi tetap berjalan.
- **Notifikasi akhir (saluran `focus`, ADR-P13):** `FocusAlarmPlatform` (antarmuka terpisah dari `ReminderPlatform`) diimplementasi `LocalNotificationsPlatform`, satu instance dibagi dengan pengingat (`localNotificationsPlatformProvider`). Berbeda dari pengingat tenggat, waktunya instan mutlak berpresisi detik (`TZDateTime.from`), bukan waktu dinding yang dibulatkan ke menit. ID tetap `AppConstants.focusNotificationId` (satu sesi pada satu waktu); tidak dicatat di `scheduled_reminders`, jadi `replan()` tidak menyentuhnya dan batas 200 (6.16) tidak berubah. Mode tepat bila izin alarm tepat aktif, selain itu tidak tepat (ADR-P15). Saluran `focus` penting tinggi, dibuat saat inisialisasi plugin. Teks tetap ("Sesi fokus selesai"), payload `focus`; tanpa judul tugas (RULE-P045). Gagal menjadwalkan tidak menggagalkan sesi (timer tetap benar di dalam aplikasi). Notifikasi dibatalkan saat sesi dicatat. Ketuk notifikasi: `reminderNavigationProvider` menahan tujuan sampai sesi masuk dan terverifikasi, lalu `go('/')` dan `push('/focus')` (`pendingFocusTargetProvider`, `reminderFocusOpenerProvider`); layar langsung mencatat sesi yang sudah habis.
- **UI:** rute `/focus` (`?task=<id>` mengikat tugas), tab Fokus di navigasi bawah sejak TASK-P072 (6.32, OQ-P40; sebelumnya imersif tanpa bar), tombol tutup di bar atas tetap ada. Siap mulai: "Satu sesi, n menit", kartu tugas (pilih, ganti, lepas; pemilih sheet berisi tugas belum selesai), tombol "Mulai fokus". Berjalan: `FocusTimerDial` (cincin + `mm:ss`, `CountdownBuilder` yang menghitung dari jam; pembaca layar hanya mendapat sisa menit), teks "Pelan-pelan saja, kamu sedang melangkah.", "Hentikan sesi". Ringkasan: ikon centang pastel mint, ucapan hangat (selesai atau dihentikan, tanpa rasa bersalah), lama fokus, "Selesai" dan "Mulai sesi lagi". Pintu masuk: tombol "Mulai fokus" di Detail tugas (tugas terikat) dan tab Fokus (tanpa tugas; ikon timer di bar atas Beranda dihapus di TASK-P072); tombol putar kecil di `TaskCard` (CMP-P03) belum dibangun (6.32).
- **Belum dikerjakan (task lain):** istirahat dan kartu pengingat jeda (TASK-P076, SCR-P29), pengaturan durasi Pomodoro di layar Pengaturan (OQ-P37), notifikasi akhir istirahat, dan siklus 4 sesi.
- **Verifikasi:** di sandbox hanya `dart format`. Harus diuji founder: `analyze`, `test`, dan uji perangkat (timer, notifikasi tepat waktu saat layar mati dan aplikasi dimatikan paksa, ketuk notifikasi, keluar akun saat sesi berjalan).

### 6.28 Istirahat, siklus, dan pengaturan Fokus dan jeda (implementasi TASK-P076) `[Verified: analyze, test, dan uji manual lolos, dikonfirmasi founder 2026-12-13]`

- **Berkas:** baru `features/focus/ui/{break_reminder_card,focus_break_view}.dart`, `features/settings/state/pomodoro_values.dart`, `features/settings/ui/pomodoro_sheet.dart`. Diubah: `focus/data/active_focus`, `focus/state/{focus_state,focus_controller}`, `focus/ui/{focus_screen,focus_summary_view}`, `settings/state/{settings_actions,settings_choices}`, `settings/ui/settings_screen`, `app_constants`, `app_texts`, `rb_icons`. Tanpa paket, izin, skema Drift, atau perubahan backend.
- **Model:** `ActiveFocus` kini membawa `kind` (`focus`, `short_break`, `long_break`), `cycle` (urutan sesi fokus dalam siklus; istirahat membawa urutan fokus yang mendahuluinya), dan `cycles` (nilai `pomodoro_cycles` saat sesi dimulai). Bentuk simpan `v:1` menambah tiga kunci; sesi tersimpan dari TASK-P075 (tanpa kunci itu) dibaca sebagai fokus urutan 1; `kind` tak dikenal membuat sesi dibuang (dianggap rusak). `FocusResult` membawa jenis, urutan, dan siklus; `nextCycle` = 1 setelah sesi terakhir siklus, selain itu urutan + 1; `breakKind` = panjang setelah sesi terakhir, selain itu singkat.
- **Alur (`FocusController`):** `start` (fokus 1) -> ringkasan -> `startBreak` (singkat atau panjang menurut urutan; lama dari `pomodoro_short_break_minutes` atau `pomodoro_long_break_minutes`) -> `continueFocus` (fokus urutan berikutnya, tugas terbawa). "Mulai sesi lagi" di ringkasan fokus memanggil `continueFocus` langsung (melewati istirahat). `continueFocus` saat istirahat masih berjalan mencatat istirahat menurut waktu yang sudah berjalan (`completed = false`) lalu memulai fokus. Istirahat yang waktunya habis dicatat otomatis seperti fokus (`completed = true`, `ended_at` = akhir rencana) dan menampilkan ringkasan "Istirahat selesai". Tidak ada yang dipaksa: istirahat tidak menghalangi, dan layar dapat ditutup kapan saja (sesi tetap berjalan dan dipulihkan dari penyimpanan).
- **Perpanjang 5 menit:** `extendBreak` menambah `AppConstants.breakExtendSeconds` (300) pada `planned_seconds`, menulis ulang sesi tersimpan, dan menjadwalkan ulang notifikasi (ID sama, jadi menggantikan). Ditolak bila yang berjalan adalah fokus atau istirahat sudah habis (layar mencatatnya).
- **Pencatatan:** istirahat dicatat sebagai `focus_session` ber-`kind` `short_break` atau `long_break` dengan `task_id` kosong (istirahat bukan kerja pada tugas; ID tugas hanya dibawa lokal ke fokus berikutnya). Aturan pencatatan lain sama dengan 6.26 dan 6.27.
- **Notifikasi:** jalur yang sama dengan 6.27 (saluran `focus`, payload `focus`); teks istirahat tetap: "Istirahat selesai" / "Siap lanjut kapan pun kamu mau." Ketuk membuka `/focus`, tempat layar mencatat istirahat yang sudah habis.
- **UI (SCR-P29):** `FocusBreakView` berlatar `softMint`, judul bar "Istirahat singkat" atau "Istirahat panjang", cincin timer yang sama (`FocusTimerDial`), "Waktunya jeda sebentar", tiga `BreakReminderCard` (CMP-P22; minum air putih, regangkan badan, istirahatkan mata; hanya penanda tampilan di memori layar, tanpa menyimpan apa pun), "Kamu bebas melanjutkan kapan saja.", `LifestyleNote` (RULE-P046), "Lanjut fokus", dan "Perpanjang 5 menit". Ringkasan fokus kini: "Mulai istirahat" (utama), "Mulai sesi lagi", dan "Selesai". Ringkasan istirahat: "Lanjut fokus", "Selesai", dan `LifestyleNote`. Kartu memakai ulang `TaskCheckbox` (kotak centang bulat 24dp, area 48dp).
- **Pengaturan (OQ-P37, FR-P023 dapat diatur):** baris "Fokus dan jeda" di kelompok Pengingat membuka `PomodoroSheet` (empat baris dengan tombol kurang dan tambah: fokus 5..90 langkah 5, istirahat singkat 1..30 langkah 1, istirahat panjang 5..60 langkah 5, sesi per siklus 2..8 langkah 1; batas sama dengan validasi server) dan `LifestyleNote`. "Simpan" memanggil `SettingsActions.setPomodoro`, yang menolak nilai di luar batas lalu menulis lewat `SettingsRepository.update` (satu mutasi `settings`, sudah memuat empat kolom sejak 6.26). Menutup sheet tanpa Simpan tidak mengubah apa pun. Perubahan berlaku mulai sesi berikutnya; sesi yang sedang berjalan memakai nilai saat dimulai.
- **Belum dikerjakan:** tombol putar di `TaskCard` (lihat 6.32); navigasi bawah dibangun di TASK-P072 (6.32); pengingat tidur dibangun di TASK-P077 (6.29).
- **Verifikasi:** di sandbox hanya `dart format`. Harus diuji founder: `analyze`, `test`, dan uji perangkat (istirahat singkat dan panjang, perpanjang, notifikasi akhir istirahat saat layar mati, ketuk notifikasi, ubah dan simpan pengaturan lalu mulai sesi, sinkron ke server).

### 6.29 Pengingat tidur dan pengaturan tidur (implementasi TASK-P077) `[Verified: analyze, test, dan uji manual lolos, dikonfirmasi founder 2026-12-13]`

- **Berkas:** baru `core/notifications/sleep_reminder_planner.dart` (`SleepPlan`, `SleepReminderPlanner`), `core/time/sleep_clock.dart`, `features/settings/ui/{sleep_settings_screen,sleep_timing_card,sleep_saver}.dart`, `features/reminders/ui/sleep_setup_card.dart`, `shared/widgets/stepper_row.dart` (diekstrak dari `PomodoroSheet`). Diubah: `reminder_channel`, `reminder_payload`, `planned_reminder` (`taskId` nullable), `reminder_plan_input` (`sleep`), `reminder_planner`, `reminder_scheduler`, `local_notifications_platform`, `reminder_providers`, `settings_actions`, `settings_choices`, `settings_screen`, `reminder_setup_screen`, `app_routes`, `router_provider`, `app_constants`, `app_texts`, `rb_icons`. Tanpa paket, izin, skema Drift, atau perubahan backend (kolom tidur sudah ada di Drift sejak skema 1 dan di server sejak TASK-P010).
- **Pengingat (FR-P025):** `SleepReminderPlanner.build` (murni) membuat per hari paling banyak dua pengingat: pada jam tidur (`sleep:bedtime:<tanggal>`, saluran `sleep`) dan pada titik tengah tidur = jam tidur + `target ~/ 2` menit (`sleep:mid:<tanggal>`, saluran `sleep_affirmation`); `<tanggal>` adalah tanggal jam tidurnya, sehingga pesan 01.00 berkunci pada hari sebelumnya. Hari kemarin ikut dihitung supaya pesan tengah tidur setelah tengah malam tidak terlewat. Dua saklar (`sleep_reminder_enabled`, `midsleep_affirmation_enabled`) bekerja terpisah. Teks: "Yuk istirahat, biar kualitas tidur terjaga." dan "Kamu sudah melakukan yang terbaik hari ini. Kamu berharga." (bank teks Design); judul "Waktunya istirahat" dan "Untukmu" adalah usulan asisten, dapat disunting. Tanpa judul atau isi tugas; payload `sleep` (hanya penanda, RULE-P045); mengetuknya hanya membuka aplikasi (tidak ada layar tujuan).
- **Saluran (RULE-P071):** `sleep` (penting bawaan: berbunyi lembut, tanpa heads-up) `[Assumption]` dan `sleep_affirmation` (`Importance.low`, `playSound` dan `enableVibration` mati, `showBadge` mati; rincian notifikasi juga `silent`). Dibuat saat inisialisasi plugin; tingkat penting saluran tidak bisa dinaikkan setelah dibuat. Visibilitas layar kunci mengikuti "sembunyikan judul" seperti pengingat lain.
- **Batas 200 (OQ-AP5, ditinjau):** jendela tidur sendiri `AppConstants.sleepReminderWindowDays` = 14 hari (paling banyak 28 alarm; per jendela 30 hari akan 60). `ReminderPlanner.build(sleep:)` menghitung jatah tidur lebih dulu, lalu tugas mengisi `maxReminders - jumlah tidur` (tetap terurut waktu). Kapasitas tugas turun paling banyak 28 (dari 200 menjadi 172) saat kedua pengingat menyala. Konsekuensi: pengguna yang tidak membuka aplikasi lebih dari 14 hari berhenti menerima pengingat tidur sampai aplikasi dibuka lagi (sama dengan batas tugas di 6.16, RULE-P032). Tanpa `sleep` hasilnya identik dengan sebelumnya (tes regresi).
- **Pemicu:** `reminderSchedulerProvider.loadInput` menambahkan `SleepPlan` dari pengaturan; `ReminderTriggers` sudah mendengarkan `settingsProvider`, jadi mengubah jam, target, atau saklar memanggil `replan()` (RULE-P072). Keluar akun membatalkan semuanya lewat `cancelAll` yang ada.
- **UI:** `SleepSettingsScreen` (SCR-P31, rute `/settings/sleep`, dari baris "Tidur dan istirahat" di kelompok Pengingat SCR-P18): judul "Tidur cukup itu bagian dari rencana", `SleepTimingCard` (pil jam tidur dengan `showTimePicker` dan stepper target 4..12 jam per setengah jam), dua `SettingsTile` bersaklar (pesan tengah tidur menampilkan jamnya, mis. "sekitar pukul 01.00"), dan `LifestyleNote` (RULE-P046). `SleepSetupCard` memakai `SleepTimingCard` yang sama di Penyiapan (SCR-P07) di antara kartu izin dan panduan baterai; kartu tidak tampil bila pengaturan belum terbaca sehingga izin tidak terhalang (**diganti di 6.36**: `SleepSetupCard` dihapus, Penyiapan memakai baris jam tidur sesuai mockup O5 tanpa stepper). Perubahan tersimpan langsung lewat `SettingsActions` (`setBedtime`, `setSleepTargetMinutes`, `setSleepReminderEnabled`, `setMidsleepAffirmationEnabled`; nilai di luar bentuk `HH:mm` atau 240..720 menit ditolak) dan tidak ditulis bila nilainya sama. Layar sepenuhnya lokal.
- **Belum dikerjakan di sini:** statistik tidur (Fase 3). Saklar dan dialog bentrok jam tidur dikerjakan di TASK-P078 (6.35).
- **Verifikasi:** sandbox menjalankan `dart format` dan tes murni (`SleepClock`, `SleepReminderPlanner`, `ReminderPlanner`, `ReminderScheduler`, helper, dan uji skala: 77 lulus dengan shim `flutter_test`). Harus diuji founder: `analyze`, `test` penuh, dan uji perangkat (pengingat tidur dan pesan tanpa suara berbunyi tepat waktu, pesan tengah tidur tanpa suara dan getar, ubah jam lalu jadwal bergeser, matikan saklar, hidup ulang HP, sinkron pengaturan).

### 6.30 Kotak Notifikasi (implementasi TASK-P079) `[Verified: analyze, test, dan uji manual lolos, dikonfirmasi founder 2026-12-13]`

- **Berkas:** baru `core/db/tables/inbox_notifications.dart`, `core/notifications/reminder_inbox.dart` (`ReminderInbox`, `InboxEntryDraft`, `PendingSnooze`, `InboxStamp`), `features/inbox/data/{inbox_item,inbox_repository,snooze_option}.dart`, `features/inbox/state/{inbox_providers,inbox_actions}.dart`, `features/inbox/ui/{inbox_screen,notification_row,snooze_sheet,inbox_bell_button,inbox_labels}.dart`. Diubah: `app_database` (skema 5), `reminder_scheduler`, `reminder_channel` (`fromId`), `reminder_providers`, `app_routes` dan `router_provider` (`/notifications`), `home_screen` (lonceng), `app_constants`, `app_texts`. Tanpa paket, izin, atau perubahan backend.
- **Pengisian riwayat:** aplikasi tidak punya kait saat notifikasi berbunyi dan tidak boleh punya proses latar belakang (RULE-P032). Karena itu `ReminderScheduler` mencatat baris `inbox_notifications` **saat pengingat dijadwalkan** (ID `<reminder_key>@<fired_at>`, `fired_at` = waktu tembak), dan layar hanya menampilkan baris yang `fired_at`-nya sudah lewat (`InboxItem.visible`). Pengingat yang dibatalkan sebelum berbunyi (tugas selesai, dihapus, atau jadwal bergeser) dibuang dari tabel; yang sudah berbunyi tetap sebagai riwayat. Waktu tembak ikut di ID agar menggeser tenggat tidak menimpa riwayat. Urutan di `_runOnce`: `discardPending`, `record`, `store.apply`, `purge`, lalu pemeliharaan penundaan; catat ke inbox lebih dulu daripada ke `scheduled_reminders` supaya kegagalan di tengah pulih sendiri pada putaran berikutnya. Galat inbox tidak pernah menghentikan penjadwalan.
- **Batasan:** baris berarti "jadwal sudah tiba", bukan bukti notifikasi tampil (izin ditolak, alarm tidak tepat dapat tertunda, hentikan paksa). Pengingat yang berbunyi sebelum TASK-P079 terpasang tidak punya riwayat. Notifikasi akhir sesi Fokus (`FocusAlarmPlatform`) tidak dimasukkan; hanya `deadline`, `sleep`, `sleep_affirmation`.
- **Retensi:** `AppConstants.inboxRetentionDays` = 30; `purge` dipanggil tiap `replan()` dan saat layar dibuka; baris yang masih ditunda ke masa depan tidak dibuang. `clearAllData` mengosongkan tabel (keluar akun dan 401).
- **Tunda (FR-P027) `[Assumption]`:** tiga pilihan `SnoozeOption` (10 menit, 1 jam, besok pukul 09.00 = `reminderDateOnlyHour`). `InboxActions.snooze` menjadwalkan alarm sistem lebih dulu (ID `ReminderHash.notificationId('snooze:<id>')`, saluran asal, isi sama, judul netral bila "sembunyikan judul" menyala), baru menulis `snoozed_until` dan menandai belum dibaca; gagal berarti baris tidak berubah. Penjadwal memelihara penundaan: pada putaran penuh (hidup pertama, ganti zona waktu, `force`) alarm penundaan dijadwalkan ulang, dan penundaan untuk tugas yang selesai, dihapus, atau tak lagi bertenggat dibatalkan dan `snoozed_until`-nya dikosongkan. Tabrakan ID penundaan dengan ID pengingat (hash 31 bit) diabaikan.
- **Hapus:** `InboxActions.delete` membatalkan alarm penundaan bila ada, lalu menghapus baris; "Batalkan" di Snack memanggil `restore` (baris kembali apa adanya, penundaan yang masih berlaku dijadwalkan lagi).
- **Status baca:** ketuk baris menandai dibaca lalu membuka Detail tugas (pengingat tidur tidak punya tujuan); "Tandai semua dibaca" menandai yang sudah waktunya. Lencana lonceng (`inboxUnreadCountProvider`) menghitung yang sudah waktunya, belum dibaca, dan tidak sedang ditunda. `inboxItemsProvider` menghitung ulang tiap menit (`ref.invalidateSelf` lewat `Timer`) agar pengingat yang baru tiba muncul tanpa perubahan data.
- **UI:** `InboxScreen` (SCR-P33, `/notifications`) dari lonceng `InboxBellButton` di bar atas Beranda (lencana `primary`, bukan merah). Memuat, kosong, galat, dan sukses ada; tanpa status offline (sepenuhnya lokal). Karena pengingat tidur ikut tampil, layar memuat `LifestyleNote` bila ada (RULE-P046). Aksi Tunda dan Hapus berupa tombol di tiap baris, bukan geser (selisih dari CMP-P23, lihat Design).
- **Verifikasi:** sandbox menjalankan `dart format` dan tes murni dengan shim `flutter_test`: `InboxStamp`, `PendingSnooze`, `InboxItem`, `SnoozeOption`, dan `ReminderScheduler` dengan inbox palsu (33 lulus), ditambah regresi `reminder_scheduler_test`, `reminder_planner_test`, `sleep_reminder_planner_test` (43 lulus). Harus diuji founder: `build_runner`, `analyze`, `test` penuh (termasuk tes Drift dan widget baru), migrasi dari skema 4, dan uji perangkat.

### 6.31 Pencarian tugas (implementasi TASK-P080) `[Verified: dikonfirmasi founder 2026-12-13]`

- **Berkas:** baru `features/search/data/task_search.dart`, `features/search/state/search_providers.dart`, `features/search/ui/{search_screen,search_result_list,search_button}.dart`. Diubah: `app_routes` dan `router_provider` (`/search`), `home_screen`, `tasks_screen`, `input_field` (opsi `autofocus`), `rb_icons`, `app_texts`, `app_constants`. Tanpa paket, izin, skema Drift, atau perubahan backend.
- **Pencocokan (`TaskSearch.filter`, fungsi murni) `[Assumption, OQ-P39]`:** judul, deskripsi, dan nama subtugas; tanpa membedakan huruf besar dan kecil; boleh sebagian kata. Kueri dipecah per spasi dan **semua** kata harus ada (boleh di isian berbeda). Kategori, tanggal, dan prioritas tidak dicari. Kueri kosong tidak menampilkan apa pun.
- **Data:** `searchResultsProvider(query)` (autoDispose) menyaring aliran `tasksProvider` dan `allSubtasksProvider`, jadi hasil mengikuti perubahan lokal dan sinkron. Penyaringan di memori tanpa debounce; belum diukur pada ribuan tugas di perangkat. Kueri tidak disimpan, tidak dicatat di log, dan tidak dikirim ke mana pun (RULE-P031, P040).
- **UI (SCR-P34):** rute `/search` dari tombol kaca pembesar di Beranda (sebaris dengan `SyncStatusChip`) dan di bar atas Tugas (pencarian tetap ke semua tugas walau layar Tugas sedang terfilter kategori). Isian fokus otomatis, maks. `searchQueryMaxChars` (120), dengan tombol hapus. Hasil memakai `TaskCard` (centang, buka Detail, geser jadwal), urutan `TaskListModel`; grup Selesai tidak dilipat. Status: ajakan mengetik, kosong ("Tidak ada yang cocok"), galat; tanpa spinner dan tanpa status offline (sepenuhnya lokal).
- **Belum:** catatan dan nama lampiran (FR-P027, Fase 3).

### 6.32 Navigasi bawah dan blok waktu di formulir tugas (implementasi TASK-P072) `[Verified: uji manual dan tes lolos, dikonfirmasi founder 2026-12-13; hasil per butir tidak dirinci]`

- **Berkas:** baru `features/shell/state/nav_tab.dart`, `features/shell/ui/main_shell.dart`, `features/notes/ui/notes_screen.dart`, `shared/widgets/{app_bottom_nav_bar,app_nav_item}.dart`. Diubah: `core/router/{app_routes,router_provider}`, `rb_icons`, `rb_size`, `rb_shadow`, `app_texts`, `home_screen`, `tasks_screen`, `task_form_sheet`, `task_draft`, `task_repository`, `task_form_validation`. Tanpa paket, izin, skema Drift, atau perubahan backend.
- **Struktur rute:** `routerProvider` membungkus empat rute tab dalam satu `ShellRoute` yang membangun `MainShell`: `/` (Beranda), `/tasks` (Jadwal), `/focus` (Fokus), `/notes` (Catatan). Semua rute lain (Detail tugas `/tasks/:id`, Pengaturan, Pencarian, Bagi dengan AI, Notifikasi, layar akun, dan seterusnya) tetap di luar `ShellRoute`, jadi dibuka di atas kerangka dan **menutup bar**. `MainShell(location, child)` menandai tab aktif lewat `NavTab.fromPath(state.uri.path)` (kueri diabaikan; jalur di luar tab tidak menandai apa pun). Memilih tab memakai `go` (tumpukan diganti, mis. kembali dari `/tasks?category=x` ke Jadwal bersih); mendorong rute tab dari layar tab lain (`push('/tasks?category=...')` dari Beranda) menaruhnya di atas Beranda dengan bar tetap tampil dan Jadwal ditandai aktif `[Assumption: perilaku go_router belum dicoba di perangkat]`. `resizeToAvoidBottomInset: false` di kerangka: tiap layar mengatur sendiri papan ketik, dan bar tidak ikut naik.
- **Notifikasi dan jalur lain tidak berubah:** `reminderTaskOpenerProvider` dan `reminderFocusOpenerProvider` tetap `go('/')` lalu `push(...)`; Detail tugas membuka Fokus lewat `push('/focus?task=<id>')`, yang kini menampilkan kerangka (dengan tab Fokus aktif) di atas Detail; tombol tutup Fokus (`canPop` ? `pop` : `go('/')`) tetap benar di kedua kasus. `authRedirect` tidak berubah (`/notes` ikut aturan rute lain: tamu diarahkan ke Masuk).
- **Tombol "+":** `onAdd` memanggil `openTaskForm(context)` (sheet modal di navigator akar, jadi menutup bar). `FloatingActionButton` dihapus dari Beranda dan layar Tugas, dan ikon timer dihapus dari bar atas Beranda (Fokus kini tab). Layar Tugas tidak menampilkan panah kembali bila tidak ada layar di bawahnya (`Navigator.canPop`), sehingga sebagai tab Jadwal tidak ada tombol mati; saat dibuka dari Beranda panah tetap ada.
- **`AppBottomNavBar` (CMP-P06):** empat `AppNavItem` plus tombol bulat `RbSize.navAddButton` (52dp, `primary`) di tengah; latar `card`, bayangan `RbShadow.navBar`; item aktif berlabel tebal `primary` dengan pil tint `brandSoft` 30% di belakang ikon, tidak aktif `textSecondary`; `Semantics(button, selected, label)` per item dan tombol; label dibungkus `FittedBox(scaleDown)` agar utuh pada teks 200%; target sentuh >= 48dp. Ikon (`RbIcons.nav*`): `house`, `calendar`, `timer`, `notebookPen` `[Unverified: nama ikon belum dikompilasi terhadap lucide_icons_flutter 3.1.25]`.
- **Jadwal dan Catatan sementara `[Assumption, OQ-P40]`:** tab Jadwal membuka `TasksScreen` (judul tetap "Tugas") sampai TASK-P073 (kini diganti Jadwal minggu, 6.33); tab Catatan menampilkan `NotesScreen` (keadaan kosong "Segera hadir", tanpa data) sampai Fase 3. Rilis menunggu semua fitur (OQ-P28), jadi pengguna tidak akan melihat keadaan sementara ini.
- **Blok waktu di formulir (FR-P021):** bila tanggal tenggat terisi, `TaskFormSheet` menampilkan bagian "Blok waktu (opsional)" dengan dua `DateTimePill` ("Jam mulai", "Jam selesai"; pemilih jam sistem) dan tombol "Hapus blok waktu" bila ada isi. Menghapus tenggat ikut mengosongkan blok (dan jam tenggat). Validasi klien (`TaskFormValidator`, galat ikon + teks di bawah pil, mengikuti aturan server OQ-P36a): jam selesai butuh jam mulai, dan harus **lebih besar** dari jam mulai pada hari yang sama (tidak melewati tengah malam, tidak sama). Jam mulai tanpa jam selesai diperbolehkan (server menerimanya). Mengubah salah satu jam menghapus galat blok yang tampil.
- **Penulisan:** `TaskDraft` mendapat `startTime` dan `endTime`. `TaskRepository.create` dan `update` menulis keduanya lewat `_blockStart` (kosong bila tanggal kosong) dan `_blockEnd` (kosong bila jam mulai kosong), satu transaksi dengan baris `outbox` seperti biasa (RULE-P034); mutasi `task` sudah selalu memuat keduanya (6.26). Tugas hasil "Bagi dengan AI" tidak membawa blok (tetap kosong). Pengingat (`ReminderPlanner`) belum memakai blok; deteksi bentrok adalah TASK-P074.
- **Belum dikerjakan:** timeline Jadwal (TASK-P073, P074); tombol putar kecil di `TaskCard` (CMP-P03, ke Fokus dengan tugas terikat) tidak termasuk cakupan TASK-P072 di Task Board (OQ-P40e); tampilan blok di `TaskCard` dan Detail tugas.
- **Verifikasi:** di sandbox hanya `dart format` (Dart 3.14.3) dan pemeriksaan murni validator blok serta `NavTab` (12 butir). **Belum:** `pub get`, `analyze`, `test` (widget: `app_bottom_nav_bar_test`, `main_shell_test`, `notes_screen_test`, `tasks_screen_test`; Drift: `task_repository_test`; murni: `nav_tab_test`, `task_form_validation_test`), `flutter build apk --debug`, dan uji perangkat (pindah tab, "+", bar tertutup di layar lain, tombol kembali sistem, notifikasi membuka Detail dan Fokus, TalkBack, teks 200%, simpan blok waktu lalu cek sinkron ke server).

### 6.33 Jadwal minggu dan pilih tampilan (implementasi TASK-P073) `[Verified: analyze, test, dan uji manual lolos, dikonfirmasi founder 2026-12-13; hasil per butir tidak dirinci]`

- **Berkas:** baru `features/schedule/state/{schedule_view,day_agenda,week_model,schedule_providers}.dart`, `features/schedule/ui/{schedule_screen,week_screen,day_agenda_view,timeline_block_row,view_picker_sheet,view_picker_button,schedule_labels}.dart`, `shared/widgets/week_strip.dart`. Diubah: `core/time/floating_time` (`addDays`, `weekStart`), `core/router/{app_routes,router_provider}`, `rb_icons`, `rb_size`, `app_texts`, `tasks_screen` (parameter `extraActions`), `task_meta_chips` (chip "Dari AI"), `home_screen`, `split_screen`. Tanpa paket, izin, skema Drift, atau perubahan backend (repo web tidak disentuh).
- **Rute dan tampilan:** `/tasks` tetap rute tab Jadwal. `ScheduleScreen(view, categoryId)` memilih isi: parameter kueri `view` (`week` bawaan, `list`; nilai asing jatuh ke `week`) lewat `ScheduleView.fromQuery`; bila `category` ada, selalu `TasksScreen` kategori itu tanpa pemilih tampilan (perilaku lama ubin kategori). Tampilan hidup di URL, bukan di provider: `showViewPicker` memakai `context.replace(AppRoutes.tasksPath(view: ...))` sehingga layar di bawahnya (Beranda) tetap. Pilihan terakhir tidak diingat antar kunjungan (TL-P38). "Lihat semua" di Beranda dan "Lihat tugas" setelah Terapkan AI kini membuka `?view=list` supaya perilakunya tetap daftar tugas seperti sebelumnya.
- **SCR-P26 (pilih tampilan):** `AppBottomSheet` berisi dua pilihan (Minggu, Daftar tugas) dengan ikon, keterangan, dan centang pada yang aktif; Bulan menyusul di TASK-P074. Dibuka dari `ViewPickerButton` di bar atas.
- **SCR-P24 (minggu):** `WeekScreen` (`ConsumerStatefulWidget`) menyimpan hanya hari yang dipilih pengguna (`_picked`, null = ikut "hari ini" menurut `DayClock.displayDate`, RULE-P033). `weekDataProvider(selected)` (family dengan kunci `DateTime` pukul 00.00) membangun `WeekData.from(tasks, selected)`: tujuh `WeekDay` Senin sampai Minggu (`FloatingTime.weekStart`/`addDays`, semua logika tanggal di `core/time`), jumlah tugas per tanggal (semua status), dan `DayAgenda` hari terpilih. Header: panah minggu sebelumnya dan berikutnya (geser tujuh hari dari hari terpilih) dan rentang ("7 - 13 Des 2026"). `WeekStrip` (CMP-P19) di bawahnya, lalu judul hari ("Senin, 7 Desember") dengan tombol "Hari ini" bila hari terpilih bukan hari ini, lalu `DayAgendaView`.
- **Agenda hari (`DayAgenda.from`, murni):** tugas dengan `due_date` = tanggal itu. **Blok** = jam mulai sah (`start_time`); jam selesai dipakai bila sah dan setelah jam mulai, selain itu dibuang (blok satu jam). Diurutkan jam mulai, lalu jam selesai (tanpa jam selesai paling akhir), lalu judul. Sisanya (termasuk yang hanya punya `due_time`) masuk "Tanpa jam tertentu" dengan urutan `TaskListModel` (belum selesai, lalu selesai). Hari kosong: `EmptyState` dengan "Tambah tugas" yang membuka formulir dengan tanggal terisi (`TaskDraft(title: '', dueDate)`; karena `prefill` ada, tombol "Bagi dengan AI" di formulir itu tidak tampil, sama seperti formulir dari Bagi dengan AI).
- **Timeline:** `TimelineBlockRow` = kolom kiri jam mulai (`RbSize.timelineTimeColumn`, `FittedBox` agar utuh pada teks 200%, dikecualikan dari semantik) dan kartu berlatar pastel kategori dengan `TaskCheckbox` (menyelesaikan lewat `toggleTaskDone`, Snack "Batalkan" seperti biasa), judul (dicoret bila selesai), dan chip rentang jam, kategori, "Dari AI" (`source == 'ai'`, FR-P021), Dikerjakan, dan Selesai (ikon + teks, RULE-P052). Ketuk membuka Detail tugas. `[Assumption]` Daftar berurutan (bukan kisi jam berposisi): bentrok belum ditandai dan blok yang tumpang tindih tampil berurutan; kisi jam dan penanda "Bentrok" adalah TASK-P074 (TL-P39).
- **`WeekStrip`:** `shared/widgets`, data murni `WeekStripDay`; hari ini `softLavender` + tebal, terpilih `primary` + `onPrimary`, titik penanda `brandSoft` sebanyak jumlah tugas (maks. 3; pastel kategori semuanya lavender saat ini, jadi titik tidak dibedakan per kategori), label pembaca layar "Senin, 7 Desember, 3 tugas". Sel selebar `Expanded` dengan jarak sisi `xs`, jadi >= 48dp pada layar >= 360dp `[Assumption: layar lebih sempit belum diperiksa]`.
- **"Dari AI":** `TaskMetaChips` menampilkan chip "Dari AI" untuk `source == 'ai'`, jadi muncul juga di Beranda, Tugas, Pencarian, dan "Tanpa jam tertentu" (CMP-P02 varian "Dari AI").
- **Belum dikerjakan:** tombol putar kecil di `TaskCard` (OQ-P40e), geser horizontal antar minggu, mengingat tampilan terakhir (bulan dan bentrok: 6.34).
- **Verifikasi:** di sandbox: `dart format` (Dart 3.14.3) pada semua berkas yang disentuh dan 21 tes murni (`schedule_view`, `day_agenda`, `week_model`, `floating_time`) dengan shim `flutter_test` dan stub Drift. **Belum:** `pub get`, `analyze`, `test` (widget: `week_strip_test`, `week_screen_test`, `task_card_test`; murni berbahasa tanggal: `schedule_labels_test`), `flutter build`, dan uji perangkat.

### 6.34 Jadwal bulan dan deteksi bentrok (implementasi TASK-P074) `[Verified: analyze, test, dan uji manual lolos, dikonfirmasi founder 2026-12-13; hasil per butir tidak dirinci]`

- **Berkas:** baru `features/schedule/state/{block_conflicts,month_model}.dart`, `features/schedule/ui/{month_screen,period_navigator,day_title_row,schedule_app_bar}.dart`, `shared/widgets/month_grid.dart`. Diubah: `core/config/app_constants` (`defaultBlockMinutes`), `core/router/app_routes` (`viewMonth`), `core/theme/{rb_icons,rb_size}` (`viewMonth`, `monthMarker`), `core/texts/app_texts`, `features/schedule/state/{day_agenda,schedule_view,schedule_providers}`, `features/schedule/ui/{schedule_screen,week_screen,day_agenda_view,timeline_block_row,view_picker_sheet,schedule_labels}`. Tanpa paket, izin, skema Drift, atau perubahan backend (repo web tidak disentuh).
- **Deteksi bentrok (FR-P022), `BlockConflicts.detect`:** fungsi murni atas daftar `BlockSpan(id, start, end)` (menit sejak 00.00); mengembalikan ID blok yang beririsan dengan sekurangnya satu blok lain. Dua blok bertumpuk bila `a.start < b.end` dan `b.start < a.end`; blok yang hanya bersentuhan (selesai tepat saat blok lain mulai) tidak bentrok. `DayAgenda.from` memberi `conflictIds` (`hasConflict`, `isConflict(task)`): blok tanpa jam selesai sah dihitung `AppConstants.defaultBlockMinutes` (60 menit, `TimeBlock.endMinutes`); tugas selesai tidak dihitung; tugas tanpa jam mulai tidak pernah bentrok; hanya blok pada tanggal yang sama dibandingkan. Semua `[Assumption, OQ-P42]`.
- **Penanda:** `TimelineBlockRow(conflict, onReschedule)` menampilkan chip "Bentrok" (`AppChip`, ikon jam, teks `warning`, bukan merah; RULE-P052) dan tautan teks "Atur ulang" yang membuka formulir ubah tugas itu (`openTaskForm(task:)`). Blok tetap tampil berurutan (belum berdampingan; TL-P39). Berlaku di Jadwal minggu dan bulan lewat `DayAgendaView`.
- **Jadwal bulan (SCR-P25):** `ScheduleView.month` (`?view=month`, nilai asing tetap jatuh ke minggu) dipilih `ScheduleScreen` ke `MonthScreen` (`ConsumerStatefulWidget`, hanya menyimpan hari pilihan pengguna, null = ikut "hari ini" menurut `DayClock`, RULE-P033). `monthDataProvider(selected)` membangun `MonthData.from`: kisi Senin sampai Minggu untuk bulan yang memuat hari terpilih (4 sampai 6 baris), tiap `MonthDay` berisi `inMonth`, jumlah tugas semua status, dan `hasConflict` (dari `DayAgenda.from` per tanggal; sel pengisi bulan lain tidak dihitung), ditambah `DayAgenda` hari terpilih. Semua logika tanggal lewat `core/time` (`FloatingTime.weekStart`, `addDays`).
- **Tata letak:** satu `ListView`: `PeriodNavigator` (panah bulan, judul "Desember 2026"), `MonthGrid` (CMP-P28), `DayTitleRow` (judul hari dan "Hari ini"), lalu `DayAgendaView(embedded: true)` yang tidak menggulir sendiri. Pindah bulan memilih tanggal 1 bulan itu, atau "hari ini" bila bulan itu bulan hari ini `[Assumption, OQ-P42]`. `PeriodNavigator`, `DayTitleRow`, dan `buildScheduleAppBar` diekstrak dari `WeekScreen` dan dipakai bersama (kunci `week_previous`, `week_next`, `week_today` tidak berubah; Bulan memakai `month_previous`, `month_next`, `month_today`).
- **`MonthGrid` (`shared/widgets`):** data murni `MonthGridDay` (null = sel pengisi, kosong dan tidak bisa diketuk); gaya sel sama dengan `WeekStrip` (hari ini `softLavender` + tebal, terpilih `primary`, titik penanda `brandSoft` maks. 3), ditambah ikon jam `warning` bila `hasConflict`. Label pembaca layar "Senin, 7 Desember, 2 tugas, ada bentrok"; target sentuh >= 48dp; nama hari dikecualikan dari semantik. Kunci sel `month_day_<minggu>_<hari>`.
- **SCR-P26:** sheet kini berisi tiga pilihan (Minggu, Bulan, Daftar tugas); ikon `RbIcons.viewMonth` = `LucideIcons.calendarDays`.
- **Belum dikerjakan:** (1) bentrok di pratinjau Bagi dengan AI (SCR-P15): pratinjau Fase 1 hanya punya porsi dan menit per hari tanpa jam mulai, dan arti "bentrok" di sana tidak didefinisikan PRD, Design, atau Architecture (OQ-P42e); (2) penanda blok yang melewati jam tidur (bagian kedua FR-P022): dikerjakan di TASK-P078 (6.35); (3) timeline kisi jam dan blok berdampingan (TL-P39); (4) geser horizontal antar bulan (TL-P40).
- **Verifikasi:** di sandbox: `dart format` (Dart 3.14.3) pada semua berkas yang disentuh; 35 tes murni lulus dengan shim `flutter_test` dan stub Drift (`block_conflicts_test`, `day_agenda_test`, `month_model_test`, `schedule_view_test`, `week_model_test`). **Founder (2026-12-13):** `analyze`, `test`, dan uji manual lolos; `month_screen_test` diperbaiki dengan `ensureVisible`, `pumpAndSettle`, lalu `tap` (tanpa perubahan di `lib/`).

### 6.35 Dialog bentrok jam tidur (implementasi TASK-P078) `[Verified: analyze, test, dan uji manual lolos, dikonfirmasi founder 2026-12-14; hasil per butir tidak dirinci; aturan di OQ-P43 tetap [Assumption]]`

- **Berkas:** baru `core/time/sleep_window.dart` (`SleepWindow`), `features/sleep/data/sleep_prompt_store.dart`, `features/sleep/state/{sleep_conflict,sleep_providers}.dart`, `features/sleep/ui/sleep_conflict_dialog.dart`. Diubah: `core/config/app_constants` (`prefSleepPrompted`, `sleepPromptedMax`, `noonMinutes`), `core/texts/app_texts`, `features/auth/state/auth_providers`, `features/tasks/state/task_actions` (`createReturningId`), `features/tasks/ui/task_form_sheet`, `features/schedule/state/{day_agenda,week_model,month_model,schedule_providers}`, `features/schedule/ui/{day_agenda_view,timeline_block_row}`, `features/settings/state/settings_actions` (`setSleepConflictHintEnabled`), `features/settings/ui/sleep_settings_screen`. Tanpa paket, izin, skema Drift, atau perubahan backend (kolom `sleep_conflict_hint_enabled` sudah ada sejak skema 1 dan di server sejak TASK-P010).
- **Jendela tidur (`SleepWindow`, murni):** dari jam tidur sampai jam tidur + target (target dibatasi satu hari). Pada satu hari kalender menjadi satu atau dua potongan `[mulai, selesai)` dalam menit sejak 00.00 (21.00 + 8 jam: 21.00-24.00 dan 00.00-05.00). `overlaps(start, end)` benar bila blok beririsan; yang hanya bersentuhan dengan batas tidak dihitung. `wakeMinutes` = jam bangun. Memiliki `==` agar `sleepWindowProvider` tidak membangun ulang Jadwal bila pengaturan lain berubah.
- **Pemeriksaan (`SleepConflictCheck`, murni):** `passesBedtime` dan `find` memakai rentang blok yang sama dengan deteksi bentrok: jam selesai tidak sah atau tidak setelah jam mulai dianggap kosong, lalu blok berlangsung `defaultBlockMinutes` (OQ-P42a). `find` mengembalikan `SleepConflict` (null bila tidak melewati jam tidur). **Geser ke pagi** = mulai pada jam bangun, tanggal sama, lama sama `[Assumption, OQ-P43]`; tanggal tidak berubah agar tenggat tidak terlewat. Bila hasil geser masih beririsan dengan jendela tidur atau melewati 23.59, `canShift` false dan pilihan geser tidak ditawarkan. `blockChanged` membandingkan tanggal, jam mulai, dan jam selesai formulir dengan yang tersimpan.
- **Kapan dialog tampil (`TaskFormSheet._resolveSleepConflict`, saat \"Simpan\" setelah validasi):** hanya bila ada jam mulai (dan tanggal), status formulir bukan Selesai, pengaturan terbaca dan `sleep_conflict_hint_enabled` menyala, jam tidur sah, blok baru atau berubah (`blockChanged`), blok melewati jendela, dan tugas belum pernah ditanya. Pengaturan dipantau sejak formulir dibuka (`ref.listenManual` di `initState`) dan dibaca saat Simpan tanpa menunggu, agar simpan tidak pernah tertahan. Paling banyak sekali per sesi formulir (`_sleepAsked`, ditandai sebelum dialog tampil agar ketukan ganda tidak membukanya dua kali).
- **Pilihan (SCR-P32):** *Geser ke pagi* mengisi jam mulai dan selesai formulir lalu menyimpan; *Pindah ke slot lain* kembali ke formulir tanpa menyimpan; *Tetap di jam ini* menyimpan apa adanya. Menutup dialog tanpa memilih (ketuk luar atau tombol kembali) diperlakukan seperti *Pindah*: tidak ada yang tersimpan. Tidak memblokir: pengguna selalu bisa memilih Tetap.
- **\"Sekali per tugas\":** `SleepPromptStore` (`shared_preferences`, kunci `sleep_prompted_ids`, daftar ID tugas saja, RULE-P031; maksimum 500, yang paling lama dibuang) ditulis setelah tugas tersimpan bila dialog sempat tampil. Tugas baru memakai `TaskActions.createReturningId` hanya bila dialog tampil (jalur biasa tetap `create`). Gagal menulis penanda tidak menggagalkan simpan. Bersifat lokal per perangkat (perangkat lain bisa bertanya sekali lagi); dibuang saat keluar akun lewat `reminderCancellerProvider`.
- **Penanda di Jadwal (FR-P022 bagian kedua):** `DayAgenda.from(..., sleep:)` mengisi `pastBedtimeIds` (tugas selesai tidak dihitung); `weekDataProvider` dan `monthDataProvider` memberi `sleepWindowProvider` dari pengaturan. `TimelineBlockRow(pastBedtime)` menampilkan chip \"Lewat jam tidur\" (ikon bulan, teks `warning`, bukan merah) dan tautan \"Atur ulang\". Sel kisi bulan tetap hanya menandai bentrok antarblok. Penanda tidak bergantung pada saklar saran (saklar hanya mengatur dialog).
- **Pengaturan:** kelompok \"Saran\" di SCR-P31 berisi saklar \"Saran saat melewati jam tidur\" (`sleep_conflict_hint_switch`), disimpan lewat `SettingsActions.setSleepConflictHintEnabled` dan ikut sinkron.
- **Perubahan kecil lain:** `prefill` formulir tugas kini boleh membawa `startTime` dan `endTime` (belum ada pemanggil produksi yang mengisinya).
- **Belum dikerjakan:** dialog saat blok melewati jam tidur diubah lewat jalur selain formulir (mis. hasil AI, tidak ada jam); mencari slot kosong otomatis (TL-P41); penanda sinkron lintas perangkat (TL-P41).
- **Verifikasi:** sandbox menjalankan `dart format` (Dart 3.14.3) dan 24 tes murni dengan shim `flutter_test` (`sleep_window_test` 10, `sleep_conflict_test` 14). **Harus diuji founder:** `analyze`, `test` penuh (tes widget dan Drift baru: `sleep_conflict_dialog_test`, `task_form_sleep_test`, `sleep_prompt_store_test`, tambahan di `day_agenda`, `week_model`, `month_model`, `task_actions`, `settings_actions`, `sleep_settings_screen`), dan uji perangkat.

### 6.36 Selaras mockup: Onboarding dan Penyiapan (implementasi TASK-P083, kelompok O) `[Verified: tampilan dikonfirmasi founder 2026-12-14; hasil per butir tidak dirinci]`

- **Berkas:** baru `shared/widgets/brand_mark.dart` (`BrandMark`), `features/onboarding/ui/{onboarding_panel,onboarding_tasks_illustration,onboarding_split_illustration,onboarding_focus_illustration,onboarding_rest_illustration}.dart`, `features/reminders/ui/{setup_row,setup_bedtime_pill}.dart`, `features/settings/ui/bedtime_picker.dart`. Diubah: `onboarding_screen.dart`, `onboarding_slides.dart` (data murni: `OnboardingSlideKind` menggantikan ikon), `reminder_setup_screen.dart`, `sleep_timing_card.dart` (memakai `BedtimePicker`), token `RbSize`, `RbIcons`, `AppTexts`. Dihapus: `sleep_setup_card.dart`.
- **Onboarding:** `OnboardingPanel(kind)` memetakan jenis slide ke satu token pastel (`softLavender`, `softSky`, `softMint`, `softPeach`; tiga terakhir masih alias lavender, OQ-DP1) dan ke satu ilustrasi. Isi panel dibungkus `FittedBox(scaleDown)` pada lebar panel sehingga tidak meluap pada layar rendah atau teks 200%; seluruh panel `ExcludeSemantics` dan memakai `TextScaler.noScaling` (dekoratif; tanpa ini baris tugas meluap pada teks 200%, terlihat di uji founder); `BrandMark` di baris atas dibungkus `FittedBox(scaleDown)`. Ilustrasi memakai komponen yang ada (`SurfaceCard`, `AppChip`) dan `SplitLabels.shortDays`; teks contoh di `AppTexts.onboardingDemo*`, bukan data pengguna. Perilaku (Lewati, Lanjut, Buat akun, Saya sudah punya akun, tandai selesai, router) tidak berubah (OQ-P45).
- **Penyiapan:** izin notifikasi kini `Switch` (`notif_switch`) dalam `SetupRow` yang digabung `MergeSemantics`. Aturan: saklar meminta izin hanya bila belum pernah diminta dan belum aktif; selain itu membuka pengaturan sistem (`openNotificationSettings`). `notifDenied` (belum aktif dan sudah pernah diminta) menampilkan `notifCardDenied` dan tombol `notif_open_settings`. Izin alarm tepat waktu dan panduan baterai tetap `PermissionStatusCard` dan `BatteryGuideCard` di bawah kartu (OQ-P46). Baris jam tidur membaca `settingsProvider` di layar (bukan di widget baris, RULE-P022), memakai `BedtimePicker.pick` lalu `SleepSaver.saveBedtime`; bila pengaturan belum terbaca baris dan catatannya tidak tampil. Tata letak: `CustomScrollView` dengan `SliverFillRemaining(hasScrollBody: false)` agar tombol menempel di dasar layar bila isi pendek.
- **Tanpa perubahan:** skema Drift, sinkron, backend, izin manifest, paket (Architecture 12 tidak berubah).
- **Belum diuji:** `analyze`, `test`, tampilan di perangkat (termasuk skala teks 200% dan TalkBack), nama ikon `LucideIcons.calendarCheck`, tombol "Batal" pemilih jam di tes.

### 6.37 Selaras mockup: Beranda (implementasi TASK-P083, kelompok B) `[Verified: tampilan dikonfirmasi founder 2026-12-14; hasil per butir tidak dirinci]`

- **Berkas:** baru `features/home/ui/{home_header_button,home_avatar,done_section}.dart` (`HomeHeaderButton`, `HomeAvatar`, `DoneSection`). Diubah: `home_screen.dart`, `progress_card.dart`, `ai_hint_card.dart`, `in_progress_carousel.dart`, `category_tile.dart`, `tasks/ui/{task_card,task_meta_chips,task_overdue_row}.dart`, token `RbSize` (`circleButton`, `categoryTileIconCircle`, `categoryTileWidth` 148 menjadi 120), `RbIcons.play`, `AppTexts` (`homeStatusTab`, `homeDoneSection`, `percentLabel`, `focusStartFor`).
- **Bar atas:** ikon kilau (`home_ai_button`, membuka `AppRoutes.split`), `InboxBellButton`, dan `HomeAvatar` (kunci `settings_button` dipertahankan; membuka `AppRoutes.settings`). Ikon gerigi dihapus. `HomeHeaderButton` memberi lingkaran 40dp dan area sentuh 48dp; label tooltip menjadi label pembaca layar. Huruf awal avatar dari `userDisplayNameProvider` (`HomeAvatar.initialOf`), ikon akun bila nama kosong. Perilaku ketiganya adalah `[Assumption]` (OQ-P47).
- **Kartu:** `ProgressCard` menaruh cincin di kanan. `AiHintCard` satu baris (ikon di lingkaran putih 60%, teks, tombol); bila skala teks sistem > 1,3 tombol turun ke bawah teks. `InProgressCarousel`: baris atas chip kategori dan tombol putar (`in_progress_play`, membuka `AppRoutes.focusPath(taskId:)`), lalu judul, lalu bilah progres subtugas dengan persentase (hanya bila tugas punya subtugas). `CategoryTile`: baris atas ikon dan "n Tugas" (`Wrap`, turun pada teks besar), nama di bawah; judul "Kategori" tidak terlihat, tetapi daftar dibungkus `Semantics(label: Kategori)`.
- **Daftar hari ini:** ikon daftar (`home_see_all`, tooltip "Lihat semua") menggantikan tombol teks; label tab memuat jumlah dari `TodayModel` (`homeStatusTab`); `DoneSection` (`done_section_toggle`) tampil di bawah tab Belum dan Dikerjakan bila `model.done` tidak kosong, tertutup bawaannya (status `_doneExpanded` di `HomeScreen`, tidak disimpan). Logika `TodayModel` tidak berubah.
- **Kartu tugas:** parameter `todayContext` (bawaan `false`, hanya Beranda yang mengaktifkan) membuat tenggat hari ini tampil "Hari ini" atau jamnya saja, dan penanda terlambat tampil "Terlambat n hari" tanpa tanggal dengan tautan bergaris bawah. Layar Tugas dan Detail tidak berubah. Warna chip prioritas berlaku di semua pemakai `TaskMetaChips`: Tinggi `softPeach`, Sedang `softLavender`, Rendah `surfaceAlt` (teks dan ikon tetap membawa maknanya, RULE-P052).
- **Tidak dibangun:** chip lampiran pada kartu tugas (fitur lampiran Fase 3). Tombol cari, `SyncStatusChip`, `OfflineBanner`, dan `ReminderHintCard` tidak ada di mockup tetapi dipertahankan (OQ-P48).
- **Tanpa perubahan:** skema Drift, sinkron, backend, izin manifest, paket (Architecture 12 tidak berubah).
- **Belum diuji:** `analyze`, `test`, tampilan di perangkat (skala teks 200%, TalkBack, lebar 360dp), nama ikon `LucideIcons.play`.

### 6.38 Selaras mockup: Beranda kosong dan Tambah tugas (implementasi TASK-P083, kelompok T) `[Verified: dikonfirmasi founder 2026-12-14; hasil uji manual per butir tidak dirinci]`

- **Berkas:** baru `features/home/ui/home_empty_view.dart` (`HomeEmptyView`). Diubah: `home_screen.dart`, `home_labels.dart`, `tasks/ui/{task_form_sheet,task_labels,task_meta_chips}.dart`, `tasks/data/{task_draft,task_repository}.dart`, `shared/widgets/date_time_pill.dart`, token `RbSize` (`homeEmptyPanelHeight` 144, `homeEmptyIconCircle` 56), `RbIcons.bookOpen`, `AppTexts`.
- **Beranda kosong:** `blank = model.listIsEmpty`. Saat kosong: `ProgressCard` tampil walau tidak ada tenggat hari ini (0/0, cincin 0%, kalimat `homeAffirmationCalm` dari `HomeLabels.affirmation(total: 0)`); `AiHintCard`, judul "Tugas hari ini", dan tab status disembunyikan; `HomeEmptyView` menampilkan panel `softMint` radius 24 (dekoratif, `ExcludeSemantics`) dengan ikon buku di lingkaran putih, judul, kalimat, `FilledButton` "Tambah tugas" (`home_empty_add_button`, membuka formulir) dan `OutlinedButton` "Bagi dengan AI" (`home_empty_ai_button`, membuka `AppRoutes.split`). Ubin kategori tetap tampil bila ada tugas di kategori mana pun (`categoryTaskCountsProvider`), sehingga tugas tanpa tenggat tetap punya pintu; hanya hilang bila belum ada tugas sama sekali. Chip sinkron, tombol cari, banner offline, kartu pengingat, dan "Sedang dikerjakan" tidak berubah (OQ-P48, OQ-P49).
- **Formulir tugas:** urutan sheet: nama, kategori (kategori lalu "Tanpa kategori"), prioritas (chip berlatar lewat `TaskMetaChips.priorityBackground`, satu pemetaan dengan kartu tugas), dua `DateTimePill` sama lebar tanpa panah (`stretch`, `showChevron: false`; tanggal lewat `TaskLabels.formDate`: "Jumat, 4 Des", dengan tahun bila bukan tahun `clockProvider`), "Hapus tenggat", "+ Tambah subtugas" (hanya tambah), baris lipat `_MoreToggle` "Detail lainnya" (`task_more_toggle`), Status (hanya ubah), tombol "Bagi dengan AI" dengan keterangan `formSplitHint` (hanya tambah tanpa `prefill`), lalu "Simpan tugas" (dan "Hapus tugas" saat ubah). "Detail lainnya" berisi Blok waktu (hanya bila tanggal ada), Estimasi, dan Deskripsi; `_moreOpen` awal benar bila tugas punya deskripsi, estimasi, atau blok jam (juga dari `prefill`), selain itu terlipat. Kunci widget lama (`task_estimate_field`, `task_start_time_pill`, dan seterusnya) tidak berubah; hanya terlihat bila bagian terbuka.
- **Subtugas di formulir tambah (OQ-P51):** `_subtasks` (daftar nama sementara), `_addingSubtask`, isian `task_subtask_field`, tombol `task_subtask_add_button`; validasi memakai `SubtaskValidator` dan batas `AppConstants.fallbackSubtasksMax`. Saat Simpan, isian yang belum ditambahkan ikut dimasukkan bila sah. `TaskDraft.subtasks` (bawaan kosong) dikirim lewat `TaskActions.create` dan `createReturningId` tanpa perubahan antarmuka; `TaskRepository.create` menulis tugas, lalu tiap subtugas (urutan 0, 1, ...), dan satu baris antrean per entitas (induk lebih dulu) dalam **satu transaksi** (RULE-P034, P035); nama kosong dilewati. `update` mengabaikan `subtasks`.
- **Tidak dibangun:** "+ Lampirkan file" (lampiran Fase 3) dan keterangan placeholder ilustrasi.
- **Tanpa perubahan:** skema Drift, sinkron (entitas `subtask` sudah ada), backend, izin manifest, paket (Architecture 12 tidak berubah).
- **Belum diuji:** `analyze`, `test`, tampilan di perangkat (skala teks 200%, TalkBack, lebar 360dp, papan ketik naik saat mengisi subtugas), nama ikon `LucideIcons.bookOpen`, `Semantics.expanded` pada `_MoreToggle`.

## 7. Autentikasi (Sanctum Personal Access Token)

| Hal | Keputusan |
|---|---|
| Jenis | Token pribadi Sanctum, stateless, tanpa cookie `[Verified: RelaxMate]` |
| Penerbitan | API-M001 dan API-M002 lewat `IssueMobileToken`; **nama token menurut `X-App-Id`**: `mobile-relaxplan-android` untuk Relaxplan, `mobile-android` untuk RelaxMate; kemampuan `['relaxplan']` dan `['relaxmate']` `[Assumption]` (ADR-P02) |
| Akibat | Login baru mencabut token lama **bernama sama** (ADR-M10); karena nama berbeda, masuk di Relaxplan tidak mengeluarkan pengguna dari RelaxMate dan sebaliknya |
| Rute bersama | Rute akun (`/me`, `/consent`, `/crisis-contacts`, `DELETE /account`, `/config`) menerima token dengan kemampuan mana pun; rute `/relaxmate/*` hanya `relaxmate`; rute `/relaxplan/*` hanya `relaxplan` |
| Masa berlaku | 60 hari, sama dengan RelaxMate `[Assumption]` |
| Pencabutan | Logout, hapus akun, atau akun dinonaktifkan admin (`api.active`) |
| Penyimpanan klien | `flutter_secure_storage`; dihapus saat logout, 401, atau hapus akun |
| Batas | Seperti RelaxMate; tambahan limiter `relaxplan-sync` (30/menit per pengguna) dan `relaxplan-split` (3/menit per pengguna plus kuota harian) |
| Log | Dilarang mencatat token, judul tugas, atau isi catatan (RULE-P040) |

---

## 8. Penyimpanan di Perangkat dan Privasi

| Data | Lokasi | Catatan |
|---|---|---|
| Token Sanctum | `flutter_secure_storage` | Dihapus saat logout, 401, hapus akun |
| Tugas, subtugas, kategori, rencana, pengaturan, sesi fokus, catatan | Basis data Drift di penyimpanan privat aplikasi | Data pribadi; tanpa cadangan; enkripsi: OQ-P4 |
| Antrean mutasi, status sinkron (kursor), pengingat terjadwal, riwayat notifikasi | Basis data Drift | Riwayat notifikasi 30 hari, tidak disinkron |
| Pratinjau pembagian AI (belum diterapkan) | Memori | Hilang bila layar ditutup; tidak ditulis ke disk |
| Kontak bantuan | `shared_preferences` + aset fallback | Tidak sensitif |
| Penanda ringan (sambutan sudah dilihat, saklar pengingat per perangkat, tampilan terakhir) | `shared_preferences` | Tidak sensitif |
| Lampiran (Fase 3) | Server (penyimpanan privat); salinan sementara di cache aplikasi saat dibuka | Cache dihapus saat keluar akun |

Perlindungan lain: `android:allowBackup="false"`; `usesCleartextTraffic` hanya di debug; tanpa lapisan privasi di daftar aplikasi terbaru pada Fase 1 (diputuskan founder 2026-12-10, OQ-P29: tangkapan layar tetap diizinkan; ditinjau ulang saat data tidur dan catatan ada, TL-P29); tanpa SDK analitik atau crash pihak ketiga; tanpa `AccessibilityService`; tanpa izin mikrofon, kamera, lokasi, atau kontak. `tool/privacy_audit.mjs` (diadaptasi dari RelaxMate) memeriksa hal-hal ini secara statis sebelum rilis (TASK-P060, rinci di 6.21).

---

## 9. Perubahan di Backend

| Perubahan | Rincian |
|---|---|
| Migration | Tabel Relaxplan (Schema ENT-P01 s.d. ENT-P10), satu berkas per fitur pada task fiturnya (RULE-031 web); `personal_access_tokens` sudah ada |
| Controller | `app/Http/Controllers/Api/V1/Relaxplan/*` tipis; validasi lewat FormRequest; keluaran lewat API Resource; kebijakan kepemilikan lewat relasi pemilik (RULE-033 web), tanpa `find($id)` polos |
| Action dan Service baru | `ApplySyncMutations` (idempoten, per entitas), `PullSyncChanges`, `TaskSplitPlanner` (porsi deterministik), `TaskSplitTextWriter` (memanggil `ChatCompletionClient`), `SeedDefaultCategories` (dipanggil sekali pada pull pertama, idempoten) |
| `IssueMobileToken` | Membaca `X-App-Id` dan memilih nama dan kemampuan token (ADR-P02); nilai tak dikenal ditolak 422. Diimplementasikan di TASK-P011 `[Verified: uji Postman founder, 2026-12-06]`: config `relaxboss.mobile.apps` (`relaxmate`: `mobile-android` dan `['relaxmate']`; `relaxplan`: `mobile-relaxplan-android` dan `['relaxplan']`) dan `default_app = relaxmate`; middleware `mobile.app` membaca `X-App-Id` (tanpa header = `relaxmate`, tak dikenal = 422 `validation_failed` sebelum akun dibuat); alias `ability` (Sanctum `CheckForAnyAbility`) memeriksa kemampuan: `/me`, `/consent`, `/crisis-contacts`, `DELETE /account`, `logout`, `resend-verification` menerima kedua kemampuan, `/relaxmate/*`, `/mood-*`, dan `/account/training-consent` hanya `relaxmate` (OQ-P13). Token RelaxMate yang sudah beredar tetap berlaku. Perubahan ini menyentuh kode bersama dengan RelaxMate, jadi login dan token RelaxMate yang sudah beredar wajib diuji ulang (koleksi Postman yang ada) |
| Versi minimum | `ConfigController` memilih `min_app_version` menurut `X-App-Id` (TASK-P017, OQ-P23) `[Unverified: teruji di sandbox, belum oleh founder]`: `relaxplan` memakai `RELAXPLAN_MIN_APP_VERSION`; `relaxmate`, tanpa header, atau ID tak dikenal memakai `MOBILE_MIN_APP_VERSION` (keduanya bawaan `0.0.0`). Tidak pernah 422 |
| Middleware | Pemeriksaan kemampuan token per kelompok rute (bagian 7); `relaxplan.consent` dipakai di API-P003 (TASK-P022; `ai.consent` tetap milik RelaxMate) |
| Konfigurasi | `config/relaxboss.php` blok `relaxplan`: batas (bagian 5), kuota `split_per_day` (10 permintaan per pengguna per hari; satuannya permintaan pembagian, bukan pesan chat), env `GROQ_KEYS_TODO` untuk kunci Groq Relaxplan, retensi tombstone (90 hari), batas mutasi per permintaan; env untuk nilai yang berbeda per lingkungan |
| Rate limit | Limiter `relaxplan-sync` dan `relaxplan-split`; kuota harian di Action (RULE-044 web) |
| Pembersihan | Perintah artisan `relaxplan:prune-tombstones` (TASK-P016; `PruneSyncData`): membuang baris `deleted_at` lebih dari `relaxplan.sync.tombstone_days` (90) dan catatan `relaxplan_mutations` lebih dari `relaxplan.sync.mutation_days` (30); anak dulu (subtugas, tugas, rencana, kategori). Penjaga: subtugas hidup di bawah tugas kedaluwarsa ditandai hapus dan tugasnya ditunda dibuang; tugas hidup yang menunjuk rencana atau kategori yang dibuang dikosongkan rujukannya dan `updated_at`-nya naik (ikut pull). Terjadwal harian 03:30 WIB di `routes/console.php` (cron web sudah berjalan), atau manual. Akibat bagi klien: kursor lebih tua dari 90 hari tetap dijawab 410 atau 422 (OQ-P19); mutasi yang diulang setelah 30 hari tidak dikenali sebagai duplikat |
| Hapus akun | `DeleteUserAccount` (API-M017): seluruh baris `relaxplan_*` hilang lewat cascade FK `user_id` pada `DELETE users`; tanpa kode khusus Relaxplan di Action, jadi tabel Relaxplan baru MUST ber-FK `ON DELETE CASCADE`. Berkas lampiran (Fase 3) belum ada; task yang menambahnya MUST menghapus berkasnya di Action itu `[Assumption]` |
| Admin | Tidak ada tampilan isi tugas, catatan, atau data tidur; tidak ada kolom perangkat (RULE-042 web) |
| Dokumen web | Doc Sync: Architecture web (route API, tabel baru, limiter), Schema web, `progress.md` web |

---

## 10. Konfigurasi dan Build

| Hal | Ketentuan |
|---|---|
| Flavor | `dev` (API lokal, `10.0.2.2` pada emulator, cleartext hanya di debug, suffix ID `.dev`, nama "Relaxplan Dev") dan `prod` (HTTPS saja; `AppConfig` menolak URL non-HTTPS) |
| URL API | Lewat `--dart-define=API_BASE_URL=...` (hanya host; `/api/v1` ditambah `AppConfig`), bukan di kode |
| Application ID | `id.my.relaxboss.relaxplan` (`.dev` untuk flavor dev) `[Assumption]`; paket Dart `relaxplan` |
| Izin manifest | `INTERNET`, `POST_NOTIFICATIONS` (Android 13+), `RECEIVE_BOOT_COMPLETED`, `VIBRATE`, `SCHEDULE_EXACT_ALARM` (opsional bagi pengguna, ADR-P15). `USE_EXACT_ALARM` **tidak dipakai** (Play membatasinya untuk aplikasi alarm, timer, dan kalender). Tanpa izin lain pada Fase 1. Tinjauan izin per izin: 6.21 |
| Menjalankan | `flutter run --flavor dev -t lib/main_dev.dart --dart-define=API_BASE_URL=http://10.0.2.2:8000`; server tiruan: `node tool/mock_api.mjs <mode>` |
| Kode terbangkit | Drift memakai `build_runner`; berkas `*.g.dart` tidak di-commit atau di-commit menurut keputusan TASK-P005 (keputusan TASK-P005: **di-commit**, agar build tidak butuh langkah tambahan; dikecualikan dari analisis lewat `analysis_options.yaml`) |
| Penandatanganan | Keystore dan `key.properties` di luar repo dan di `.gitignore` (RULE-P013); salinan keystore disimpan terpisah |
| Rilis | `flutter build appbundle` lokal, R8 aktif, Play App Signing; internal testing, closed testing, produksi |
| Audit privasi | `node tool/privacy_audit.mjs [--release] [--merged FILE] [--api-base-url URL]` (statis, tanpa dependensi; 6.21) |
| Preflight mobile | Alat `tool/privacy_audit.mjs --release` memeriksa sebagian butirnya; sisanya manual. Daftar periksa sebelum rilis: flavor `prod`, `debuggable=false`, tanpa cleartext, `allowBackup=false`, versi consent cocok dengan server, tanpa akun atau endpoint `dev`, kontak bantuan fallback bukan dummy, pengingat diuji di >= 2 perangkat nyata |
| Analisis statis | `analysis_options.yaml` sama dengan RelaxMate (RULE-P020) |
| Android (TASK-P040) | AGP `9.1.1`, `compileSdk` minimal 37 (butuh paket SDK `android-37`), desugaring `desugar_jdk_libs:2.1.4`, `multiDexEnabled`; ikon notifikasi `ic_stat_reminder` |

---

## 11. Error Handling dan Offline

| Kondisi | Perilaku klien |
|---|---|
| Tanpa internet | Semua fitur inti tetap jalan; `OfflineBanner` di Beranda setelah putaran sinkron gagal menjangkau server dan `SyncStatusChip` "Offline" (6.19); antrean menunggu; Bagi dengan AI: gerbang consent gagal memuat ("Coba lagi") atau permintaan gagal dengan "Bagi dengan AI butuh internet."; tombol tidak dimatikan karena belum ada pemantau koneksi (6.23, TL-P26) |
| 401 | Hapus token hanya bila permintaan membawa token; arahkan ke Masuk; tidak menampilkan galat teknis |
| 403 `consent_required` | Tampilkan consent versi terbaru (ConsentGate) |
| 410 `cursor_expired` | Dorong antrean, tarik penuh, ganti data lokal |
| 413 `payload_too_large` | Bagi antrean menjadi paket lebih kecil |
| 422 `validation_failed` pada mutasi | Tandai mutasi `failed`; pulihkan baris dari server pada pull; pesan ramah satu kali |
| 429 `daily_limit` / `busy` | `daily_limit`: jatah hari ini habis, tawarkan "Atur jadwal sendiri" dan tampilkan kapan jatah kembali (6.25); `busy`: tunggu `Retry-After` detik dengan hitung mundur pada "Coba lagi". Pesan ramah dengan sisa kuota atau tunggu sebentar; tanpa percobaan ulang otomatis (RULE-P044) |
| 503 atau timeout 20 detik pada split | Server sudah memakai fallback; bila permintaan sendiri gagal, tampilkan "AI belum bisa menyusun jadwal" dengan "Coba lagi" dan "Atur jadwal sendiri"; input tetap |
| Izin notifikasi ditolak | Kartu penjelasan dan tombol buka pengaturan; saklar pengingat dinonaktifkan dengan keterangan |
| Izin alarm tepat waktu ditolak | Pengingat memakai mode tidak tepat; kartu penjelasan di Pengaturan |
| Konfigurasi tidak valid | `ConfigErrorApp` tanpa detail teknis |
| Versi terlalu lama | Layar "Perbarui aplikasi"; pemeriksaan gagal-terbuka dengan batas 5 detik (ADR-M13) |
| Migrasi basis data gagal | Layar galat umum "Ada yang belum berjalan"; data tidak dihapus otomatis; opsi "Muat ulang dari server" setelah konfirmasi |
| Galat tak terduga | Pesan umum; tanpa judul tugas, token, atau jejak tumpukan di tampilan atau log |

Setiap layar punya status memuat, kosong, galat, sukses, dan offline (RULE-P053).

### 6.10 SyncEngine (implementasi TASK-P031) `[Unverified: kode ditulis 2026-12-08, belum dijalankan oleh founder]`

- **Berkas:** `core/sync/` (`SyncEngine`, `PullApplier`, `SyncStateStore`, `SyncBatcher`, `SyncTimestamps`, `SyncReport`, `sync_providers`; `Outbox` ditambah `watchPendingCount`, `pendingKeys`, `failedKeys`, `remove`, `markFailed`, `deleteFailed`) dan `features/sync/{state,ui}` (`SyncController`, `SyncState`, `SyncLifecycleGate`). Tanpa paket baru.
- **Satu putaran** (`SyncEngine.sync`, satu putaran pada satu waktu; panggilan yang masuk saat berjalan bergabung dan memicu satu putaran lanjutan): (1) kirim seluruh antrean `pending` menurut `seq`, paket paling banyak 100 mutasi dan sekitar 200 KB (`AppConstants`); (2) tarik dari kursor sampai `has_more=false`, satu transaksi per halaman bersama penyimpanan kursor (maks. 500 halaman); (3) simpan `last_synced_at`.
- **Hasil kirim:** `applied` atau `duplicate`: mutasi dibuang; bila tidak ada mutasi lanjutan untuk baris itu, `updated_at` lokal disamakan dengan milik server, dan pada hapus baris lokal bertanda-hapus dibuang. `rejected`: mutasi ditandai `failed` (hanya kode galat), tidak diulang. Mutasi tanpa jawaban tetap menunggu. 422 yang menyebut `mutations.*` atau 413: paket dibagi dua sampai mutasi bermasalah terisolasi lalu ditandai `failed`; 422 amplop lain (mis. `device_id`) **tidak** menandai apa pun, putaran gagal dan antrean utuh.
- **Hasil tarik:** baris dengan mutasi `pending` tidak ditimpa; upsert diterapkan bila `updated_at` server tidak lebih lama (dibandingkan sebagai waktu); tombstone menghapus baris lokal (tugas beserta subtugasnya); entitas yang belum dikenal dilewati; data yang bentuknya salah dihitung invalid dan dilewati. `created_at` lokal baris baru = `updated_at` (OQ-P20).
- **Pemulihan mutasi ditolak:** bila ada mutasi `failed`, putaran menarik penuh dari awal; baris itu dipulihkan dari server (menimpa walau cap lokal lebih baru), yang tidak ada di server dibuang dari lokal, lalu catatan `failed` dibuang dan jumlahnya dilaporkan (pesan ramah satu kali di Beranda). Bila gagal di tengah, catatan `failed` tetap dan dicoba lagi pada putaran berikutnya.
- **Kursor tidak berlaku** (410, atau 422 pada `cursor`): kursor dibuang dan tarik penuh diulang sekali. Baris server menimpa baris lokal; baris lokal yang tidak muncul **tidak dihapus** (OQ-P19).
- **Galat:** offline atau timeout `offline`; 429 `rateLimited` (jeda dari `Retry-After`, bawaan 60 detik; pemicu otomatis diam selama jeda; RULE-P044); 401 `sessionEnded` (ditangani `SessionController`); 403 `account_inactive` membuat pengguna keluar dengan pesan server; 403 lain `blocked`; sisanya `failed`. Antrean tidak pernah dibuang karena galat jaringan atau server.
- **Pemicu** (`SyncController`, tanpa proses latar belakang): sesi menjadi masuk dan terverifikasi, aplikasi kembali ke depan (`SyncLifecycleGate`), jumlah antrean `pending` berubah (ditunda 2 detik), tarik untuk menyegarkan di Beranda, dan sebelum keluar akun (`confirmAndSignOut`, menunggu paling lama 8 detik; peringatan "belum tersimpan" hanya bila antrean masih berisi). `SyncStatus` (`synced`, `pending`, `offline`, `failed`) tersedia di `SyncState`; `SyncStatusChip` belum dibuat.
- **Belum:** `SyncStatusChip`, `tool/mock_api.mjs`. Mutasi `outbox` urut `seq` menjaga induk sebelum anak karena induk selalu dibuat lebih dulu; TASK-P052 (Terapkan) wajib menulis `plan` sebelum `task` dalam transaksinya.
- **Database:** skema lokal versi 2 saat task ini dibuat (ID pengaturan `me`; Schema 0.6); kini versi 4 (6.26). Tombol kategori contoh (dev) dihapus; kategori bawaan datang dari pull pertama (OQ-P15).

### 6.11 Hapus akun dan teks hukum (implementasi TASK-P024) `[Unverified: kode ditulis 2026-12-08, belum dijalankan oleh founder]`

- **Server:** tanpa perubahan. `DELETE /api/v1/account` (API-M017) menerima `{password}`, menjawab 204; sandi salah atau terlalu banyak percobaan = 422 kolom `password`; admin terakhir = 422 kolom `account`; 403 `account_inactive` bila akun dinonaktifkan; rute **tanpa** `api.verified`, jadi akun yang belum terverifikasi tetap bisa menghapus (mis. salah ketik email). Semua token dan baris `relaxplan_*` hilang (TASK-P016).
- **Klien:** `AuthRepository.deleteAccount(password)` memanggil `ApiClient.delete('/account', body)`. `SessionController.deleteAccount(password)` mengembalikan `ApiException?`: `null` bila berhasil, lalu `_resetLocal(force: true)` (basis data lokal, antrean, token, ringkasan akun) dan `SignedOut(notice: "Akunmu sudah dihapus.")`, sehingga router membawa pengguna ke Masuk. Tidak mencoba sinkron dan tidak memanggil logout (token sudah dihapus server). Galat 422 dan offline dikembalikan ke layar tanpa mengubah sesi atau data. 401 dan `account_inactive` mengeluarkan pengguna seperti di tempat lain. Selama penghapusan berjalan, `_endingSession` (sebelumnya `_signingOut`, dipakai juga oleh keluar sukarela) menahan sinyal 401 supaya pesan "sesi berakhir" tidak menimpa pesan sukses. Data lokal yang gagal dihapus tidak menghalangi keluar (akunnya sudah tidak ada).
- **Layar:** `DeleteAccountScreen` (`features/auth/ui`, rute `AppRoutes.deleteAccount`, SCR-P20): peringatan (akun dipakai di Relaxboss, Relaxmate, Relaxplan), kolom "Ketik hapus untuk melanjutkan" (`AppConstants.deleteAccountConfirmWord`, tanpa membedakan huruf besar atau kecil; `AuthValidator.isDeleteConfirmed`) dan kolom kata sandi; tombol berwarna `danger` baru aktif bila keduanya terisi. Galat `password` tampil di bawah kolom sandi, galat `account` dan galat lain sebagai kartu `ErrorAlert`. Rute ini berupa layar (bukan sheet) agar hilang sendiri saat sesi berakhir.
- **Router (`authRedirect`):** teks hukum (`/legal/terms`, `/legal/privacy`) terbuka bagi tamu, akun belum terverifikasi, dan akun terverifikasi; `/delete-account` terbuka bagi akun yang sudah masuk, **termasuk yang belum terverifikasi**, dan bagi tamu dialihkan ke Masuk.
- **Teks hukum:** `features/legal/{data,state,ui}`. Teks ada di `assets/texts/terms.md` dan `privacy.md` (terdaftar di `pubspec.yaml`, RULE-P054), jadi bisa dibuka offline dan sebelum masuk. `LegalDocument.parse` (fungsi murni) membaca format ringkas: `# ` judul, `## ` bagian, `- ` butir, baris kosong memisahkan paragraf; tanpa paket markdown (RULE-P060). `legalDocumentProvider(kind)` membaca aset lewat `assetTextLoaderProvider` (di-override di tes). `LegalScreen` menampilkan judul, bagian, paragraf, dan butir; aset gagal dibaca menampilkan `ErrorAlert` dengan "Coba lagi".
- **Pintu masuk sementara** sampai layar Pengaturan (TASK-P053): `AccountMenuButton` di pojok kanan atas Beranda (menggantikan tombol Keluar) berisi Ketentuan penggunaan, Kebijakan privasi, Keluar, dan Hapus akun; layar Cek email mendapat tombol "Hapus akun"; layar Daftar mendapat tautan "Ketentuan penggunaan" dan "Kebijakan privasi" di bawah kotak persetujuan.
- **Isi teks hukum:** draf asisten yang hanya memuat fakta yang tercatat di dokumen proyek (data yang disimpan, penyimpanan lokal privat, teks tugas polos di server tanpa klaim enkripsi (OQ-S1, OQ-P14), tanpa SDK analitik, hapus akun menghapus data di ketiga produk, cadangan server). Bagian Bagi dengan AI menyatakan fitur belum tersedia dan memuat apa yang akan berlaku; wajib diperiksa ulang saat TASK-P013, P022, dan P062 (OQ-P21; RULE-P049).
- **Tanpa paket baru, tanpa perubahan skema Drift** (jadi tanpa `build_runner`), **tanpa perubahan backend**. Ikon baru `LucideIcons.user`, `fileText`, `shieldCheck` ditulis dari ingatan (dipusatkan di `rb_icons.dart`; bila `analyze` menolak salah satu, perbaiki di sana).

### 6.13 Cek versi minimum (implementasi TASK-P023) `[Verified: analyze, test, dan uji manual lolos, dikonfirmasi founder 2026-12-09]`

- **Server:** tanpa perubahan. `GET /api/v1/config` (API-M007, publik, 60 per menit per IP) mengirim `min_app_version`. Saat P023 ditulis server tidak diubah; sejak TASK-P017 nilainya dipilih menurut `X-App-Id` (bagian 9). Bentuk respons tetap sehingga klien tidak berubah.
- **Klien:** `MinVersionRepository` memanggil rute itu tanpa token. `UpdateGateController` (`features/startup/state`) menyimpan satu `bool` (wajib diperbarui) di memori. `AppVersion.isOlder` (`core/config`, fungsi murni) membandingkan `x.y.z`; bagian yang tidak ditulis dianggap nol, akhiran `+build` dan `-label` diabaikan.
- **Gagal-terbuka (ADR-M13):** offline, galat, lebih dari 5 detik (`AppConstants.versionCheckTimeout`), nilai server yang tidak terbaca, atau versi aplikasi yang tidak diketahui tidak memblokir. Pemeriksaan yang gagal tidak mengubah putusan sebelumnya dalam sesi yang sama.
- **Pemicu:** saat aplikasi dibuka dan kembali ke depan (`AppUpdateGate`). Aplikasi tidak menunggu pemeriksaan untuk tampil. Panggilan bersamaan memakai satu permintaan.
- **Saat wajib diperbarui:** `AppUpdateGate` mengganti seluruh navigator (termasuk dialog dan sheet) dengan `UpdateRequiredScreen` (SCR-P22). Data lokal tidak disentuh.
- **Sinkron:** `SyncController.request` menunggu putusan (pemicu `resume` memeriksa ulang) dan tidak berjalan bila wajib diperbarui, sehingga antrean dari versi lama tidak dikirim lalu ditolak dan dibuang (RULE-P035).

---

## 12. Anggaran Dependency

| Paket | Alasan satu kalimat | Status |
|---|---|---|
| `flutter_riverpod` | State dan injeksi dependensi sederhana | Terpasang (TASK-P004) |
| `go_router` | Navigasi deklaratif dan buka rute dari notifikasi | Terpasang (TASK-P004) |
| `flutter_localizations` (SDK) | Teks komponen Material berbahasa Indonesia | Terpasang (TASK-P004) |
| `dio` | Interceptor token, versi, dan pemetaan galat | Terpasang (TASK-P020) |
| `flutter_secure_storage` | Token di Keystore | Terpasang (TASK-P020) |
| `package_info_plus` | Header `X-App-Version` | Terpasang (TASK-P020) |
| `url_launcher` | `tel:`, buka halaman web, toko, dan aplikasi RelaxMate | Belum |
| `lucide_icons_flutter` | Satu set ikon | Terpasang (TASK-P032; semua ikon lewat `core/theme/rb_icons.dart`) |
| `shared_preferences` | Penanda ringan dan cache kontak bantuan | Terpasang (TASK-P041: penanda Penyiapan dan izin; nomor versi ditulis dari tag repo flutter/packages, pub.dev tidak terjangkau) |
| `flutter_animate` | Gerak komponen, Dart murni | Belum |
| `flutter_lints` (dev) | Aturan lint dasar | Terpasang (TASK-P004; aturan di `analysis_options.yaml`) |
| `drift` + `drift_flutter` + `drift_dev` dan `build_runner` (dev) | Basis data lokal bertipe dengan migrasi dan aliran reaktif (ADR-P01) | Terpasang (TASK-P030) |
| `flutter_local_notifications` | Pengingat lokal terjadwal tanpa server (ADR-P06). Versi terbaru saat riset: 23.0.4 (pub.dev, 2026-11-23); syaratnya di 6.12 | Terpasang (TASK-P040; API diperiksa terhadap sumber v23.0.4) |
| `timezone` (`^0.11.0`) + `flutter_timezone` (`^5.1.1`) | Jadwal notifikasi sesuai zona waktu perangkat | Terpasang (TASK-P040) |
| `uuid` | ID klien untuk baris dan mutasi (ADR-P03) | Terpasang (TASK-P030) |
| `intl` | Format tanggal dan jam bahasa Indonesia | Terpasang (TASK-P004; batas `^0.20.3` sejak TASK-P026) |
| `android_intent_plus` | Membuka halaman pengaturan penghemat baterai dan info aplikasi untuk panduan pengingat | Terpasang (TASK-P041; `^6.1.0`, tag ada di repo plus_plugins) |
| `file_picker` atau `image_picker` (kandidat) | Memilih lampiran lewat pemilih sistem tanpa izin penyimpanan luas | Fase 3 |
| `sqlcipher_flutter_libs` (kandidat) | Enkripsi basis data, bila OQ-P4 diputuskan ya | Ditunda |

**Dihapus:** `cupertino_icons` (bawaan template, tidak dipakai; ikon memakai Lucide dan Material; TASK-P026).

Alat pengembangan di luar aplikasi: Node.js untuk `tool/mock_api.mjs` dan `tool/privacy_audit.mjs` (tanpa dependensi, tidak ikut APK).

**Tidak dibawa:** Firebase/FCM, SDK analitik dan pelaporan crash pihak ketiga, library chat UI, `AccessibilityService`, `workmanager` dan layanan latar belakang (kecuali ada alasan tercatat), foreground service (ADR-P07), Rive dan Lottie.

---

## 13. Architecture Decision Records

| ID | Keputusan | Alasan | Konsekuensi |
|---|---|---|---|
| ADR-P01 | Drift (SQLite) sebagai basis data lokal; UI membaca dari sana | Offline-first, kueri bertipe, migrasi, aliran reaktif | Satu lapisan data tambahan dan langkah `build_runner`; migrasi harus diuji manual (R-P8) |
| ADR-P02 | Nama dan kemampuan token berbeda per aplikasi lewat `X-App-Id`; rute akun bersama menerima keduanya | RelaxMate dan Relaxplan terpasang di satu HP dengan satu akun; ADR-M10 mencabut token bernama sama | Perubahan kecil di `IssueMobileToken` dan middleware (bagian 9) |
| ADR-P03 | Sinkron: mutasi idempoten (`mutation_id`) + pull berkursor + "penulis terakhir menang" per baris; ID UUID dibuat klien; tombstone 90 hari | Paling sederhana yang aman untuk satu developer; mendukung offline | Dua perangkat yang mengedit baris yang sama saat offline: perubahan terakhir yang tiba menang (R-P2) |
| ADR-P04 | Porsi per hari dihitung deterministik di server; AI hanya menyusun teks, dengan fallback | Hasil konsisten, hemat kuota, tetap berguna saat AI gagal | Aturan porsi menunggu OQ-P1; teks AI bisa tampil lebih sederhana |
| ADR-P05 | Tenggat disimpan sebagai tanggal dan jam lokal mengambang (`due_date`, `due_time`), bukan cap waktu UTC | Tugas "16.00" tetap 16.00 di zona waktu mana pun; tanpa konversi di server; pengguna WITA dan WIT | Pengingat dihitung di klien dengan zona waktu perangkat; cap waktu UTC dipakai hanya untuk `created_at` dan `updated_at` |
| ADR-P06 | Pengingat = notifikasi lokal dalam jendela bergulir (30 hari, maks. 200) yang dibangun ulang dari data lokal; alarm tepat bila diizinkan | Tanpa FCM; batas alarm per aplikasi; ketahanan reboot | Pengingat bisa habis bila aplikasi tidak dibuka lama; panduan baterai OEM diperlukan |
| ADR-P07 | Pomodoro berbasis cap waktu + satu notifikasi akhir, tanpa foreground service | Lebih sederhana, lolos kebijakan toko lebih mudah, hemat baterai | Tidak ada hitungan mundur hidup di bilah notifikasi |
| ADR-P08 | Statistik, bentrok, dan jadwal pengingat dihitung di klien | Harus bekerja offline dan menjaga data tidak perlu dikirim | Pengecualian terhadap prinsip "klien tipis" RelaxMate; logika murni dan diuji sebagai fungsi Dart |
| ADR-P09 | Berkas token tema disalin dari RelaxMate dengan nama `Rb*` yang sama, bukan paket bersama | Satu developer, dua repo, tanpa tooling paket | Perubahan token harus disalin manual ke kedua repo (dicatat di TODO-LATER bila menjadi beban) |
| ADR-P10 | Server tidak menyimpan isi permintaan Bagi dengan AI; hanya catatan penggunaan (waktu, berhasil atau tidak, durasi) untuk kuota | Privasi; admin tidak perlu melihat isi tugas | Tidak ada riwayat pembagian di server; pratinjau yang belum diterapkan hilang saat ditutup |
| ADR-P11 | Kategori bawaan dibuat di server sekali (idempoten) saat pull pertama | Tanpa duplikat antarperangkat; ID konsisten | Pull pertama bergantung pada server; pengguna offline sejak awal belum punya kategori sampai online pertama kali, jadi klien menyediakan kategori sementara "Tanpa kategori" |
| ADR-P12 | Gerbang consent berupa widget pembungkus seperti ADR-M14 RelaxMate; hanya fitur AI yang digerbang, bukan seluruh aplikasi | To-do dan pengingat tidak boleh ikut tertahan | Cabang consent hanya di alur Bagi dengan AI |
| ADR-P13 | Saluran notifikasi terpisah: `deadline`, `focus`, `sleep`, `sleep_affirmation` (tingkat penting rendah) | Pengguna dapat mengatur tiap jenis di pengaturan sistem; afirmasi tengah tidur tidak membangunkan | Saluran dibuat sekali; mengubah tingkat penting butuh saluran baru |
| ADR-P14 | Relaxplan memakai kumpulan kunci Groq sendiri (`GROQ_KEYS_TODO`), terpisah dari `GROQ_KEYS_CHAT` dan `GROQ_KEYS_ASSESSMENT`; kuota harian 10 permintaan pembagian per pengguna | Kuota habis di satu produk tidak menghabiskan produk lain; satuan kuota Relaxplan berbeda (permintaan, bukan chat) | Menambah case `AiFeature::Todo` (`'todo'`): kunci dibaca dari `relaxboss.ai.keys.todo`, konfigurasi (prompt, model) dari `relaxboss.ai.features.todo`; `ProductionReadiness` dan `AdminStatsService` ikut mencakup fitur baru secara otomatis, dan `ai_usage_daily.feature` (varchar 20) menampung `todo` `[Verified: kode repo web, 2026-12-06]`; `ai_usage_daily` tidak memuat identitas pengguna, jadi kuota per pengguna tetap di `relaxplan_split_requests` |
| ADR-P15 | **Diputuskan 2026-12-09 `[Assumption]`, diperbarui atas permintaan founder:** pengingat memakai `SCHEDULE_EXACT_ALARM` (bukan `USE_EXACT_ALARM`) sebagai peningkatan opsional: mode tepat (`exactAllowWhileIdle`) bila izin diberikan, selain itu `inexactAllowWhileIdle`. Aplikasi harus berfungsi baik tanpa izin itu. Uji satu perangkat: INEXACT telat sekitar 2 menit, EXACT tepat waktu | Founder ingin pengingat saat tenggat tepat; Play membatasi `USE_EXACT_ALARM`; izin tepat ditolak secara bawaan di Android 14+ dan dapat dicabut, jadi dua mode wajib didukung | Satu kartu izin dan pemeriksaan `canScheduleExactNotifications()` pada setiap `replan()`; risiko tinjauan Play untuk `SCHEDULE_EXACT_ALARM` dicek di TASK-P062 (bila bermasalah, izin dibuang dan kembali ke mode tidak tepat saja) |
| ADR-P16 | **Diputuskan 2026-12-10:** consent AI Relaxplan terpisah dari RelaxMate (teks, versi, dan catatan persetujuan sendiri) | Pengguna RelaxMate tidak diminta menyetujui ulang; teks hanya menyebut data Relaxplan (nama tugas, kategori, tanggal, catatan) | Satu rute dan satu teks lagi di web (TASK-P022); pengguna kedua aplikasi menyetujui dua kali |
| ADR-P17 | **Diputuskan 2026-12-10:** pembagian tugas = bagi rata per hari kerja (`even_spread`), tanpa nama teori dan tanpa klaim keilmuan | Tidak ada risiko klaim tak terverifikasi (RULE-P049, P084); hasil mudah dijelaskan dan diedit | Kurang "pintar" daripada time blocking atau spaced distribution (TL-P30) |
| ADR-P18 | **Diputuskan 2026-12-11 `[Assumption]`, ubah bila tidak cocok:** catatan persetujuan consent AI Relaxplan disimpan sebagai dua kolom di tabel `users` (waktu dan versi), bukan tabel baru dan bukan di `relaxplan_settings` | Pola sama dengan consent RelaxMate; baris pengguna selalu ada (baris `settings` baru ada setelah sinkron) dan ikut terhapus saat hapus akun | Tabel `users` bersama dengan RelaxMate bertambah dua kolom; riwayat persetujuan tidak disimpan (hanya yang terakhir) |

---

## Assumptions

- A-AP1: Semua entri yang tidak berlabel `[Verified]` adalah rencana; belum ada kode Relaxplan.
- A-AP2: Backend RelaxBoss yang sama dapat menampung tabel dan endpoint Relaxplan tanpa mengubah perilaku web (diuji manual sebelum dan sesudah, seperti refaktor `SendChatMessage`).
- A-AP3: Hosting bersama mendukung beban sinkron per pengguna (puluhan mutasi per permintaan) tanpa antrean atau proses permanen.
- A-AP4: Cron atau penjadwal tersedia untuk `relaxplan:prune-tombstones`; bila tidak, dijalankan manual.
- A-AP5: Dua aplikasi (RelaxMate dan Relaxplan) di satu HP dengan satu akun adalah kasus umum, sehingga ADR-P02 wajib sebelum rilis.

## Open Questions

| ID | Pertanyaan | Status |
|---|---|---|
| OQ-AP1 | Kecocokan `SCHEDULE_EXACT_ALARM` dengan kebijakan Play untuk Relaxplan, dan perilaku di Android 12 hingga 15 | Sebagian: keputusan ADR-P15 diambil (izin opsional); perilaku perangkat dikonfirmasi di TASK-P061; kecocokan Play dicek di TASK-P062 |
| OQ-AP2 | Perilaku plugin notifikasi di Oppo dan Xiaomi (penghemat baterai, mulai otomatis) dan panduan yang efektif | **Closed** (TASK-P061, 2026-12-10): founder menguji sesuai butir dan melaporkan aman; angka per perangkat tidak dirinci |
| OQ-AP3 | Berkas Drift terbangkit di-commit atau tidak | **Closed** (TASK-P005): di-commit |
| OQ-AP4 | Nama rute dan consent AI bersama (lihat OQ-P2) | **Closed** (TASK-P022, 2026-12-11): rute `GET` dan `POST /relaxplan/consent` (API-P010), consent terpisah, versi teks mulai 1 (6.22); uji dikonfirmasi founder 2026-12-11 |
| OQ-AP5 | Batas 200 pengingat dan jendela 30 hari memadai untuk pengguna dengan banyak tugas | **Closed** (TASK-P042, 2026-12-10): dipertahankan; tinjau ulang setelah TASK-P052 |

## Change Log

| Versi | Tanggal | Perubahan |
|---|---|---|
| 0.1 | 2026-12-06 | Draf awal: stack, struktur folder, kontrak API (dipakai ulang dan baru), alur sinkron, AI, pengingat, penyimpanan, perubahan backend, build, error, dependency, ADR-P01 s.d. P13. |
| 0.2 | 2026-12-06 | `split_per_day` menjadi 10; kunci Groq dari `GROQ_KEYS_TODO` (ADR-P14); nama aplikasi Android `id.my.relaxboss.relaxplan`. |
| 0.3 | 2026-12-06 | TASK-P004: Dart SDK `^3.13.1` dan Android minimum 26 diterapkan; flavor `dev` dan `prod` (Android dan Dart); dependensi `flutter_riverpod`, `go_router`, `flutter_localizations`, `intl` terpasang. |
| 0.4 | 2026-12-06 | TASK-P025: `core/theme` (token `Rb*`, `RbTheme.light()`), font Plus Jakarta Sans dibundel di `assets/fonts`, komponen dasar `SurfaceCard`, `EmptyState`, `ErrorAlert`, `Snack` di `shared/widgets`. `lucide_icons_flutter` ditunda sampai layar nyata pertama (TASK-P032). |
| 0.5 | 2026-12-06 | ADR-P14 dan bagian 9 diperbarui dengan hasil pembacaan kode repo web (`AiFeature`, `ai_usage_daily`, `IssueMobileToken`); rujukan task disesuaikan dengan board `progress.md`. |
| 0.6 | 2026-12-06 | TASK-P020: bagian 5.3 (klien API: header, batas waktu, pemetaan galat, kebijakan 401); `dio`, `flutter_secure_storage`, `package_info_plus` terpasang; struktur `core/api`, `core/error`, `core/storage` disesuaikan dengan kode. |
| 0.7 | 2026-12-06 | TASK-P030 dan TASK-P005: basis data lokal Drift (`core/db`), `Outbox` (`core/sync`), repository tugas, subtugas, kategori, dan pengaturan; `*.g.dart` di-commit (OQ-AP3 ditutup); `drift`, `drift_flutter`, `uuid` terpasang. |
| 0.8 | 2026-12-06 | TASK-P011: bagian 5.3 dan 9 disesuaikan dengan implementasi `X-App-Id`, `mobile.app`, dan `ability` di backend (belum diuji). |
| 0.15 | 2026-12-07 | TASK-P026: bagian 12 disesuaikan dengan kode (`intl` berbatas `^0.20.3`, `flutter_lints` tercatat terpasang, `cupertino_icons` dihapus). Tanpa perubahan perilaku. Terverifikasi (dikonfirmasi founder 2026-12-07). |
| 0.19 | 2026-12-08 | TASK-P024: bagian 6.11 (hapus akun, teks hukum dari aset, rute dan pengalihan, pintu masuk sementara); 6.5 dan 6.9 disesuaikan; folder `legal/` ditambahkan. Belum dijalankan. |
| 0.18 | 2026-12-08 | TASK-P016 (server): baris Pembersihan dan Hapus akun (bagian 9) disesuaikan dengan implementasi: `relaxplan:prune-tombstones` terjadwal harian 03:30 WIB, penjaga FK, `mutation_days`; hapus akun lewat cascade FK tanpa kode khusus. Menunggu uji founder. |
| 0.17 | 2026-12-08 | TASK-P031: bagian 6.10 (SyncEngine, pemicu, pemulihan mutasi ditolak, kursor tidak berlaku); bagian 5.1 mencatat 422 pada kursor rusak. Belum dijalankan founder. |
| 0.16 | 2026-12-08 | TASK-P012: bagian 5.1 memuat rincian implementasi server (batas, kursor, penundaan 2 detik, kaskade, `updated_at`). Kontrak API-P001/P002 tidak berubah. Menunggu uji founder. |
| 0.14 | 2026-12-07 | TASK-P034 Done: bagian 6.8 terverifikasi. TASK-P021: bagian 6.9 (akun dan sesi: `SessionController`, `authRedirect`, keluar dan 401 menghapus data lokal, `AppDatabase.clearAllData`); bagian 5.3 menyesuaikan penanganan sinyal 401. Belum dijalankan. |
| 0.13 | 2026-12-07 | TASK-P033 Done: penanda bagian 6.7 menjadi terverifikasi. TASK-P034: bagian 6.8 (Beranda: `TodayModel`, ubin kategori, filter kategori di layar Tugas, aksi bersama). Belum dijalankan. |
| 0.12 | 2026-12-07 | TASK-P033: bagian 6.7 (Detail tugas, subtugas, kemajuan di kartu); rute `/tasks/:id`. Belum dijalankan. |
| 0.11 | 2026-12-06 | TASK-P032 Done: penanda bagian 6.6 menjadi terverifikasi. |
| 0.10 | 2026-12-06 | TASK-P032: bagian 6.6 (tugas, "hari", keterlambatan, daftar, aksi); `lucide_icons_flutter` terpasang; `core/time`, `core/theme/rb_icons.dart`, dan `features/tasks/{state,ui}` ada di kode. Belum dijalankan. |
| 0.9 | 2026-12-06 | TASK-P011 Done: penanda belum-diuji pada bagian 5.3 dan 9 diganti terverifikasi. |
| 0.23 | 2026-12-09 | TASK-P017: versi minimum per aplikasi di backend (bagian 9 dan 6.13). |
| 0.22 | 2026-12-09 | TASK-P023 terverifikasi; OQ-P23 diputuskan (versi minimum per aplikasi, TASK-P017). |
| 0.21 | 2026-12-09 | TASK-P023: bagian 6.13 (cek versi minimum, layar Perbarui aplikasi, sinkron ditahan). Belum dijalankan. |
| 0.20 | 2026-12-09 | TASK-P003: bagian 6.12 (hasil riset dan uji satu perangkat), ADR-P15 diputuskan (izin alarm tepat opsional), izin manifest, 6.3, OQ-AP1 dan OQ-AP2 diperbarui. |
| 0.24 | 2026-12-09 | TASK-P040: bagian 6.14 (penjadwal pengingat lokal), paket `flutter_local_notifications`, `timezone`, `flutter_timezone` terpasang, struktur `features/reminders`, izin dan build Android; 6.3 dirapikan, 6.10 diperbarui. Belum dijalankan di perangkat. |
| 0.28 | 2026-12-10 | TASK-P042 Done: bagian 6.16 terverifikasi, OQ-AP5 ditutup. |
| 0.25 | 2026-12-09 | TASK-P040 Done: bagian 6.14 terverifikasi. |
| 0.26 | 2026-12-09 | TASK-P041: bagian 6.15 (penyiapan pengingat dan izin), `android_intent_plus` diputuskan dan `shared_preferences` terpasang. Belum dijalankan. |
| 0.27 | 2026-12-10 | TASK-P042: bagian 6.16 (uji skala pengingat), `tool/seed_tasks.mjs`, OQ-AP5 diperbarui. Belum dijalankan di perangkat. |
| 0.29 | 2026-12-10 | TASK-P053: bagian 6.17 (Pengaturan dasar), menu akun sementara diganti layar Pengaturan, teks Penyiapan kembali menyebut Pengaturan. Belum dijalankan. |
| 0.30 | 2026-12-10 | TASK-P053 Done: bagian 6.17 terverifikasi. |
| 0.31 | 2026-12-10 | TASK-P054: bagian 6.18 (Kontak bantuan). Belum dijalankan. |
| 0.32 | 2026-12-10 | TASK-P054 Done: bagian 6.18 terverifikasi; daftar Pengaturan di 6.17 disesuaikan. |
| 0.33 | 2026-12-10 | TASK-P035: bagian 6.19 (Onboarding, pengalihan `onboardingPending`, `SyncDisplay`, banner offline); baris "Tanpa internet" di bagian 11 dan keterangan folder `onboarding/` disesuaikan. Belum dijalankan. |
| 0.34 | 2026-12-10 | TASK-P035 Done: bagian 6.19 terverifikasi. |
| 0.35 | 2026-12-10 | TASK-P036: bagian 6.20 (aksesibilitas dasar: label isian, aksi ketuk eksplisit, peran tombol, `ReducedMotionScope`, tes aksesibilitas). Belum dijalankan. |
| 0.36 | 2026-12-10 | TASK-P036 Done: bagian 6.20 terverifikasi. |
| 0.37 | 2026-12-10 | TASK-P060: bagian 6.21 (audit privasi statis dan tinjauan izin manifest), baris Audit privasi di bagian 10, klaim lapisan privasi di bagian 8 ditandai belum ada di kode (OQ-P29). Belum dijalankan founder. |
| 0.38 | 2026-12-10 | TASK-P060 Done: bagian 6.21 terverifikasi (manifest gabungan `prodRelease` nyata sesuai Architecture 10). |
| 0.39 | 2026-12-10 | OQ-P29 diputuskan (tanpa lapisan privasi daftar aplikasi terbaru di Fase 1; bagian 8 disesuaikan) dan OQ-P30 diputuskan (judul netral saat saklar aktif; 6.14 dicatat, TASK-P063). Hanya docs. |
| 0.40 | 2026-12-10 | TASK-P063: judul netral di notifikasi saat "sembunyikan judul" aktif (6.3 langkah 5, 6.14, 6.17, 6.21). Belum dijalankan. |
| 0.41 | 2026-12-10 | TASK-P063 Done: judul netral di notifikasi (6.14) terverifikasi. |
| 0.42 | 2026-12-10 | TASK-P061 Done (OQ-AP2 ditutup); OQ-P1 dan OQ-P2 diputuskan (ADR-P16, ADR-P17; 5.2, 6.2, OQ-AP4). Hanya docs. |
| 0.44 | 2026-12-10 | TASK-P013 (repo web): API-P003 diimplementasikan (5.2, 6.2, 5.3, tabel galat); TASK-P014 ditandai Done; OQ-P31 (penahan `ai.consent`). Kode mobile tidak berubah. Belum diuji founder. |
| 0.43 | 2026-12-10 | TASK-P014 (repo web): `limits.relaxplan` di `GET /config` (5.1), pool dan fitur AI `todo`; kode mobile tidak berubah. Belum dijalankan. |
| 0.45 | 2026-12-11 | TASK-P013 Done. TASK-P022: consent AI Relaxplan (API-P010, 6.22, ADR-P18), middleware `relaxplan.consent` menggantikan `ai.consent` di API-P003, OQ-AP4 ditutup. Belum diuji founder. |
| 0.46 | 2026-12-11 | TASK-P022 Done (6.22 terverifikasi). TASK-P018: prompt `todo-split` terisi (6.2). Hanya docs. |
| 0.47 | 2026-12-12 | TASK-P050: bagian 6.23 (formulir Bagi dengan AI, validasi, permintaan, galat, hasil baca-saja); 5.1 (klien membaca `limits.relaxplan`), 5.2 (OQ-P33, batas waktu klien 50 detik), 6.22 (gerbang terpasang), 11 (offline). Belum dijalankan oleh founder. |
| 0.48 | 2026-12-12 | TASK-P050 Done: bagian 6.23 terverifikasi. Hanya docs. |
| 0.51 | 2026-12-12 | TASK-P052: bagian 6.25 (Terapkan, Batalkan, sisa kuota, hitung mundur 429); 6.2, 6.24, 11 disesuaikan; OQ-P34 (menit per hari rencana 15..720 vs 1..1440). Belum diuji founder. |
| 0.54 | 2026-12-12 | TASK-P070 (backend Fase 2): bagian 5.1 memuat kontrak sinkron Fase 2 di server (`focus_session`, jam tugas, Pomodoro). Tanpa perubahan perilaku klien. Belum diuji founder. |
| 0.55 | 2026-12-12 | TASK-P070 **Done** (dikonfirmasi founder; 5.1 menjadi `[Verified]`). TASK-P071: bagian 6.26 (skema lokal 4, `SyncEntity.wireName`, sinkron `focus_session`, jam blok, Pomodoro, `FocusSessionRepository`); 6.10 menunjuk 6.26; label 6.25 menjadi `[Verified]` (P052 sudah Done sejak 2026-12-12). Belum diuji founder. |
| 0.52 | 2026-12-12 | TASK-P015 (Doc Sync web): bagian 5.1 tidak lagi menyebut dokumen web berbeda soal kode galat kursor; Architecture web 1.88 memuat kontrak API-P001, P002, P003, P010. Tanpa perubahan perilaku klien. |
| 0.56 | 2026-12-12 | TASK-P071 **Done** (dikonfirmasi founder; 6.26 menjadi `[Verified]`). TASK-P075: bagian 6.27 (timer Pomodoro berbasis cap waktu, `FocusController`, notifikasi akhir saluran `focus` berpresisi detik, rute `/focus`, layar SCR-P27, P28, P30); 6.4 menunjuk 6.27. Belum diuji founder. |
| 0.57 | 2026-12-12 | TASK-P075 **Done** (dikonfirmasi founder; 6.27 menjadi `[Verified]`). TASK-P076: bagian 6.28 (istirahat singkat dan panjang, siklus, Perpanjang 5 menit, pengaturan Fokus dan jeda, SCR-P29). OQ-P37 dikerjakan. Belum diuji founder. |
| 0.58 | 2026-12-13 | TASK-P076 **Done** (dikonfirmasi founder; 6.28 menjadi `[Verified]`). TASK-P077: bagian 6.29 (pengingat tidur dan pesan tengah tidur, saluran `sleep` dan `sleep_affirmation`, jatah dari batas 200 dan jendela 14 hari, SCR-P31, jam tidur di SCR-P07, `StepperRow` bersama); 6.4 dan 6.16 menunjuk 6.29; OQ-AP5 ditinjau. Belum diuji founder. |
| 0.59 | 2026-12-13 | TASK-P077 **Done** (dikonfirmasi founder; 6.29 menjadi `[Verified]`). Tanpa perubahan perilaku. |
| 0.60 | 2026-12-13 | TASK-P077 **Done**. TASK-P079: bagian 6.30 (Kotak Notifikasi lokal: skema Drift 5, pencatatan saat penjadwalan, Tunda dengan alarm sistem, Hapus dan Batalkan, lencana lonceng, SCR-P33). Belum diuji founder. |
| 0.61 | 2026-12-13 | TASK-P079 **Done** (dikonfirmasi founder; 6.30 menjadi `[Verified]`). Tanpa perubahan perilaku. |
| 0.62 | 2026-12-13 | TASK-P080: bagian 6.31 (pencarian tugas di perangkat, SCR-P34, rute `/search`). Belum diuji founder. |
| 0.63 | 2026-12-13 | TASK-P080 **Done** (dikonfirmasi founder; 6.31 menjadi `[Verified]`). Tanpa perubahan perilaku. |
| 0.64 | 2026-12-13 | TASK-P072: bagian 6.32 (navigasi bawah dengan `ShellRoute`, `MainShell`, `NavTab`, `AppBottomNavBar`; tab Catatan sementara; blok waktu di formulir tugas dan penulisannya); 4, 6.8, 6.26, 6.27, 6.28 disesuaikan; OQ-P40. Belum diuji founder. |
| 0.65 | 2026-12-13 | TASK-P072 **Done** (dikonfirmasi founder; 6.32 menjadi `[Verified]`). TASK-P073: bagian 6.33 (Jadwal minggu SCR-P24, pilih tampilan SCR-P26, `WeekStrip`, `DayAgenda`, chip "Dari AI"); `tasksPath(view:)`; OQ-P41. Belum diuji founder. |
| 0.66 | 2026-12-13 | TASK-P073 **Done** (dikonfirmasi founder; 6.33 menjadi `[Verified]`). Tanpa perubahan perilaku. |
| 0.67 | 2026-12-13 | TASK-P074: bagian 6.34 (Jadwal bulan SCR-P25, `MonthGrid`, deteksi bentrok blok `BlockConflicts`, chip "Bentrok" dan "Atur ulang"; pilih tampilan menjadi tiga). Bentrok di pratinjau AI dan blok melewati jam tidur belum dikerjakan (OQ-P42). Belum diuji founder. |
| 0.68 | 2026-12-13 | TASK-P074 **Done** (dikonfirmasi founder; 6.34 menjadi `[Verified]`). Bagian pratinjau AI dipisah menjadi TASK-P074b (Blocked, OQ-P42e). Tanpa perubahan perilaku. |
| 0.69 | 2026-12-14 | TASK-P078: bagian 6.35 (dialog bentrok jam tidur SCR-P32, `SleepWindow`, `SleepConflictCheck`, penanda \"Lewat jam tidur\" di Jadwal, saklar saran, `SleepPromptStore`); 6.4, 6.29, dan 6.34 menunjuk 6.35. OQ-P43. Belum diuji founder. |
| 0.70 | 2026-12-14 | TASK-P078 **Done** (dikonfirmasi founder; 6.35 menjadi `[Verified]`). Tanpa perubahan perilaku. |
| 0.71 | 2026-12-14 | TASK-P083 kelompok O: bagian 6.36 (Onboarding dan Penyiapan selaras mockup O1 s.d. O5: `OnboardingPanel` dan empat ilustrasi, `BrandMark`, saklar notifikasi, baris jam tidur, `BedtimePicker`). Belum diuji. |
| 0.72 | 2026-12-14 | TASK-P083 kelompok O dikonfirmasi founder (6.36 menjadi `[Verified]` untuk tampilan); kelompok B: bagian 6.37 (Beranda selaras mockup B: bar atas dengan avatar dan ikon kilau, kartu progres, kartu AI satu baris, "Sedang dikerjakan" dengan tombol putar, ubin kategori, tab berjumlah, baris lipat Selesai, mode `todayContext` pada kartu tugas). Belum diuji. |
| 0.73 | 2026-12-14 | TASK-P083 kelompok B dikonfirmasi founder (6.37 menjadi `[Verified]`); kelompok T: bagian 6.38 (Beranda kosong selaras mockup 7; formulir Tambah tugas selaras mockup 8 dengan "Detail lainnya" terlipat dan subtugas sementara dalam satu transaksi). Belum diuji. |
| 0.74 | 2026-12-14 | TASK-P083 kelompok T dikonfirmasi founder (6.38 menjadi `[Verified]`). Tanpa perubahan perilaku. |
