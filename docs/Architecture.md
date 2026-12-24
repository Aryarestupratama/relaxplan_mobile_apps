# Relaxplan Mobile - Architecture
Version: 1.43 | Status: Draft | Last updated: 2026-12-23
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
| API-P004 | `POST /relaxplan/attachments` (multipart: `id`, `owner_type`, `owner_id`, `file`) | Sama; limiter `relaxplan-upload` (20/menit) | Unggah berkas ke tugas atau catatan yang sudah ada di server. `id` dibuat klien: unggah ulang dengan `id` sama dijawab 200 (idempoten, untuk antrean offline), baru 201. Jawab `data.attachment` dan `data.quota`. Tipe dideteksi server (jpeg, png, pdf, xlsx, docx) | 413 `file_too_large` (> 5 MB); 415 `unsupported_type`; 422 `owner_not_found` (tunggu sinkron), `attachments_limit` (3), `quota_exceeded` (+ `quota`; tawarkan tautan), `validation_failed`; 409 `conflict`; 429 |
| API-P005 | `GET /relaxplan/attachments/{id}` | Sama, milik sendiri | Unduh berkas privat (`Content-Disposition: attachment`, `nosniff`, `no-store`) | 404 (juga milik orang lain atau terhapus) |
| API-P006 | `DELETE /relaxplan/attachments/{id}` | Sama, milik sendiri | Hapus berkas dan taruh tombstone (ikut pull); idempoten, 204 | 401 |
| API-P011 | `GET /relaxplan/attachments/quota` | Sama | `data.quota`: `used_bytes`, `limit_bytes` (52.428.800), `remaining_bytes`, `file_max_bytes`, `per_item_max`, `links_per_item_max` | 401 |

**Lampiran (TASK-P099, server) `[Assumption: belum diuji founder]`.** Metadata lampiran ikut `pull` sebagai entitas `attachment` (`owner_type`, `owner_id`, `original_name`, `mime`, `size_bytes`; hanya baca, mutasi `attachment` di `push` ditolak) dan tautan sebagai entitas sinkron penuh `link` (`owner_type`, `owner_id`, `url`, `description`). Hapus tugas atau catatan lewat sinkron memberi tombstone pada tautan dan lampirannya. Klien memakai API-P004 sampai P006 untuk berkas dan `push` untuk tautan; detail klien dibangun di TASK-P100 (Drift, antrean unggah) dan TASK-P101 (UI).

`GET /config` ditambah blok `limits.relaxplan` `[Assumption]`: `title_max_chars` (120), `description_max_chars` (2000), `note_max_chars` (10000, Fase 3), `split_max_days` (31), `split_note_max_chars` (500), `split_per_day` (10), `subtasks_max` (20), `attachment_max_bytes` (5242880), `attachments_per_item` (3), `attachments_quota_bytes` (52428800), `links_per_item` (10), `link_url_max_chars` (2000), `link_description_max_chars` (200) (server mengirim semuanya sejak TASK-P099). Klien memakai konstanta `AppConstants` hanya sebagai nilai cadangan bila server belum mengirim (RULE-P026). **TASK-P014 (web, Done, dikonfirmasi founder 2026-12-10):** server mengirim enam batas Fase 1 (`title_max_chars`, `description_max_chars`, `subtasks_max`, `split_max_days`, `split_note_max_chars`, `split_per_day`); batas catatan dan lampiran Fase 3 belum dikirim; klien membaca tiga di antaranya sejak TASK-P050 (`title_max_chars`, `split_note_max_chars`, `split_max_days`; `SplitLimits`, cadangan `AppConstants.fallback*`). `split_minutes_max` (1440) dan `default_day_start_hour` (4) hanya di config server dan **tidak ditambahkan** ke blok ini `[Assumption]`: batas waktu per hari klien memakai `AppConstants.estimateMax*` (sehari = 1440 menit), dan server tetap yang memutuskan (pesan 422 tampil di kolomnya).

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

Tiap bagian ada di `docs/arch/`. Buka hanya yang dirujuk task.

- `arch/6.1.md`: Sinkron
- `arch/6.2.md`: Bagi dengan AI
- `arch/6.3.md`: Pengingat
- `arch/6.4.md`: Pomodoro dan tidur (Fase 2)
- `arch/6.5.md`: Keluar dan hapus akun
- `arch/6.6.md`: Tugas, "hari", dan keterlambatan (implementasi TASK-P032) `[Verified: analyze, test, dan u
- `arch/6.7.md`: Detail tugas dan subtugas (implementasi TASK-P033) `[Verified: analyze, test, dan uji manu
- `arch/6.8.md`: Beranda (implementasi TASK-P034) `[Verified: analyze, test, dan uji manual lolos, dikonfir
- `arch/6.9.md`: Akun dan sesi (implementasi TASK-P021) `[Unverified: kode ditulis 2026-12-07, belum dijala
- `arch/6.12.md`: Hasil uji kelayakan pengingat (TASK-P003) `[Riset: sumber resmi dibaca 2026-12-09; uji per
- `arch/6.14.md`: Penjadwal pengingat lokal (implementasi TASK-P040) `[Verified: analyze, test, build debug,
- `arch/6.15.md`: Penyiapan pengingat dan izin (implementasi TASK-P041) `[Verified: analyze, test, build deb
- `arch/6.16.md`: Uji skala pengingat (TASK-P042, OQ-AP5) `[Verified: analyze, test, dan uji manual perangka
- `arch/6.17.md`: Pengaturan (implementasi TASK-P053) `[Verified: analyze, test, dan uji manual lolos, dikon
- `arch/6.18.md`: Kontak bantuan (implementasi TASK-P054) `[Verified: analyze, test, dan uji manual lolos, d
- `arch/6.19.md`: Onboarding dan status layar (implementasi TASK-P035) `[Verified: dijalankan dan diuji foun
- `arch/6.20.md`: Aksesibilitas dasar (implementasi TASK-P036) `[Verified: analyze, test, dan uji manual lol
- `arch/6.21.md`: Audit privasi dan tinjauan izin manifest (TASK-P060) `[Verified: alat, tes, build prodRele
- `arch/6.22.md`: Consent AI Relaxplan (implementasi TASK-P022) `[Verified: Postman, tes, dan uji web dan mo
- `arch/6.23.md`: Bagi dengan AI: formulir dan permintaan (implementasi TASK-P050) `[Verified: analyze, test
- `arch/6.24.md`: Bagi dengan AI: pratinjau yang dapat diedit (implementasi TASK-P051) `[Verified: analyze d
- `arch/6.25.md`: Bagi dengan AI: Terapkan dan Batalkan (implementasi TASK-P052) `[Verified: analyze, test, 
- `arch/6.26.md`: Skema lokal 4 dan sinkron Fase 2 (implementasi TASK-P071) `[Verified: build_runner, analyz
- `arch/6.27.md`: Pomodoro: fokus, timer, dan notifikasi akhir (implementasi TASK-P075) `[Verified: analyze,
- `arch/6.28.md`: Istirahat, siklus, dan pengaturan Fokus dan jeda (implementasi TASK-P076) `[Verified: anal
- `arch/6.29.md`: Pengingat tidur dan pengaturan tidur (implementasi TASK-P077) `[Verified: analyze, test, d
- `arch/6.30.md`: Kotak Notifikasi (implementasi TASK-P079) `[Verified: analyze, test, dan uji manual lolos,
- `arch/6.31.md`: Pencarian tugas (implementasi TASK-P080) `[Verified: dikonfirmasi founder 2026-12-13]`
- `arch/6.32.md`: Navigasi bawah dan blok waktu di formulir tugas (implementasi TASK-P072) `[Verified: uji m
- `arch/6.33.md`: Jadwal minggu dan pilih tampilan (implementasi TASK-P073) `[Verified: analyze, test, dan u
- `arch/6.34.md`: Jadwal bulan dan deteksi bentrok (implementasi TASK-P074) `[Verified: analyze, test, dan u
- `arch/6.35.md`: Dialog bentrok jam tidur (implementasi TASK-P078) `[Verified: analyze, test, dan uji manua
- `arch/6.36.md`: Selaras mockup: Onboarding dan Penyiapan (implementasi TASK-P083, kelompok O) `[Verified: 
- `arch/6.37.md`: Selaras mockup: Beranda (implementasi TASK-P083, kelompok B) `[Verified: tampilan dikonfir
- `arch/6.38.md`: Selaras mockup: Beranda kosong dan Tambah tugas (implementasi TASK-P083, kelompok T) `[Ver
- `arch/6.39.md`: Selaras mockup: Bagi dengan AI, input (implementasi TASK-P083, kelompok A, mockup 9) `[Ver
- `arch/6.40.md`: Selaras mockup: Bagi dengan AI, memuat (implementasi TASK-P083, kelompok A, mockup 10) `[V
- `arch/6.41.md`: Selaras mockup: Bagi dengan AI, pratinjau (implementasi TASK-P083, kelompok A, mockup 11) 
- `arch/6.42.md`: Selaras mockup: Bagi dengan AI, sukses (implementasi TASK-P083, kelompok A, mockup 12) `[V
- `arch/6.43.md`: Selaras mockup: Jadwal minggu (implementasi TASK-P083, kelompok J, mockup 13) `[Verified]`
- `arch/6.44.md`: Selaras mockup: Jadwal bulan (implementasi TASK-P083, kelompok J2, mockup 14) `[Verified]`
- `arch/6.45.md`: Selaras mockup: Detail tugas (implementasi TASK-P083, kelompok D, mockup 15) `[Verified: d
- `arch/6.46.md`: Selaras mockup: Pilih tampilan (implementasi TASK-P083, kelompok V, mockup 16) `[Verified:
- `arch/6.47.md`: Selaras mockup: Fokus, siap mulai (implementasi TASK-P083, kelompok F, mockup 17) `[Verifi
- `arch/6.48.md`: Selaras mockup: Fokus berjalan (implementasi TASK-P083, kelompok G, mockup 18) `[Verified]
- `arch/6.49.md`: Selaras mockup: Fokus istirahat (implementasi TASK-P083, kelompok H, mockup 19) `[Verified
- `arch/6.50.md`: Selaras mockup: Fokus, ringkasan sesi (TASK-P083, kelompok S, mockup 20) `[Verified]`
- `arch/6.51.md`: Catatan baru dan ubah catatan (TASK-P093, mockup 22; FR-P030) `[Verified]`
- `arch/6.52.md`: Tracker belajar (TASK-P095, mockup 24; FR-P031) `[Verified]`
- `arch/6.53.md`: Pengaturan selaras mockup 25 (TASK-P083 kelompok P; FR-P051) `[Verified]`
- `arch/6.54.md`: Tidur dan istirahat selaras mockup 26 (TASK-P083 kelompok T; SCR-P31, FR-P025, FR-P026) `[
- `arch/6.55.md`: Notifikasi selaras mockup 27 (TASK-P083 kelompok N; SCR-P33, FR-P027) `[Verified]`
- `arch/6.56.md`: Dialog bentrok jam tidur selaras mockup 28 (TASK-P083 kelompok K; SCR-P32, FR-P026) `[Veri
- `arch/6.57.md`: Onboarding didesain ulang (TASK-P083 kelompok O, ulang; SCR-P02) `[Verified: tampilan diko
- `arch/6.58.md`: Masuk dan Daftar selaras mockup 5 dan 6 (TASK-P083 kelompok X; SCR-P03, SCR-P04, FR-P001) 
- `arch/6.59.md`: Penyiapan selaras mockup 7 (TASK-P083 kelompok O, ulang; SCR-P07) `[Verified: dikonfirmasi
- `arch/6.60.md`: Lampiran, sisi data (TASK-P100; FR-P032, OQ-P81) `[Unverified: kode dan tes ditulis 2026-1
- `arch/6.61.md`: Catatan tidur, sisi data (TASK-P122; FR-P035, OQ-P99a, OQ-P115a) `[Unverified: kode dan te
- `arch/6.62.md`: Catatan tidur, sambungan ke statistik (TASK-P123; FR-P033, FR-P035) `[Unverified: kode dan
- `arch/6.63.md`: Kartu catat tidur (TASK-P124; FR-P035, mockup Kartu catat tidur) `[Unverified: kode dan te
- `arch/6.64.md`: Riwayat bentrok jam tidur (TASK-P125; FR-P026, OQ-P117) `[Unverified: kode dan tes ditulis
- `arch/6.65.md`: Penilaian Eisenhower di data (TASK-P131; FR-P040, FR-P040a, FR-P040b) `[Unverified: kode d
- `arch/6.66.md`: Cara menilai prioritas disimpan (TASK-P132; FR-P040a) `[Unverified: kode dan tes ditulis 2
- `arch/6.67.md`: Kanban: seret kartu antar kolom (TASK-P134; FR-P041) `[Unverified: kode dan tes ditulis 20
- `arch/6.68.md`: Tema warna (rencana; FR-P036, TASK-P136 s.d. P143) `[Unverified: P140 ditulis 2026-12-19, 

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

**Pengingat layar penuh dan tombol (2026-12-17, mockup 29 dan 30, OQ-P92).** Izin tambahan `USE_FULL_SCREEN_INTENT`. `MainActivity` tampil di atas layar kunci hanya bila dibuka dari notifikasi saat terkunci (kanal `relaxplan/lock_screen`); rute `/reminder/:id`. Tombol Selesai dan Tunda membuka aplikasi (tanpa proses latar).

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
- **Layar:** `DeleteAccountScreen` (`features/auth/ui`, rute `AppRoutes.deleteAccount`, SCR-P20): peringatan (akun dipakai di semua produk Relaxboss), kolom "Ketik hapus untuk melanjutkan" (`AppConstants.deleteAccountConfirmWord`, tanpa membedakan huruf besar atau kecil; `AuthValidator.isDeleteConfirmed`) dan kolom kata sandi; tombol berwarna `danger` baru aktif bila keduanya terisi. Galat `password` tampil di bawah kolom sandi, galat `account` dan galat lain sebagai kartu `ErrorAlert`. Rute ini berupa layar (bukan sheet) agar hilang sendiri saat sesi berakhir. Sejak TASK-P110 layar ini berupa dialog (`CustomTransitionPage` tembus pandang di rute yang sama).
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

### 6.75 Seri "ini dan seterusnya" (TASK-P163b) `[belum diuji]`

Acara: `EventReminderRepository.endBefore` memotong `until`; `splitSeries` memotong lalu membuat baris baru dalam satu transaksi (`features/events/data/event_series.dart`). `repeat_rule` mendapat kunci opsional `day` (jangkar tanggal bulanan atau tahunan pada seri pecahan). Tugas: memindah tenggat saja menyimpan kunci `start` dan `slot` (tanggal asli kemunculan), sehingga seri tidak bergeser; kemunculan berikutnya tanpa `slot`.

### 6.74 Mode pengulangan bawaan (TASK-P161c) `[belum diuji di perangkat]`

Seri acara sederhana (ADR-P21 butir 1) memakai `matchDateTimeComponents`: satu alarm per selisih (mingguan: per hari), kunci `event:<id>:rep:<hari|0>:<offset|day>:<n>`. Plugin menghitung bunyi pertama dari waktu sekarang, bukan tanggal awal, jadi seri hanya memakai mode ini bila tidak ada waktu cocok sebelum kemunculan pertamanya; selain itu tetap diperluas, lalu beralih saat aplikasi dibuka setelah syarat terpenuhi. Alarm berulang dibatalkan walau waktu tercatatnya sudah lewat; bunyi yang terlewat (maksimal 30 hari) dicatat ke Kotak Notifikasi.

### 6.73 Tugas berulang (TASK-P161b) `[belum diuji di perangkat]`

Kolom Drift `tasks.repeat_rule` (skema 14; kursor sinkron dibuang). `TaskRepository.setStatus` ke Selesai membuat tugas berikutnya dalam transaksi yang sama; batal Selesai membuang lanjutan yang belum disentuh. JSON membawa `start` (tanggal awal seri) dan `from` (ID tugas sebelumnya, mencegah ganda). Kemunculan yang sudah lewat dilompati; subtugas dan lampiran tidak disalin (OQ-P161).

### 6.72 Pengulangan acara (TASK-P161a) `[belum diuji di perangkat]`

`core/notifications/repeat_rule.dart`: `repeat_rule` = JSON `{"freq":"daily|weekly|monthly|yearly","weekdays":[1..7],"until":"YYYY-MM-DD","count":n}`, hanya `freq` wajib. Kemunculan dihitung dari tanggal awal (ADR-P20). `ReminderPlanner`: seri berakhir diperluas seluruhnya (dalam jatah 200), seri tanpa akhir N kemunculan berikutnya; kunci `event:<id>:<tanggal>:...`. Mode bawaan plugin belum dipakai (TASK-P161c).

### 6.71 Penyegaran penuh pengingat hanya bila perlu (TASK-P162) `[belum diuji di perangkat]`

Menggantikan aturan 6.14 "penuh pada putaran pertama setiap proses". `MainActivity` (kanal `relaxplan/reminder_refresh`) memasang alarm penanda setelah penyegaran penuh berhasil. Putaran pertama proses penuh hanya bila penanda hilang atau umurnya >= 24 jam; `force` dan perubahan zona waktu tetap penuh, dan zona waktu kini ikut sidik jari pengingat (satu kali jadwal ulang semua setelah pembaruan). `[Assumption]` Hentikan paksa (termasuk oleh MIUI) membuang penanda bersama alarm lain. Alarm tepat yang dicabut lalu diberikan lagi tanpa aplikasi dibuka dapat baru pulih setelah 24 jam.

### 6.70 Pengingat acara di mobile (TASK-P159) `[belum diuji]`

Drift `event_reminders` (skema 13; kursor sinkron dibuang saat migrasi), entitas `event_reminder`, `features/events/{data,state}`. `ReminderPlanner` menerima `events`: bawaan 30 dan 0 menit (seharian H-1 dan hari H 09.00), tanpa jendela 30 hari, berbagi jatah 200 alarm dengan tugas menurut waktu terdekat. Saluran dan jenis Kotak Notifikasi baru `event` (hanya tampil di tab Semua), payload `event:<id>`, tanpa tombol aksi. `repeat_rule` disimpan tetapi belum dipakai (TASK-P161). TASK-P160: rute `/events` (`features/events/ui`, dari Pengaturan); ketukan notifikasi dan entri Kotak Notifikasi acara membuka daftar itu.

### 6.69 Pengulangan notifikasi bawaan plugin (TASK-P157, hasil baca sumber) `[Verified: sumber flutter_local_notifications 23.0.4, Android; belum diuji di perangkat]`

- Plugin hanya punya empat mode ulang lewat `matchDateTimeComponents`: `time` (harian), `dayOfWeekAndTime` (satu hari per notifikasi), `dayOfMonthAndTime`, dan `dateAndTime`. Tidak ada interval, tanggal akhir, jumlah kali, atau pengecualian.
- Bulanan mencari hari berikutnya yang tanggalnya sama persis, jadi tanggal 29 s.d. 31 **dilewati** pada bulan yang lebih pendek; tahunan 29 Februari hanya jatuh di tahun kabisat. Ini bertentangan dengan ADR-P20 (jatuh ke hari terakhir bulan).
- Selisih dalam hari (mis. H-1) tidak bisa dinyatakan untuk bulanan dan tahunan karena tanggalnya bergeser; selisih menit yang melewati tengah malam menggeser hari dalam minggu.
- Alarm berulang berbunyi tanpa kode aplikasi, sedangkan Kotak Notifikasi dicatat saat penjadwalan (6.30), jadi tiap kemunculan tidak tercatat.
- Akibat: mode bawaan tidak memenuhi FR-P056 (akhir, interval) dan ADR-P20. Rancangan yang mengikuti: aturan diperluas menjadi kemunculan di dalam jendela alarm (6.3). Hasil uji mode bawaan ada di bullet berikutnya.
- **Hasil ukur beban** `[Verified: uji perangkat 2026-12-21, Redmi Note 10S M2101K7BNY, Android 13; mode build tidak dicatat]`: menjadwalkan 50 alarm 2,4 dtk, 200 alarm 14,6 dtk, 300 alarm 18,7 dtk (sekitar 48 sampai 73 ms per alarm); membatalkan semuanya 0,1 sampai 0,5 dtk. Per-alarm tidak naik jelas dari 50 ke 300. Kode plugin tidak memakai thread latar dan menulis ulang seluruh cache tiap panggilan (6.16), jadi pekerjaan kemungkinan besar di thread utama `[Unverified: belum diprofil]`.
- **Hasil uji mode bawaan** `[Verified: uji perangkat 2026-12-21, Redmi Note 10S, Android 13, alarm tepat aktif; mode build serta pengaturan hemat baterai dan mulai otomatis tidak dicatat]`: keempat mode (harian, mingguan, bulanan, tahunan) berbunyi pada waktu target, tetap terdaftar di `pendingNotificationRequests` setelah berbunyi, dan satu notifikasi harian tetap berbunyi setelah HP direstart tanpa membuka aplikasi. Mode bawaan andal untuk seri yang bisa dinyatakannya dan hemat jatah (1 alarm per seri); yang menolaknya hanya aturan produk (ADR-P20, akhir, interval, selisih hari). Keputusan sementara: P161 memakai perluasan kemunculan; mode bawaan untuk seri sederhana ditunda (TL-P46) karena dua jalur menggandakan uji.
- Dampak `[Assumption]` (ambang: di atas 8 dtk tidak aman): penyegaran penuh 200 alarm tidak aman di HP kelas ini. Usul (OQ-P156): horizon kemunculan pengulangan lebih pendek dari 30 hari (mis. 14 hari), dan TL-P24 (penyegaran penuh hanya bila perlu) dikerjakan sebelum pengulangan.

## 12. Anggaran Dependency

| Paket | Alasan satu kalimat | Status |
|---|---|---|
| `flutter_riverpod` | State dan injeksi dependensi sederhana | Terpasang (TASK-P004) |
| `go_router` | Navigasi deklaratif dan buka rute dari notifikasi | Terpasang (TASK-P004) |
| `flutter_localizations` (SDK) | Teks komponen Material berbahasa Indonesia | Terpasang (TASK-P004) |
| `dio` | Interceptor token, versi, dan pemetaan galat | Terpasang (TASK-P020) |
| `flutter_secure_storage` | Token di Keystore | Terpasang (TASK-P020) |
| `package_info_plus` | Header `X-App-Version` | Terpasang (TASK-P020) |
| `url_launcher` | Buka tautan lampiran di browser (`LaunchMode.externalApplication`, hanya http dan https, atas ketukan pengguna); nanti `tel:` dan toko | Terpasang (TASK-P101d; manifest `<queries>` http dan https) |
| `lucide_icons_flutter` | Satu set ikon | Terpasang (TASK-P032; semua ikon lewat `core/theme/rb_icons.dart`) |
| `shared_preferences` | Penanda ringan dan cache kontak bantuan | Terpasang (TASK-P041: penanda Penyiapan dan izin; nomor versi ditulis dari tag repo flutter/packages, pub.dev tidak terjangkau) |
| `flutter_animate` | Gerak komponen, Dart murni | Belum |
| `flutter_svg` (`^2.2.0`) | Menggambar ilustrasi SVG yang warnanya mengikuti tema (`ThemedSvg`, `assets/illustrations/`); tanpa Lottie atau Rive | Ditambahkan (TASK-P151; belum diresolusi, jalankan `flutter pub get` dan commit `pubspec.lock`) |
| `wakelock_plus` (`^1.3.0`) | Layar tetap menyala selama timer Fokus berjalan (FR-P053); dipakai lewat `FocusWakelock` dan `focusWakelockProvider` (`features/focus/state/focus_wakelock.dart`), kegagalan plugin diabaikan | Ditambahkan (TASK-P147; belum diresolusi, jalankan `flutter pub get` dan commit `pubspec.lock`) |
| `share_plus` (`^11.0.0`) | Sheet bagikan sistem untuk gambar kartu rekap (FR-P054), lewat `RecapImageService` (`features/stats/data/recap_image_service.dart`); gambar dari memori, tanpa berkas buatan aplikasi | Ditambahkan (TASK-P148; belum diresolusi, jalankan `flutter pub get`) |
| `gal` (`^2.3.1`) | Simpan gambar kartu rekap ke galeri (FR-P054), lewat `RecapImageService` | Ditambahkan (TASK-P148; belum diresolusi; izin `WRITE_EXTERNAL_STORAGE` `maxSdkVersion` 28 dideklarasikan, OQ-P152c) |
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
| ADR-P19 | **Diputuskan 2026-12-21 (founder):** pengingat acara memakai notifikasi lokal dan tabel sendiri (Schema ENT-P13), terpisah dari tugas, **disinkron ke server** (outbox seperti tugas) dan dikerjakan sebelum rilis; tanpa push server, scheduler, atau queue Laravel. Pengulangan (acara dan tugas) lewat jalur risiko terkecil: spike perangkat TASK-P157, lalu pengingat tanpa pengulangan, lalu pengulangan | Sejalan RULE-P032, RULE-P060, dan NFR-P05; tabel sendiri menghindari penyaringan acara di progres, statistik, Eisenhower, Kanban, dan AI | Hasil spike menentukan desain pengulangan. Beralih ke push server berarti FCM, token perangkat, dan privasi baru; butuh OQ dan perubahan PRD |
| ADR-P21 | **Diputuskan 2026-12-23 (founder), dikerjakan di TASK-P161:** pengulangan memakai cara gabungan. (1) Pengulangan bawaan plugin bila aturan bisa dinyatakan (tanpa akhir, interval 1, bulanan tanggal 1 s.d. 28, bukan 29 Februari, selisih tidak melewati batas bulan atau tahun); (2) seri berakhir: semua kemunculan dijadwalkan sekaligus; (3) sisanya: N kemunculan berikutnya (usul harian 7, mingguan 8, bulanan 6, tahunan 2; `[Assumption]`, belum diuji). Tanpa workmanager atau push (RULE-P060, NFR-P07). Kotak Notifikasi menghitung kemunculan seri saat aplikasi dibuka | Pengingat tetap berbunyi tanpa aplikasi dibuka untuk sebagian besar kasus | Dua jalur kode, uji berlipat. Hentikan paksa atau pembersih sistem tetap dapat membuang alarm sampai aplikasi dibuka |
| ADR-P20 | **Diputuskan 2026-12-21 (founder mendelegasikan ke rekomendasi asisten) `[Assumption]`, ubah bila tidak cocok:** aturan pengulangan dihitung dari tanggal awal, bukan dari kemunculan sebelumnya; bulanan pada tanggal 29 s.d. 31 jatuh pada hari terakhir bulan yang lebih pendek, tahunan 29 Februari jatuh pada 28 Februari di tahun biasa; ubah dan hapus mendukung "semua" dan "ini dan seterusnya" (aturan lama dipotong sehari sebelumnya, lalu dibuat aturan baru); "hanya yang ini" ditunda (TL-P45); tugas berulang membuat kemunculan berikutnya saat diselesaikan | Melewati bulan pendek tanpa pengingat membuat pengingat hilang diam-diam; dihitung dari tanggal awal menjaga 31 Maret tetap 31 Maret setelah Februari; "hanya yang ini" butuh data pengecualian dan memperberat sinkron | Snack "Batalkan" saat menyelesaikan tugas berulang harus ikut membatalkan kemunculan yang baru dibuat |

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

