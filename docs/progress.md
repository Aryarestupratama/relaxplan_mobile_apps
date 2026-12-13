# Relaxplan Mobile - Progress
Version: 3.57 | Status: Living document | Last updated: 2026-12-13
Owner: Founder (solo developer)

Dokumen ini dibaca pertama setiap mulai bekerja (RULE-P001). Perbarui di akhir setiap task atau sesi (RULE-P005). Dokumen ini sengaja ringkas. Detail lama (Catatan Teknis per task, keputusan, hasil verifikasi, dan Log Sesi sampai 2026-12-12) ada di `docs/archive/progress-arsip-2026-12-12.md`; baca hanya bila perlu menelusuri keputusan lama. Detail rancangan ada di Architecture bagian 6.

---

## 1. Status Proyek

| Hal | Status terbaru |
|---|---|
| Tahap | **Fase 1 selesai dibangun** (TASK-P001 s.d. P063 Done, kecuali TASK-P062). Fase 2 disusun di Task Board (bagian 3). TASK-P070, P071, P075, P076, dan **P077 (pengingat tidur, SCR-P31, jam tidur di Penyiapan) Done** (P077 dikonfirmasi founder 2026-12-13: `analyze` (setelah perbaikan lint di `sleep_saver.dart`), `test`, dan uji manual lolos). **TASK-P079 (Kotak Notifikasi lokal, SCR-P33) Done** (`analyze`, `test`, dan uji manual lolos; dikonfirmasi founder 2026-12-13). **TASK-P080 (Pencarian tugas, SCR-P34) Done** (dikonfirmasi founder 2026-12-13). **TASK-P072 (navigasi bawah dan blok waktu di formulir tugas) Done** (dikonfirmasi founder 2026-12-13: tes dan uji manual lolos; hasil per butir tidak dirinci). **TASK-P073 (Jadwal minggu SCR-P24 dan pilih tampilan SCR-P26) Done** (dikonfirmasi founder 2026-12-13: `analyze` bersih, `test` lulus kecuali `reminder_scale_test` yang melewati batas waktu 5000 ms pada suite penuh (5406 ms; tidak terkait P073, lihat Catatan Teknis), dan uji manual lolos; hasil per butir tidak dirinci). |
| Identitas | Paket Dart `relaxplan`; ID aplikasi `id.my.relaxboss.relaxplan`; nama "Relaxplan" dipakai (OQ-P9); Android dulu. |
| Berikutnya | **TASK-P074** (Next; belum dikerjakan). Alasan: lanjutan langsung dari Jadwal minggu (bulan dan deteksi bentrok memakai agenda dan blok P073) dan membuka blokir P078 (dialog bentrok jam tidur butuh P074 dan P077). |
| Pemblokir | Tidak ada yang menahan TASK-P074. OQ-P36 dan OQ-P41 (asumsi P073, belum dikoreksi founder) sebaiknya dilihat (bentrok memakai aturan jam blok). OQ-P35 harus diputuskan sebelum task tautan RelaxMate. OQ-P14 menahan TASK-P062. |
| Keputusan terbaru | 2026-12-13 (founder): **navigasi bawah mengikuti desain Stitch** (OQ-DP2): Beranda, Jadwal, "+", Fokus, Catatan. 2026-12-12 (founder): **rilis menunggu semua fitur, tanpa rilis bertahap** (OQ-P28; 4 slide Onboarding dipertahankan; Fase 3 dan 4 tetap dikerjakan sebelum rilis). OQ-P5 **tidak** (teks tugas tidak melewati `CrisisDetector`; RULE-P047 tidak berlaku). OQ-P27 kontak asli Healing119.id dipakai (RULE-P008 dirapikan); nomor tetap dicoba ditelepon sebelum rilis. OQ-P21 aman untuk sekarang, halaman web `/privasi` dan `/ketentuan` tidak diubah. OQ-P14 ditunda: teks Privasi dan toko tidak boleh mengklaim enkripsi data tugas. |
| Alur kerja | Kerja di `main`, commit lalu push, pesan commit bahasa Inggris. Docs di `docs/` ikut di-commit. Manual test wajib; tanpa CI. Setelah sebuah task Done, asisten menetapkan sendiri `Next` beserta alasannya. |
| Versi dokumen | PRD 0.7, Architecture 0.66, Schema 0.18, Design 0.30, Rules 0.2, progress 3.57, TODO-LATER 0.19. Web: Architecture 1.91, Schema 1.24, progress 2.06. |

> Task yang butuh uji manual atau konfirmasi founder tidak dianggap terverifikasi hanya karena catatannya sudah ditulis.

---

## 2. Roadmap

Tanggal belum ditetapkan. **Rilis hanya sekali, setelah semua fitur selesai** (keputusan 2026-12-12).

| Milestone | Isi | Task |
|---|---|---|
| P0 s.d. P1f | Fase 1: persiapan, backend, akun, tugas, pengingat, Bagi dengan AI, Pengaturan, audit | TASK-P001 s.d. P061 (Done) |
| P2a | Backend Fase 2 | TASK-P070 |
| P2b | Jadwal, Pomodoro, tidur, Notifikasi, pencarian, uji | TASK-P071 s.d. P082 |
| Fase 3 dan 4 | Catatan, lampiran, statistik, kategori kustom; Eisenhower dan Kanban | Disusun saat Fase 2 mendekati selesai |
| Rilis | Persiapan rilis (satu kali, semua fitur) | TASK-P062 |

---

## 3. Task Board

Status: `Next`, `Todo`, `Doing`, `Done`, `Blocked`. Satu task `Doing` pada satu waktu (RULE-P002). Task backend (`TASK-P01x`, `TASK-P07x`) dikerjakan di repo web dan mengikuti Rules web. Rincian hasil tiap task Done ada di arsip.

### Fase 1 (semua Done kecuali P062)

| ID | Task | Status |
|---|---|---|
| TASK-P001 | Repo, project Flutter, docs | Done |
| TASK-P002 | Cek nama "Relaxplan" | Done (periksa lagi di Play Console, P062) |
| TASK-P003 | Uji kelayakan pengingat (ADR-P15) | Done |
| TASK-P004 | Fondasi proyek (flavor, `AppConfig`, router, lint) | Done |
| TASK-P005 | Berkas Drift terbangkit di-commit | Done |
| TASK-P010 | Migration `relaxplan_*` Fase 1 | Done |
| TASK-P011 | `X-App-Id` dan token per aplikasi | Done |
| TASK-P012 | Sinkron server (pull, push) | Done |
| TASK-P013 | `POST /relaxplan/split` | Done |
| TASK-P014 | `AiFeature::Todo`, kunci, config, `limits.relaxplan` | Done |
| TASK-P015 | Doc Sync web (Architecture, Schema, progress, Postman) | Done (2026-12-12; commit web `96d78db`, perubahan OQ ikut di-commit bersama) |
| TASK-P016 | Pembersihan tombstone dan hapus akun | Done |
| TASK-P017 | `min_app_version` per aplikasi | Done |
| TASK-P018 | Prompt AI `todo-split` | Done |
| TASK-P020 | `ApiClient`, galat, token | Done |
| TASK-P021 | Daftar, verifikasi, masuk, keluar, lupa sandi | Done |
| TASK-P022 | Consent AI Relaxplan | Done |
| TASK-P023 | Cek versi minimum | Done |
| TASK-P024 | Hapus akun, teks Ketentuan dan Privasi | Done |
| TASK-P025 | Tema dan komponen dasar | Done |
| TASK-P026 | Rapikan fondasi | Done |
| TASK-P030 | Drift dan repository | Done |
| TASK-P031 | `SyncEngine` | Done |
| TASK-P032 | Tugas: tambah, ubah, selesaikan, hapus | Done |
| TASK-P033 | Detail tugas dan subtugas | Done |
| TASK-P034 | Beranda | Done |
| TASK-P035 | Onboarding dan status layar | Done |
| TASK-P036 | Aksesibilitas dasar | Done |
| TASK-P040 | Penjadwal pengingat lokal | Done |
| TASK-P041 | Penyiapan izin dan panduan baterai | Done |
| TASK-P042 | Uji skala pengingat | Done |
| TASK-P050 | Formulir Bagi dengan AI | Done |
| TASK-P051 | Pratinjau yang dapat diedit | Done |
| TASK-P052 | Terapkan, Batalkan, kuota, 429 ramah | Done |
| TASK-P053 | Pengaturan dasar | Done |
| TASK-P054 | Kontak bantuan | Done |
| TASK-P060 | Audit privasi dan izin manifest | Done |
| TASK-P061 | Uji pengingat di perangkat nyata | Done |
| TASK-P063 | Judul netral di notifikasi | Done |
| TASK-P062 | Persiapan rilis (keystore di luar repo, formulir keamanan data, kebijakan toko; ukuran unduhan nyata, nama di Play Console, nomor kontak bantuan ditelepon, naik ke `1.0.0`) | Todo, **paling akhir** (rilis menunggu semua fitur; OQ-P14 dan OQ-P21c ditinjau di sini) |

### Fase 2 - Waktu dan istirahat

Rujukan: PRD Fase 2 (FR-P021 s.d. P027, FR-P050), Schema ENT-P07 dan ENT-L04, Architecture 6.4, Design SCR-P24 s.d. P34. Tiap task kecil dan bisa diuji sendiri; rincian tambahan ditulis di Architecture saat dikerjakan.

| ID | Task | Status |
|---|---|---|
| TASK-P070 | **Backend (repo web):** migration dan sinkron Fase 2: `start_time` dan `end_time` di tugas, tabel `relaxplan_focus_sessions` (ENT-P07), kolom Pomodoro di `relaxplan_settings` (kolom tidur sudah ada sejak P010); entitas `focus_session` diterima di push dan pull; Postman dan docs web | Done (uji Postman dan uji manual lolos semua, dikonfirmasi founder 2026-12-12; hasil per butir tidak dirinci; sudah di-commit dan di-push) |
| TASK-P071 | Mobile: Drift (skema 4) dan `SyncEngine` untuk jam tugas, `focus_sessions`, pengaturan tidur dan Pomodoro | Done (`build_runner`, `analyze`, `test`, migrasi dari skema 3, dan sinkron lolos; dikonfirmasi founder 2026-12-12 setelah perbaikan `settings_screen_test.dart`; rincian di Architecture 6.26) |
| TASK-P072 | Navigasi bawah (CMP-P06: Beranda, Jadwal, "+", Fokus, Catatan; OQ-DP2) dan jam mulai atau selesai di formulir tugas. Jadwal membuka layar Tugas sampai P073; Catatan menampilkan "Segera hadir" sampai Fase 3 | Done (tes dan uji manual lolos; dikonfirmasi founder 2026-12-13; hasil per butir tidak dirinci; rincian di Architecture 6.32) |
| TASK-P073 | Jadwal: minggu (SCR-P24) dan pilih tampilan (SCR-P26) | Done (`analyze`, `test`, dan uji manual lolos; dikonfirmasi founder 2026-12-13; `reminder_scale_test` melewati batas waktu pada suite penuh, tidak terkait; hasil per butir tidak dirinci; rincian di Architecture 6.33) |
| TASK-P074 | Jadwal: bulan (SCR-P25) dan deteksi bentrok (FR-P022); bentrok di pratinjau AI (SCR-P15) | **Next** |
| TASK-P075 | Pomodoro: siap mulai, timer berjalan, ringkasan sesi, notifikasi saat berakhir, saluran `focus` (SCR-P27, P28, P30; FR-P023) | Done (`analyze`, `test`, dan uji manual lolos; dikonfirmasi founder 2026-12-12; rincian di Architecture 6.27) |
| TASK-P076 | Jeda dan pengingat istirahat (SCR-P29; FR-P024); siklus dan istirahat panjang; pengaturan "Fokus dan jeda" (OQ-P37) | Done (`analyze`, `test`, dan uji manual lolos; dikonfirmasi founder 2026-12-13; rincian di Architecture 6.28) |
| TASK-P077 | Pengaturan tidur dan istirahat, pengingat tidur dan afirmasi tanpa suara, saluran `sleep` dan `sleep_affirmation`, `LifestyleNote`, jam tidur di Penyiapan (SCR-P31, SCR-P07; FR-P025, FR-P050); tinjau ulang batas 200 pengingat (OQ-AP5) | Done (`analyze`, `test`, dan uji manual lolos; dikonfirmasi founder 2026-12-13; rincian di Architecture 6.29) |
| TASK-P078 | Dialog bentrok jam tidur (SCR-P32; FR-P026) | Todo |
| TASK-P079 | Kotak Notifikasi lokal 30 hari dengan Tunda dan Hapus (SCR-P33; ENT-L04; FR-P027) | Done (`analyze`, `test`, dan uji manual lolos; dikonfirmasi founder 2026-12-13; rincian di Architecture 6.30) |
| TASK-P080 | Pencarian tugas (SCR-P34; FR-P027) | Done (dikonfirmasi founder 2026-12-13; hasil per butir tidak dirinci; rincian di Architecture 6.31) |
| TASK-P081 | Tautan ke RelaxMate (PRD Fase 2) | Blocked (OQ-P35) |
| TASK-P082 | Uji Fase 2: pengingat tidur dan Pomodoro di perangkat nyata, `privacy_audit`, aksesibilitas layar baru | Todo |

Urutan dan ketergantungan: P070 → P071 → P072 → P073 → P074. P075 dan P076 butuh P071 (P076 juga memakai layar Fokus P075); P077 butuh P071; P078 butuh P074 dan P077; P079 dan P080 butuh P071; P082 paling akhir di Fase 2. P081 menunggu OQ-P35. Selain itu, Fase 1: P062 butuh P017 (Done); di hosting isi `RELAXPLAN_MIN_APP_VERSION` dan jalankan `config:cache` ulang setelah deploy.

---

## 4. Pertanyaan Terbuka

| ID | Pertanyaan | Memblokir | Status |
|---|---|---|---|
| OQ-P36 | Aturan Fase 2 di server yang ditulis asisten karena PRD dan Schema diam: (a) blok jam tugas tidak melewati tengah malam (`end_time` setelah `start_time` pada hari `due_date`); (b) sesi fokus hanya disinkron setelah berakhir (`ended_at` wajib; timer berjalan hanya lokal); (c) `planned_seconds` 1..86400 dan `actual_seconds` 0..86400 (`relaxplan.focus_max_seconds`). Usulan: diterima; bila tidak, ubah lewat task web kecil (mis. `ended_at` nullable atau blok lintas tengah malam) | Tidak memblokir (TASK-P071 sudah mengikuti usulan (b) dan (c) di klien; sebaiknya diputuskan sebelum P075) | Open |
| OQ-P41 | Jadwal minggu (TASK-P073) `[Assumption]`: (a) pilih tampilan berisi Minggu dan Daftar tugas (Bulan menyusul di P074; Eisenhower dan Kanban di Fase 4); tampilan disimpan di URL dan tidak diingat antar kunjungan (TL-P38); (b) minggu dimulai Senin; (c) timeline berupa daftar berurutan dengan jam mulai di kiri, bukan kisi jam (TL-P39); (d) tugas tanpa jam mulai (termasuk hasil AI) tampil di "Tanpa jam tertentu"; (e) titik di strip = jumlah tugas semua status, maks. 3; (f) "Lihat semua" di Beranda dan "Lihat tugas" setelah Terapkan AI membuka tampilan Daftar; (g) chip "Dari AI" juga tampil di kartu tugas lain. Usulan: diterima | Tidak memblokir | Diputuskan sementara, ubah bila tidak cocok |
| OQ-P40 | Navigasi bawah (TASK-P072) `[Assumption]`: (a) bar hanya tampil di empat layar tab (Beranda, Jadwal, Fokus, Catatan); layar lain dibuka di atasnya dan menutup bar; (b) tab Fokus menampilkan layar Fokus dengan bar tetap tampil (Architecture 6.27 semula menulis imersif, karena navigasi belum ada); (c) Jadwal membuka layar Tugas dan Catatan menampilkan "Segera hadir" sampai TASK-P073 dan Fase 3; (d) tombol "Tambah tugas" mengambang di Beranda dan Tugas serta ikon timer di bar atas Beranda dihapus; (e) tombol putar kecil di `TaskCard` (CMP-P03) tidak dikerjakan di P072 karena tidak ada di Task Board; usulan: dikerjakan di P073 atau task kecil sendiri sebelum P082. Usulan: diterima | Tidak memblokir | Diputuskan sementara, ubah bila tidak cocok |
| OQ-P38 | Kotak Notifikasi (TASK-P079) `[Assumption]`: (a) baris dicatat saat pengingat **dijadwalkan** dan tampil setelah waktunya, bukan saat benar-benar berbunyi (tidak ada kait tanpa proses latar belakang); (b) pengingat sebelum P079 tanpa riwayat; (c) notifikasi akhir Fokus tidak masuk; (d) pilihan Tunda 10 menit, 1 jam, besok 09.00; (e) aksi berupa tombol, bukan geser (TL-P35). Usulan: diterima | Tidak memblokir | Diputuskan sementara, ubah bila tidak cocok |
| OQ-P39 | Pencarian (TASK-P080) `[Assumption]`: (a) mencari judul, deskripsi, dan nama subtugas, bukan kategori atau tanggal; (b) semua kata harus ada; (c) tugas selesai ikut tampil; (d) dari layar Tugas terfilter tetap mencari semua tugas. Usulan: diterima | Tidak memblokir | Diputuskan sementara, ubah bila tidak cocok |
| OQ-P37 | Durasi Pomodoro belum punya layar pengaturan. Diputuskan sementara memakai usulan (2026-12-12): baris "Fokus dan jeda" di Pengaturan sebagai bagian TASK-P076; batas nilai sama dengan validasi server | Tidak memblokir | Diputuskan sementara, dikerjakan di TASK-P076 (Done, 2026-12-13) |
| OQ-P35 | PRD bagian 5 menyebut "tautan ke RelaxMate" di Fase 2, tetapi FR-P042 dan SCR-P46 (Hubungkan Relaxmate) berada di Fase 4. Apakah tautan dibuat di Fase 2 (ringan) atau ikut Fase 4? | TASK-P081 | Open |
| OQ-P14 | Apakah hosting punya enkripsi disk atau cadangan terenkripsi? Sampai jelas, teks Privasi dan toko tidak boleh mengklaim data tugas terenkripsi (RULE-P049) | TASK-P062 | **Ditunda** (2026-12-12) |
| OQ-P21 | Teks Ketentuan dan Privasi di aplikasi adalah draf asisten. 2026-12-12: (a) diterima untuk sekarang, (b) halaman web `/privasi` dan `/ketentuan` tidak ditambah Relaxplan; (c) bagian AI dan klaim lain ditinjau ulang di TASK-P062 (RULE-P049) | TASK-P062 | Diputuskan sementara, tidak memblokir |
| OQ-P33 | Batas waktu AI: server dapat memakai sampai sekitar 40 detik (20 detik per percobaan, model utama lalu cadangan); klien menunggu 50 detik. Usulan: task web kecil untuk batas total 20 detik, klien kembali 25 detik | Tidak memblokir | Open (menunggu keputusan) |
| OQ-P34 | `minutes_per_day`: `/split` menerima 1..1440, mutasi `plan` hanya 15..720; klien memotong nilai baris rencana. Usulan: lebarkan aturan rencana di web ke 1..1440 (task web kecil) atau sempitkan `/split` | Tidak memblokir | Open (menunggu keputusan) |
| OQ-P32 | Prompt `todo` ditulis asisten padahal RULE-036 web dan RULE-P036 menyebut prompt milik founder. Dijalankan sebagai pengecualian (pilihan b); teks aturan belum diubah | Tidak memblokir | Open |
| OQ-P16 | Keluar dan 401 menghapus data lokal; antrean yang belum terkirim hilang pada 401 | Tidak memblokir | Open |
| OQ-P18 | Server tidak membatasi jumlah baris Relaxplan per pengguna. Usulan: tunda sampai ada data pemakaian | TASK-P062 (rilis) | Open |
| OQ-P19 | Kursor tidak berlaku (410 atau 422): klien tidak menghapus baris lokal yang tak muncul lagi | Tidak memblokir | Open |
| OQ-P20 | Data pull tidak memuat `created_at` (memengaruhi urutan "waktu dibuat" lintas perangkat) | Tidak memblokir | Open |
| OQ-P24 | Jam pengingat untuk tenggat tanpa jam: sementara 09.00 (hari sebelum dan hari-H) | Tidak memblokir | Open |
| OQ-P25 | Ubah profil: tidak ada `PATCH /me`; profil hanya baca | Tidak memblokir | Open |
| OQ-P26 | "Bantuan dan umpan balik" belum punya tujuan; barisnya tidak dibuat | Tidak memblokir | Open |
| OQ-P11 | Bawaan saklar "sembunyikan judul" di notifikasi (PRD) | Tidak memblokir | Open |

Ditutup 2026-12-13: **OQ-DP2** (navigasi bawah mengikuti desain Stitch: Beranda, Jadwal, "+", Fokus, Catatan). Ditutup 2026-12-12: **OQ-P5** (tidak melewati `CrisisDetector`), **OQ-P27** (kontak asli dipakai), **OQ-P28** (tanpa rilis bertahap; 4 slide Onboarding dipertahankan sampai fitur Fase 2 ada). Ditutup sebelumnya: OQ-P1, P2, P3, P6, P9, P12, P13, P15, P17, P23, P29, P30, P31, OQ-S1; OQ-AP2 sampai AP5. Alasan lengkap ada di PRD dan di arsip.

---

## 5. Catatan Teknis (yang masih berlaku)

- Flavor dev: `flutter run --flavor dev -t lib/main_dev.dart --dart-define=API_BASE_URL=http://10.0.2.2:8000`. Pemeriksaan format di Windows: `dart format --output=none --set-exit-if-changed lib test` (jangan dari root; path `build\` terlalu panjang).
- Sandbox asisten tidak punya Flutter dan Laravel: `pub get`, `analyze`, `test`, `migrate`, Postman, dan uji perangkat hanya dijalankan founder. Sandbox dapat memasang PHP CLI lewat `apt` (dipakai untuk `php -l` dan harness stub), tanpa vendor Laravel, dan Dart SDK dari conda-forge (paket `dart-sdk`) yang hanya cukup untuk `dart format` dan pemeriksaan sintaks (pub.dev tidak dapat diakses, jadi `pub get`, `analyze`, dan `test` tetap tidak bisa). Hasil per butir uji manual biasanya tidak dirinci.
- Tes `reminder_scale_test` (10.000 tugas) sempat melewati batas 5000 ms pada suite penuh; tidak terkait perubahan kode lain. Jalankan sendiri bila gagal.
- Pengingat: batas 200 alarm dalam jendela 30 hari (Architecture 6.16). Pengingat tidur (TASK-P077) mengambil jatah tetap paling banyak 28 alarm (14 hari x 2) lebih dulu; tugas mengisi sisanya, jadi kapasitas tugas menjadi 172 saat dua pengingat tidur menyala (Architecture 6.29).
- Kontak bantuan memakai nomor asli Healing119.id (RULE-P008); nomornya harus dicoba ditelepon sebelum rilis.
- APK universal `prodRelease` 65,2 MB (NFR-P04 menargetkan <= 40 MB); ukuran unduhan nyata dari AAB diukur di TASK-P062.
- Penandatanganan rilis masih memakai kunci debug sampai TASK-P062 (audit `--release` menandainya FAIL, sudah diketahui).
- Prompt `todo-split` (versi `2026-12-11.1`) ditulis asisten; judulnya memuat pokok tugas pendek. Sesuaikan bila nama rencana ditambahkan di depan judul.
- Teks consent, Ketentuan, dan Privasi adalah draf asisten (OQ-P21).

---

## 6. Log Sesi

| Tanggal | Ringkasan |
|---|---|
| 2026-12-13 | TASK-P073 **Done** atas konfirmasi founder (`flutter analyze` bersih; `flutter test`: 817 lulus, 1 gagal yaitu `reminder_scale_test` 5406 ms melewati batas 5000 ms pada suite penuh, sama seperti catatan lama dan tanpa hubungan dengan kode Jadwal; uji manual lolos, hasil per butir tidak dirinci); Architecture 6.33 menjadi `[Verified]`. Hanya dokumen yang diubah sesi ini. `Next`: TASK-P074, belum dikerjakan. |
| 2026-12-13 | TASK-P073 (perbaikan, masih **Doing**): `flutter analyze` menemukan 1 galat (`use_of_void_result` di `view_picker_sheet.dart`: `context.replace` bertipe `void` di go_router 18, jadi tidak dibungkus `unawaited`) dan 2 info `use_null_aware_elements` di `AppRoutes.tasksPath`; galat itu juga menggagalkan pemuatan beberapa berkas tes (hasil lain: 794 lulus). Perbaikan: panggilan `replace` tanpa `unawaited` (impor `dart:async` dibuang) dan sintaks `?categoryId`, `?view`. Belum dijalankan ulang di sandbox: `analyze`, `test`. |
| 2026-12-13 | TASK-P072 **Done** atas konfirmasi founder (tes dan uji manual lolos, hasil per butir tidak dirinci); Architecture 6.32 menjadi `[Verified]`. TASK-P073 dikerjakan, status **Doing** sampai founder mengonfirmasi uji. Baru: `ScheduleView`, `DayAgenda` (+ `TimeBlock`), `WeekData` (+ `WeekDay`), `weekDataProvider`, `ScheduleScreen` (memilih tampilan dari kueri `view`), `WeekScreen` (SCR-P24), `DayAgendaView`, `TimelineBlockRow`, `showViewPicker` dan `ViewPickerButton` (SCR-P26), `ScheduleLabels`, `WeekStrip` (CMP-P19, `shared/widgets`), `FloatingTime.addDays` dan `weekStart`, `AppRoutes.tasksPath(view:)`, ikon dan token `RbIcons.view*`, `RbSize.timelineTimeColumn`, `weekDot`, `weekDayPill`. Diubah: `router_provider` (`/tasks` membangun `ScheduleScreen`), `TasksScreen` (`extraActions`), `TaskMetaChips` (chip "Dari AI"), `home_screen` dan `split_screen` (membuka `?view=list`), `task_fixtures` (parameter `source`). Tanpa paket, izin, skema Drift, atau backend (repo web tidak berubah). Tes baru: `schedule_view_test`, `day_agenda_test`, `week_model_test`, `schedule_labels_test`, `week_strip_test`, `week_screen_test`; ditambah `floating_time_test`, `task_card_test`. Docs: Architecture 0.65 (6.33), Design 0.29, TODO-LATER 0.19 (TL-P38, P39), progress 3.56; OQ-P41 dicatat. `Next`: TASK-P074 sebagai antrean. Terverifikasi di sandbox: `dart format` (Dart 3.14.3) pada semua berkas yang disentuh dan 21 tes murni (shim `flutter_test`, stub Drift). **Belum**: `pub get`, `analyze`, `test` widget, build, uji perangkat. |
| 2026-12-13 | TASK-P072 dikerjakan, status **Doing** sampai founder mengonfirmasi uji. Baru: `NavTab`, `MainShell` (dipasang sebagai `ShellRoute` untuk `/`, `/tasks`, `/focus`, `/notes`), `AppBottomNavBar` dan `AppNavItem` (CMP-P06), `NotesScreen` ("Segera hadir"), token `RbSize.navBar*`, `RbShadow.navBar`, `RbIcons.nav*`; formulir tugas mendapat bagian "Blok waktu (opsional)" (jam mulai dan selesai, validasi mengikuti OQ-P36a), `TaskDraft.startTime` dan `endTime`, `TaskRepository.create` dan `update` menulis blok (update tidak lagi mempertahankan blok lama). Dihapus: tombol "Tambah tugas" mengambang di Beranda dan Tugas, ikon timer di bar atas Beranda; Tugas tanpa panah kembali bila menjadi tab. Tanpa paket, izin, skema Drift, atau backend. Tes: baru `nav_tab_test`, `app_bottom_nav_bar_test`, `main_shell_test`, `notes_screen_test`; diubah `tasks_screen_test` (FAB diganti membuka formulir lewat `openTaskForm`; grup blok waktu), `task_form_validation_test`, `task_repository_test` (tes "update tidak menyentuh blok" diganti), `task_fixtures`. Docs: Architecture 0.64 (6.32), Schema 0.18, Design 0.28, progress 3.55; OQ-P40 dicatat. `Next`: TASK-P073 sebagai antrean. Terverifikasi di sandbox: `dart format` (Dart 3.14.3, sintaks terurai) dan 12 pemeriksaan murni (validator blok, `NavTab`). **Belum**: `pub get`, `analyze`, `test`, `flutter build apk --debug`, uji perangkat; nama ikon Lucide (`house`, `notebookPen`) belum dikompilasi. |
| 2026-12-13 | TASK-P080 **Done** atas konfirmasi founder (commit `e8f7bb8` sudah di-push; hasil per butir tidak dirinci); Architecture 6.31 menjadi `[Verified]`. OQ-DP2 diputuskan: navigasi bawah mengikuti desain Stitch founder (Beranda, Jadwal, "+", Fokus, Catatan); dicatat di Design (CMP-P06). Perlakuan tab Jadwal dan Catatan sebelum layarnya ada adalah `[Assumption]`. Hanya dokumen yang diubah. `Next`: TASK-P072, belum dikerjakan. |
| 2026-12-13 | TASK-P080 dikerjakan, status **Doing** sampai founder mengonfirmasi uji. Baru: `TaskSearch`, `searchResultsProvider`, `SearchScreen` (SCR-P34, `/search`), `SearchResultList`, `SearchButton` di Beranda dan Tugas; `InputField.autofocus`. Tanpa paket, izin, skema Drift, atau backend. Tes: baru `task_search_test`, `search_screen_test`; diubah `home_screen_test`, `task_fixtures` (parameter `description`). Docs: Architecture 0.62 (6.31), Design 0.26, TODO-LATER 0.18 (TL-P37), progress 3.53; OQ-P39 dicatat. Belum ada `Next` (OQ-DP2). Terverifikasi di sandbox: `dart format` (Dart 3.14.3) dan 8 tes murni `task_search_test` dengan shim. **Belum**: `pub get`, `analyze`, `test` widget, build, uji perangkat. |
| 2026-12-13 | TASK-P079 **Done** atas konfirmasi founder (`flutter test` sempat gagal satu tes, `inbox_providers_test`, karena tesnya membaca provider tanpa pendengar di Riverpod 3; diperbaiki dengan `container.listen`, tanpa perubahan di `lib/`; setelah itu `analyze`, `test`, dan uji manual lolos, hasil per butir tidak dirinci); Architecture 6.30 menjadi `[Verified]`. Hanya dokumen yang diubah sesi ini. `Next`: TASK-P080, belum dikerjakan. |
| 2026-12-13 | TASK-P079 dikerjakan, status **Doing** sampai founder mengonfirmasi uji. Baru: tabel `inbox_notifications` (skema Drift 5, migrasi 4 ke 5), `ReminderInbox` (+ `InboxStamp`, `PendingSnooze`), `InboxRepository`, `InboxItem`, `SnoozeOption`, `InboxActions`, `InboxScreen` (SCR-P33, `/notifications`), `NotificationRow` (CMP-P23), `SnoozeSheet`, lonceng dengan lencana di Beranda. `ReminderScheduler` kini (opsional) mencatat pengingat ke inbox saat dijadwalkan, membuang yang batal, membuang riwayat >30 hari, serta memulihkan atau membatalkan penundaan. Tanpa paket, izin, atau backend. Tes baru: `reminder_inbox_test`, `reminder_scheduler_inbox_test`, `inbox_item_test`, `snooze_option_test`, `inbox_repository_test`, `inbox_actions_test`, `inbox_providers_test`, `inbox_screen_test`, `migration_v5_test`; diubah `home_screen_test`, `clear_all_data_test`. Docs: Architecture 0.60 (6.30), Schema 0.17, Design 0.25, TODO-LATER 0.17 (TL-P35, P36), progress 3.51; OQ-P38 dicatat. `Next`: TASK-P080 sebagai antrean. Terverifikasi di sandbox: `dart format`; 33 tes murni baru dan 43 tes regresi planner dan penjadwal (Dart 3.14.3, shim `flutter_test`). **Belum**: `pub get`, `build_runner` (wajib: skema 5), `analyze`, `test` Drift dan widget, build, uji perangkat. |
| 2026-12-13 | TASK-P077 **Done** atas konfirmasi founder (`flutter analyze` sempat menemukan 2 info `use_build_context_synchronously` di `sleep_saver.dart`, diperbaiki dengan memeriksa `context.mounted` di tempat pemanggilan; setelah itu `analyze`, `test`, dan uji manual lolos, hasil per butir tidak dirinci); Architecture 6.29 menjadi `[Verified]`. Hanya dokumen yang diubah sesi ini. `Next`: TASK-P079, belum dikerjakan. |
| 2026-12-13 | TASK-P076 **Done** atas konfirmasi founder (`analyze`, `test`, dan uji manual lolos, hasil per butir tidak dirinci); 6.28 menjadi `[Verified]`. TASK-P077 dikerjakan, status **Doing** sampai founder mengonfirmasi uji. Baru: `SleepReminderPlanner` dan `SleepPlan` (dua pengingat harian pada jam tidur dan titik tengah tidur, saluran `sleep` dan `sleep_affirmation` tanpa suara), `SleepClock`, `ReminderPlanner.build(sleep:)` dengan jatah tidur dihitung lebih dulu (jendela 14 hari, maks. 28 alarm; OQ-AP5 ditinjau), `SleepSettingsScreen` (SCR-P31, `/settings/sleep`), `SleepTimingCard` dan `SleepSetupCard` (jam tidur di SCR-P07), baris "Tidur dan istirahat" di Pengaturan, `StepperRow` bersama (diekstrak dari `PomodoroSheet`), aksi `setBedtime`, `setSleepTargetMinutes`, `setSleepReminderEnabled`, `setMidsleepAffirmationEnabled`. Tanpa paket, izin, skema Drift, atau perubahan backend. Tes: baru `sleep_clock_test`, `sleep_reminder_planner_test`, `sleep_settings_screen_test`; ditambah `reminder_planner_test`, `reminder_scheduler_test`, `reminder_helpers_test`, `settings_actions_test`, `settings_screen_test`, `reminder_setup_screen_test` (kini meng-override `settingsProvider`). Docs: Architecture 0.58 (6.29), Schema 0.16, Design 0.24, progress 3.49. `Next`: TASK-P079 sebagai antrean. Terverifikasi di sandbox: `dart format` dan 77 tes murni (planner, scheduler, helper, skala, SleepClock) dengan Dart 3.14.3 dan shim `flutter_test`. **Belum**: `pub get`, `analyze`, `test` widget dan Drift, build, uji perangkat. |
| 2026-12-12 | TASK-P075 **Done** atas konfirmasi founder (commit dan push dilakukan; semua tes lolos; uji manual lolos, hasil per butir tidak dirinci); dicatat di Architecture 6.27. TASK-P076 dikerjakan, status **Doing** sampai founder mengonfirmasi uji. `ActiveFocus` dan `FocusResult` kini membawa jenis (fokus, istirahat singkat, istirahat panjang), urutan, dan siklus; `FocusController` menambah `startBreak`, `continueFocus`, `extendBreak`; layar istirahat SCR-P29 (`FocusBreakView`, `BreakReminderCard`); ringkasan menawarkan istirahat; istirahat dicatat sebagai `focus_session` tanpa tugas; baris "Fokus dan jeda" dan `PomodoroSheet` di Pengaturan (`SettingsActions.setPomodoro`, `PomodoroValues`). Tes: ditambah `active_focus_test`, `focus_controller_test`, `focus_screen_test`, `settings_actions_test`, `settings_choices_test`, `settings_screen_test`. Docs: Architecture 0.57 (6.28), Design 0.23, progress 3.48. OQ-P37 diputuskan sementara. `Next`: TASK-P077 sebagai antrean. Terverifikasi di sandbox: `dart format` (Dart 3.14.3, sintaks terurai). **Belum**: `pub get`, `analyze`, `test`, build, uji perangkat. |
| 2026-12-12 | TASK-P071 **Done** atas konfirmasi founder (`analyze` dan `test` lolos setelah `settings_screen_test.dart` diperbaiki: helper `_row()` kini mengisi empat kolom Pomodoro; uji manual lolos, hasil per butir tidak dirinci); dicatat di Architecture 6.26. TASK-P075 (Pomodoro) dikerjakan: kode, tes, dan docs ditulis, status **Doing** sampai founder mengonfirmasi uji. Baru: `ActiveFocus` dan `FocusActiveStore` (sesi berjalan di `shared_preferences`, hanya angka, cap waktu, ID), `FocusController` (autoDispose; mulai, hentikan, catat saat habis), `FocusAlarmPlatform` (notifikasi akhir berpresisi detik, saluran `focus`), layar `/focus` (SCR-P27, P28, P30), pintu masuk di Detail tugas dan Beranda, ketuk notifikasi membuka Fokus, keluar akun membuang sesi. Tes baru: `active_focus_test`, `focus_active_store_test`, `focus_controller_test`, `focus_screen_test`; ditambah `reminder_navigation_test` dan `reminder_helpers_test`. Docs: Architecture 0.56 (6.27), Design 0.22, progress 3.47. OQ-P37 dicatat. `Next`: TASK-P076 sebagai antrean (P072 terblokir OQ-DP2). Terverifikasi di sandbox: `dart format` (Dart 3.14.3, sintaks terurai). **Belum**: `pub get`, `analyze`, `test`, build, uji perangkat. |
| 2026-12-12 | TASK-P071 (perbaikan, masih **Doing**): `flutter analyze` menemukan 4 galat dan `flutter test` gagal memuat `test/features/settings/settings_screen_test.dart` (hasil lain: 538 lulus). Penyebab: helper `_row()` membuat `SettingsRow` tanpa argumen wajib `pomodoroFocusMinutes`, `pomodoroShortBreakMinutes`, `pomodoroLongBreakMinutes`, `pomodoroCycles` (kolom baru skema 4). Perbaikan: keempatnya diisi dari `AppConstants.defaultPomodoro*` di helper itu; tidak ada perubahan di `lib/`. Itu satu-satunya pemanggil `SettingsRow(` di `lib` dan `test`. Belum dijalankan di sandbox (tanpa Flutter): `analyze`, `test`. `Next` tetap TASK-P075 (antrean) sampai founder mengonfirmasi uji P071. |
| 2026-12-12 | TASK-P070 **Done** atas konfirmasi founder (commit dan push selesai; uji Postman dan uji manual lolos semua, hasil per butir tidak dirinci); dicatat di kedua repo. TASK-P071 (Drift skema 4 dan sinkron Fase 2) dikerjakan: kode, tes, dan docs ditulis, status **Doing** sampai founder mengonfirmasi uji. Baru: `focus_sessions` (Drift), `features/focus/data/` (`FocusKind`, `FocusSessionDraft`, `FocusSessionRepository`, `focusSessionSyncData`), `SyncEntity.wireName` dan `fromWire`, `migration_v4_test`, `focus_session_repository_test`, `sync_entity_test`. Diubah: `AppDatabase` (skema 4), tabel `tasks` dan `user_settings`, `PullApplier`, `SyncEngine`, `Outbox`, mapper dan repository tugas dan pengaturan, `AppConstants`, serta tes `pull_applier`, `sync_engine`, `clear_all_data`, `settings_repository`, `task_repository` (tes `pull_applier` yang memakai `focus_session` sebagai entitas asing kini memakai `note`). Docs: mobile Architecture 0.55 (6.26), Schema 0.15, progress 3.45; web Architecture 1.91, Schema 1.24, progress 2.06 (label P070 menjadi `[Verified]`). Label 6.25 (P052) diselaraskan menjadi `[Verified]`. `Next`: TASK-P075 sebagai antrean (P072 terblokir OQ-DP2). Terverifikasi di sandbox: `dart format` dan parse sintaks 25 berkas Dart. **Belum**: `pub get`, `build_runner` (wajib; `app_database.g.dart` belum dibangkitkan), `analyze`, `test`, build, uji migrasi dan sinkron di perangkat. |
| 2026-12-12 | TASK-P070 (backend Fase 2) dikerjakan: kode dan docs ditulis, status **Doing** sampai founder mengonfirmasi uji. Web: migration `2026_12_12_000026` s.d. `000028`, `RelaxplanEntity` (entitas `focus_session`, `start_time`, `end_time`, kolom Pomodoro), `ApplySyncMutations`, `PruneSyncData`, config `focus_max_seconds`, koleksi `Relaxplan-P070` dan skrip `p070-seed.php`, `p070-check.php`; koleksi `Relaxplan-P012` langkah 11.5 diganti (entitas `note`). Docs: mobile Architecture 0.54, Schema 0.14, progress 3.44; web Architecture 1.90, Schema 1.23, progress 2.05, postman/README. OQ-P36 dicatat. `Next`: TASK-P071 sebagai antrean. Terverifikasi di sandbox: `php -l`, harness stub 51 pemeriksaan, simulasi SQL pembersihan (7), sintaks JSON dan skrip Postman. **Belum**: `migrate`, Laravel, MySQL, Postman, `p070-check.php`. |
| 2026-12-12 | Founder belum meng-commit ZIP sebelumnya (keputusan OQ), jadi semuanya diterapkan ulang dalam satu paket dokumen. TASK-P015 **Done** atas konfirmasi founder. Keputusan OQ dicatat: P14 ditunda, P21 aman (web tidak disentuh), P27 kontak asli, P28 tanpa rilis bertahap, P5 tidak. Task Board Fase 2 disusun (TASK-P070 s.d. P082); OQ-P35 dicatat; `Next`: TASK-P070. `progress.md` diringkas (153 KB menjadi sekitar 13 KB); versi lengkap dipindah ke `docs/archive/progress-arsip-2026-12-12.md` tanpa perubahan isi. Dokumen berubah: mobile Rules 0.2, PRD 0.7, Architecture 0.53, progress 3.43; web Architecture 1.89, progress 2.04. Hanya dokumen; tanpa kode, migration, rute, skema Drift, izin, atau paket. |
| 2026-12-12 | Riwayat sebelumnya (TASK-P050, P051, P052 Done; TASK-P015 Doing) ada di arsip. |
