# Arsip progress.md (disalin utuh dari versi 4.13, 2026-12-15)
Bagian: Status Proyek (lama), Roadmap, dan Task Board dengan catatan rinci tiap task Done.

Isi di bawah disalin apa adanya dari `progress.md` sebelum disederhanakan. Jangan dibaca kecuali perlu menelusuri keputusan atau riwayat lama.

---

## 1. Status Proyek

| Hal | Status terbaru |
|---|---|
| Tahap | **Fase 1 selesai dibangun** (TASK-P001 s.d. P063 Done, kecuali TASK-P062). Fase 2 disusun di Task Board (bagian 3). TASK-P070, P071, P075, P076, dan **P077 (pengingat tidur, SCR-P31, jam tidur di Penyiapan) Done** (P077 dikonfirmasi founder 2026-12-13: `analyze` (setelah perbaikan lint di `sleep_saver.dart`), `test`, dan uji manual lolos). **TASK-P079 (Kotak Notifikasi lokal, SCR-P33) Done** (`analyze`, `test`, dan uji manual lolos; dikonfirmasi founder 2026-12-13). **TASK-P080 (Pencarian tugas, SCR-P34) Done** (dikonfirmasi founder 2026-12-13). **TASK-P072 (navigasi bawah dan blok waktu di formulir tugas) Done** (dikonfirmasi founder 2026-12-13: tes dan uji manual lolos; hasil per butir tidak dirinci). **TASK-P073 (Jadwal minggu SCR-P24 dan pilih tampilan SCR-P26) Done** (dikonfirmasi founder 2026-12-13: `analyze` bersih, `test` lulus kecuali `reminder_scale_test` yang melewati batas waktu 5000 ms pada suite penuh (5406 ms; tidak terkait P073, lihat Catatan Teknis), dan uji manual lolos; hasil per butir tidak dirinci). **TASK-P074 (Jadwal bulan SCR-P25 dan deteksi bentrok blok FR-P022) Done** (dikonfirmasi founder 2026-12-13: `analyze`, `test` (setelah perbaikan `month_screen_test.dart`), dan uji manual lolos; hasil per butir tidak dirinci). Sub-bagian "bentrok di pratinjau AI (SCR-P15)" dipisah menjadi **TASK-P074b** (Blocked, OQ-P42e) karena artinya tidak didefinisikan. **TASK-P083 kelompok O (Onboarding SCR-P02 dan Penyiapan SCR-P07) dan kelompok B (Beranda SCR-P09, mockup B) dikonfirmasi selesai oleh founder 2026-12-14** (kelompok B lewat pesan founder "selesai selaraskan onboarding, setup, dan beranda"; hasil per butir tidak dirinci). Kelompok **T (Beranda kosong, mockup 7, dan Tambah tugas, mockup 8; SCR-P09 dan SCR-P10)** dikonfirmasi selesai oleh founder 2026-12-14 ("boleh di done in"; `flutter test` sempat gagal 1 tes yang sudah diperbaiki, hasil uji manual per butir tidak dirinci). Kelompok **A3 (pratinjau Bagi dengan AI, mockup 11; SCR-P15)** dikonfirmasi selesai oleh founder 2026-12-14 (pesan "A3 udah"; hasil per butir tidak dirinci). Kelompok **A4 (sukses Bagi dengan AI, mockup 12; SCR-P16)** dikonfirmasi selesai oleh founder 2026-12-14 (pesan "A4 udah selesai"; hasil per butir tidak dirinci). Kelompok **J (Jadwal minggu, mockup 13; SCR-P24)** dikonfirmasi selesai oleh founder 2026-12-14 (pesan "J sudah"; hasil per butir tidak dirinci). Kelompok **J2 (Jadwal bulan, mockup 14; SCR-P25)** dan **A2 (memuat, mockup 10; SCR-P14)** dikonfirmasi selesai oleh founder 2026-12-14 (`analyze`, `test`, dan uji manual lolos semua; hasil per butir tidak dirinci). Kelompok **D (Detail tugas, mockup 15; SCR-P11)** dikonfirmasi selesai oleh founder 2026-12-14 (pesan "PO83 D sudah lanjut ke halaman berikutnya"; hasil per butir tidak dirinci). Kelompok **V (Pilih tampilan, mockup 16; SCR-P26)** dikonfirmasi selesai oleh founder 2026-12-14 (pesan "sudah aman dan sudah lolos tes dan uji semua"; hasil per butir tidak dirinci). Kelompok **F (Fokus: siap mulai, mockup 17; SCR-P27)** dikonfirmasi selesai oleh founder 2026-12-14 (pesan "okee sudahhhhh" setelah empat perbaikan tes; hasil per butir tidak dirinci). Kelompok **G (Fokus berjalan, mockup 18; SCR-P28)** dikonfirmasi selesai oleh founder 2026-12-14 (pesan "sudahhhh amannn"; hasil per butir tidak dirinci). Kelompok **H (Fokus istirahat, mockup 19; SCR-P29)** dikonfirmasi selesai oleh founder 2026-12-14 (`flutter test` dan uji manual lolos semua, sudah di-commit dan di-push; hasil per butir tidak dirinci). Semua kelompok mockup yang diserahkan sampai kini (O, B, T, A, A2, A3, A4, J, J2, D, V, F, G, H) sudah selaras dan diuji; P083 tetap **Doing** menunggu mockup berikutnya. Kelompok **T (Tidur dan istirahat, mockup 26; SCR-P31)** dikonfirmasi selesai oleh founder 2026-12-14 (`flutter test` dan uji manual lolos setelah perbaikan satu tes; hasil per butir tidak dirinci). Kelompok **K (Dialog bentrok jam tidur, mockup 28; SCR-P32)** dikerjakan 2026-12-15 atas permintaan founder ("lanjut kesini") dan **dikonfirmasi selesai oleh founder 2026-12-15** (`analyze`, `test`, dan uji manual lolos semua; hasil per butir tidak dirinci).Kelompok **O diulang** (Onboarding didesain ulang, 2026-12-15) **dikonfirmasi selesai oleh founder 2026-12-15** (`analyze`, `test`, dan uji manual lolos semua; hasil per butir tidak dirinci). |
| Identitas | Paket Dart `relaxplan`; ID aplikasi `id.my.relaxboss.relaxplan`; nama "Relaxplan" dipakai (OQ-P9); Android dulu. |
| Berikutnya | **TASK-P082** (uji Fase 2). Alasan: satu-satunya task tersisa selain P094 (Blocked, OQ-P8). |
| Pemblokir | Tidak ada yang menahan TASK-P083, tetapi OQ-P57 dan OQ-P58 (Jadwal minggu) sebaiknya diputuskan setelah uji; bagian SCR-P32 "besok pagi" dan "slot kosong" menunggu OQ-P44; OQ-P45 (alur slide terakhir Onboarding), OQ-P46 (isi Penyiapan), OQ-P47 (perilaku elemen baru Beranda), OQ-P48 (posisi cari dan status sinkron di Beranda), OQ-P49 (Beranda kosong), OQ-P50 (isi dan urutan formulir Tambah tugas), OQ-P51 (subtugas di formulir), OQ-P52 (stepper waktu per hari), OQ-P53 (kepala dan unsur yang dipertahankan di Bagi dengan AI), OQ-P54 (tombol Batal dan gerak di layar memuat), OQ-P55 (pratinjau Bagi dengan AI), dan OQ-P56 (sukses Bagi dengan AI), OQ-P60 (Detail tugas), OQ-P61 (Pilih tampilan), dan OQ-P62 (Fokus siap mulai) sebaiknya diputuskan setelah uji. TASK-P074b menunggu keputusan OQ-P42e. OQ-P36 dan OQ-P41 sebaiknya dilihat. OQ-P35 harus diputuskan sebelum task tautan RelaxMate. OQ-P14 menahan TASK-P062. |
| Keputusan terbaru | 2026-12-13 (founder): **navigasi bawah mengikuti desain Stitch** (OQ-DP2): Beranda, Jadwal, "+", Fokus, Catatan. 2026-12-12 (founder): **rilis menunggu semua fitur, tanpa rilis bertahap** (OQ-P28; 4 slide Onboarding dipertahankan; Fase 3 dan 4 tetap dikerjakan sebelum rilis). OQ-P5 **tidak** (teks tugas tidak melewati `CrisisDetector`; RULE-P047 tidak berlaku). OQ-P27 kontak asli Healing119.id dipakai (RULE-P008 dirapikan); nomor tetap dicoba ditelepon sebelum rilis. OQ-P21 aman untuk sekarang, halaman web `/privasi` dan `/ketentuan` tidak diubah. OQ-P14 ditunda: teks Privasi dan toko tidak boleh mengklaim enkripsi data tugas. |
| Alur kerja | Kerja di `main`, commit lalu push, pesan commit bahasa Inggris. Docs di `docs/` ikut di-commit. Manual test wajib; tanpa CI. Setelah sebuah task Done, asisten menetapkan sendiri `Next` beserta alasannya. |
| Versi dokumen | PRD 0.8, Architecture 1.12, Schema 0.20, Design 0.64, Rules 0.3, progress 4.13, TODO-LATER 0.24. Web: Architecture 1.93, Schema 1.26, progress 2.08. |

> Task yang butuh uji manual atau konfirmasi founder tidak dianggap terverifikasi hanya karena catatannya sudah ditulis.

---

## 2. Roadmap

Tanggal belum ditetapkan. **Rilis hanya sekali, setelah semua fitur selesai** (keputusan 2026-12-12).

| Milestone | Isi | Task |
|---|---|---|
| P0 s.d. P1f | Fase 1: persiapan, backend, akun, tugas, pengingat, Bagi dengan AI, Pengaturan, audit | TASK-P001 s.d. P061 (Done) |
| P2a | Backend Fase 2 | TASK-P070 |
| P2b | Jadwal, Pomodoro, tidur, Notifikasi, pencarian, selaras mockup, uji | TASK-P071 s.d. P083 (P083 sebelum P082) |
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
| TASK-P074 | Jadwal: bulan (SCR-P25) dan deteksi bentrok blok (FR-P022) | Done (`analyze`, `test`, dan uji manual lolos; dikonfirmasi founder 2026-12-13; hasil per butir tidak dirinci; rincian di Architecture 6.34) |
| TASK-P074b | Bentrok di pratinjau AI (SCR-P15), dipisah dari P074 | Blocked (OQ-P42e) |
| TASK-P075 | Pomodoro: siap mulai, timer berjalan, ringkasan sesi, notifikasi saat berakhir, saluran `focus` (SCR-P27, P28, P30; FR-P023) | Done (`analyze`, `test`, dan uji manual lolos; dikonfirmasi founder 2026-12-12; rincian di Architecture 6.27) |
| TASK-P076 | Jeda dan pengingat istirahat (SCR-P29; FR-P024); siklus dan istirahat panjang; pengaturan "Fokus dan jeda" (OQ-P37) | Done (`analyze`, `test`, dan uji manual lolos; dikonfirmasi founder 2026-12-13; rincian di Architecture 6.28) |
| TASK-P077 | Pengaturan tidur dan istirahat, pengingat tidur dan afirmasi tanpa suara, saluran `sleep` dan `sleep_affirmation`, `LifestyleNote`, jam tidur di Penyiapan (SCR-P31, SCR-P07; FR-P025, FR-P050); tinjau ulang batas 200 pengingat (OQ-AP5) | Done (`analyze`, `test`, dan uji manual lolos; dikonfirmasi founder 2026-12-13; rincian di Architecture 6.29) |
| TASK-P078 | Dialog bentrok jam tidur (SCR-P32; FR-P026) dan penanda blok melewati jam tidur di Jadwal (FR-P022 bagian kedua, OQ-P42d); saklar saran di SCR-P31 | Done (`analyze`, `test`, dan uji manual lolos; dikonfirmasi founder 2026-12-14; hasil per butir tidak dirinci; rincian di Architecture 6.35) |
| TASK-P079 | Kotak Notifikasi lokal 30 hari dengan Tunda dan Hapus (SCR-P33; ENT-L04; FR-P027) | Done (`analyze`, `test`, dan uji manual lolos; dikonfirmasi founder 2026-12-13; rincian di Architecture 6.30) |
| TASK-P080 | Pencarian tugas (SCR-P34; FR-P027) | Done (dikonfirmasi founder 2026-12-13; hasil per butir tidak dirinci; rincian di Architecture 6.31) |
| TASK-P081 | Tautan ke RelaxMate (PRD Fase 2) | Blocked (OQ-P35) |
| TASK-P083 | **Selaraskan semua UI dengan mockup** (RULE-P056): tata letak, komponen, dan teks tiap layar yang dibangun tanpa mockup disamakan dengan mockup founder, bertahap per kelompok (O, B, A, J, F, P, dan lainnya sesuai mockup yang diserahkan); token tetap dari kode. Bila mockup memuat fitur yang belum dibangun, **langsung lapor ke founder** dan catat di Daftar Selisih Mockup. Done bila semua kelompok yang diserahkan sudah selaras dan diuji founder | **Todo** (dijeda; kelompok **K (Dialog bentrok jam tidur, SCR-P32, mockup 28; 6.56) selesai dikonfirmasi founder 2026-12-15**; kelompok **N (Notifikasi, SCR-P33, mockup 27; 6.55) selesai dikonfirmasi founder 2026-12-15**; kelompok T (Tidur dan istirahat, SCR-P31; 6.54), S, dan **P (Pengaturan, SCR-P18; 6.53)** selesai dikonfirmasi founder 2026-12-14; kelompok Catatan menunggu P090 s.d. P092). Kelompok H (Fokus istirahat, SCR-P29; 6.49), G (Fokus berjalan, SCR-P28; 6.48), dan F (Fokus siap mulai, SCR-P27; 6.47) dikonfirmasi selesai founder 2026-12-14. Kelompok V (Pilih tampilan, SCR-P26; 6.46) dan D (Detail tugas, SCR-P11; 6.45) dikonfirmasi selesai founder 2026-12-14. Kelompok J2 (Jadwal bulan, SCR-P25; 6.44) dan A2 (memuat, SCR-P14; 6.40) dikonfirmasi selesai founder 2026-12-14. Kelompok J (Jadwal minggu, SCR-P24; 6.43) dan A4 (sukses, SCR-P16; 6.42) dikonfirmasi selesai founder 2026-12-14. Kelompok O (SCR-P02, SCR-P07; Architecture 6.36), B (SCR-P09; 6.37), dan T (Beranda kosong SCR-P09, Tambah tugas SCR-P10; 6.38) dikonfirmasi selesai founder 2026-12-14; kelompok A (Bagi dengan AI, input, SCR-P13, mockup 9; 6.39) dan A3 (pratinjau, SCR-P15, mockup 11; 6.41) dikonfirmasi selesai founder 2026-12-14 |

### Fase 3 - Catatan (disusun 2026-12-14; lampiran, statistik, kategori kustom menyusul)

| ID | Task | Status |
|---|---|---|
| TASK-P090 | **Backend (repo web):** `relaxplan_notes` dan sinkron `note` (ENT-P08) | Done |
| TASK-P091 | Mobile: Drift dan `SyncEngine` untuk catatan | Done |
| TASK-P092 | Daftar Catatan (mockup 21; FR-P030) | Done |
| TASK-P093 | Tambah, ubah, hapus catatan (FR-P030; mockup 22) | Done (`analyze`, `test`, dan uji manual lolos; dikonfirmasi founder 2026-12-14 setelah dua perbaikan tes; hasil per butir tidak dirinci; rincian di Architecture 6.51) |
| TASK-P094 | Lampiran (FR-P032) | Blocked (OQ-P8) |
| TASK-P095 | Tracker belajar (FR-P031; mockup 24) | Done (tes otomatis lolos semua; dikonfirmasi founder 2026-12-14; uji manual tidak dirinci; Architecture 6.52) |
| TASK-P082 | Uji Fase 2: pengingat tidur dan Pomodoro di perangkat nyata, `privacy_audit`, aksesibilitas layar baru | **Next** |

Urutan dan ketergantungan: P070 → P071 → P072 → P073 → P074 (P074b menunggu OQ-P42e). P075 dan P076 butuh P071 (P076 juga memakai layar Fokus P075); P077 butuh P071; P078 butuh P074 dan P077; P079 dan P080 butuh P071; P083 (selaras mockup) setelah semua layar Fase 2 ada; P082 paling akhir di Fase 2 dan butuh P083. P081 menunggu OQ-P35. Selain itu, Fase 1: P062 butuh P017 (Done); di hosting isi `RELAXPLAN_MIN_APP_VERSION` dan jalankan `config:cache` ulang setelah deploy.

