# Relaxplan Mobile - Progress
Version: 0.5 | Status: Living document | Last updated: 2026-12-06
Owner: Founder (solo developer)

Dokumen ini dibaca pertama setiap mulai bekerja (RULE-P001). Perbarui di akhir setiap task atau sesi (RULE-P005). Catatan pemeriksaan per task dan log sesi ditulis di sini, bukan di Rules.

---

## 1. Status Proyek

| Hal | Status terbaru |
|---|---|
| Tahap | Fondasi selesai. TASK-P004 dan TASK-P025 **Done**: flavor, `AppConfig`, router, token `Rb*`, `RbTheme`, font Plus Jakarta Sans, komponen dasar, pratinjau desain di flavor dev. Belum ada kode fitur. |
| Identitas | Paket Dart `relaxplan`; ID aplikasi `id.my.relaxboss.relaxplan`; Android dulu. Nama final masih menunggu OQ-P9 (TASK-P002). |
| Berikutnya | **TASK-P020** (`ApiClient`, galat, penyimpanan token, `Next`). |
| Pemblokir | OQ-P1 (metode pembagian) memblokir TASK-P013; OQ-P2 (consent AI) memblokir TASK-P022; OQ-P6 dan OQ-S1 harus diputuskan sebelum TASK-P010. |
| Keputusan terbaru | Kuota AI 10 permintaan per pengguna per hari, terpisah dari kuota chat; kunci Groq dari `GROQ_KEYS_TODO` (ADR-P14). |
| Alur kerja | Kerja di `main`, commit lalu push, pesan commit bahasa Inggris. Dokumen di `docs/` ikut di-commit. Manual test wajib; tanpa CI. |
| Versi dokumen | PRD 0.2, Architecture 0.4, Schema 0.1, Design 0.2, Rules 0.1, progress 0.5. |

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
| TASK-P005 | Putuskan berkas Drift terbangkit (`*.g.dart`) di-commit atau tidak | OQ-AP3 | Todo |

### P1a - Backend Fase 1 (repo web)

| ID | Task | Rujukan | Status |
|---|---|---|---|
| TASK-P010 | Migration `relaxplan_*` Fase 1 (ENT-P01 s.d. P06, P10); putuskan cast terenkripsi | Schema, OQ-S1, OQ-P6 | Todo |
| TASK-P011 | `X-App-Id`, nama dan kemampuan token per aplikasi, middleware kemampuan rute | ADR-P02, Architecture 7 | Todo |
| TASK-P012 | Sinkron: `GET /relaxplan/sync/pull`, `POST /relaxplan/sync/push`, `SeedDefaultCategories`, limiter `relaxplan-sync` | API-P001, P002 | Todo |
| TASK-P013 | `POST /relaxplan/split`: `TaskSplitPlanner`, `TaskSplitTextWriter`, kuota 10 per hari, 3 per menit, fallback | API-P003, FR-P013, P016, ADR-P04, ADR-P14 | Blocked (OQ-P1) |
| TASK-P014 | `GET /config` blok `limits.relaxplan`, `config/relaxboss.php`, `.env.example` (`GROQ_KEYS_TODO`) | Architecture 5, 9 | Todo |
| TASK-P015 | Doc Sync web: Architecture, Schema, `progress.md` web, koleksi Postman | RULE-P005 | Todo |

### P1b - Mobile fondasi dan akun

| ID | Task | Rujukan | Status |
|---|---|---|---|
| TASK-P020 | `ApiClient` (dio), pemetaan galat, penyimpanan token aman | Architecture 5, 7 | **Next** |
| TASK-P021 | Daftar, verifikasi email, masuk, keluar, reset sandi | FR-P001 | Todo |
| TASK-P022 | Consent AI (widget pembungkus hanya untuk Bagi dengan AI) | FR-P002, ADR-P12 | Blocked (OQ-P2) |
| TASK-P023 | Cek versi minimum dan layar "Perbarui aplikasi" | FR-P052 | Todo |
| TASK-P024 | Hapus akun dengan konfirmasi sandi; tautan Privasi dan Ketentuan | FR-P003 | Todo |
| TASK-P025 | Tema dan token desain (`RbColors`, `RbText`, `RbSpace`, `RbRadius`, `RbSize`, `RbShadow`, `RbMotion`, `RbTheme.light()`), font Plus Jakarta Sans, komponen dasar (`SurfaceCard`, `EmptyState`, `ErrorAlert`, `Snack`) | Design 2 s.d. 5, RULE-P050 s.d. P053, ADR-P09 | Done |

### P1c - Mobile inti

| ID | Task | Rujukan | Status |
|---|---|---|---|
| TASK-P030 | Drift: tabel lokal (kategori, rencana, tugas, subtugas, pengaturan, `outbox`, `sync_state`) dan repository | Schema 3, RULE-P034 | Todo |
| TASK-P031 | `SyncEngine`: kirim antrean, tarik perubahan, kursor, penanganan 410 dan 429 | FR-P019, P020, Architecture 6.1 | Todo |
| TASK-P032 | Tugas: tambah, ubah, selesaikan, hapus (prioritas, kategori bawaan, tenggat, estimasi) | FR-P004, P006, P008 | Todo |
| TASK-P033 | Subtugas | FR-P005 | Todo |
| TASK-P034 | Beranda: sapaan, progres harian, "Sedang dikerjakan", daftar hari ini, jam awal hari | FR-P007, P009 | Todo |
| TASK-P035 | Onboarding dan status layar (memuat, kosong, galat, sukses, offline) | Design 4, RULE-P053 | Todo |
| TASK-P036 | Aksesibilitas dasar (TalkBack, target 48dp, skala teks 200%) | NFR-P03 | Todo |

### P1d - Pengingat deadline

| ID | Task | Rujukan | Status |
|---|---|---|---|
| TASK-P040 | Penjadwal pengingat lokal: jendela bergulir 30 hari, maks. 200, `replan()`, tahan hidup ulang | FR-P010, ADR-P06 | Todo |
| TASK-P041 | Penjelasan izin sebelum diminta dan panduan penghemat baterai (putuskan `android_intent_plus`) | FR-P011, OQ-AP2 | Todo |
| TASK-P042 | Uji batas 200 pengingat dan jendela 30 hari untuk pengguna dengan banyak tugas | OQ-AP5 | Todo |

### P1e - Bagi dengan AI dan Pengaturan

| ID | Task | Rujukan | Status |
|---|---|---|---|
| TASK-P050 | Formulir Bagi dengan AI dan validasi | FR-P012, P018 | Todo |
| TASK-P051 | Pratinjau yang dapat diedit (porsi, pindah hari, hapus hari; total 100%), label "Saran AI", teks metode terverifikasi | FR-P014, P017 | Todo |
| TASK-P052 | Terapkan (satu transaksi lokal), Batalkan 10 detik, sisa kuota, pesan 429 ramah | FR-P015, P016 | Todo |
| TASK-P053 | Pengaturan dasar (profil, notifikasi, tampilan awal, bantuan, tentang) | FR-P051 | Todo |

### P1f - Rilis Fase 1

| ID | Task | Rujukan | Status |
|---|---|---|---|
| TASK-P060 | `tool/privacy_audit.mjs` dan tinjauan izin manifest | NFR-P01, Architecture 8 | Todo |
| TASK-P061 | Uji pengingat di >= 2 perangkat nyata (termasuk Oppo dan Xiaomi) | RULE-P076, NFR-P06 | Todo |
| TASK-P062 | Persiapan rilis: penandatanganan (keystore di luar repo), formulir keamanan data, kebijakan toko | NFR-P08 | Todo |

---

## 4. Pertanyaan Terbuka yang Memblokir

| ID | Pertanyaan | Memblokir | Status |
|---|---|---|---|
| OQ-P1 | Metode pembagian tugas dan rujukannya (time blocking, spaced distribution) | TASK-P013, FR-P017 | Open |
| OQ-P2 | Consent AI bersama RelaxMate atau terpisah | TASK-P022 | Open |
| OQ-P6 | Zona waktu: tenggat mengambang (usulan) atau tetap WIB | TASK-P010 | Open |
| OQ-S1 | Cast terenkripsi Laravel atau cukup enkripsi disk | TASK-P010 | Open |
| OQ-P9 | Nama final "Relaxplan" | TASK-P002 | Open |

Ditutup: **OQ-P3** (kuota AI) diputuskan 2026-12-06: 10 permintaan per pengguna per hari, terpisah dari kuota chat.

---

## 5. Catatan Teknis

- Dart SDK `^3.13.1` (dari Flutter terpasang) kini tertulis di Architecture 2. Android minimum 26 diterapkan di `build.gradle.kts`.
- Flavor: `flutter run --flavor dev -t lib/main_dev.dart --dart-define=API_BASE_URL=http://10.0.2.2:8000`. Flavor dev memakai ID `id.my.relaxboss.relaxplan.dev` dan nama "Relaxplan Dev"; cleartext hanya di manifest debug; `allowBackup=false`.
- Tema: token ada di `lib/core/theme` (`RbColors`, `RbText`, `RbSpace` sebagai ThemeExtension; `RbRadius`, `RbSize`, `RbShadow`, `RbMotion` sebagai kelas konstanta). Widget memakai `context.rbColors`, `context.rbText`, `context.rbSpace`. Pastel sky, mint, dan peach masih beralias lavender (OQ-DP1, OQ-P7). Tombol memakai tema Material; komponen tombol bernama (CMP-P01) tidak dibuat.
- Font Plus Jakarta Sans (400 s.d. 800) dibundel di `assets/fonts` (lisensi SIL OFL, berkas `OFL.txt` disertakan).
- Komponen dasar menerima `IconData` dari pemanggil. Ikon Lucide (`lucide_icons_flutter`) dipasang pada layar nyata pertama (TASK-P032); pratinjau desain memakai ikon Material sementara dan dihapus di TASK-P034.
- Izin manifest selain `INTERNET` (notifikasi, alarm tepat waktu, boot) sengaja belum ditambahkan; diputuskan setelah TASK-P003.
- Kuota AI dihitung per permintaan pembagian (tabel `relaxplan_split_requests`), bukan per pesan chat. Batas Groq berlaku per akun atau organisasi, jadi respons `busy` dan fallback tanpa AI tetap wajib (ADR-P04, ADR-P14).
- Belum diputuskan: apakah permintaan yang gagal atau berakhir fallback mengurangi kuota harian (usulan: hanya yang berhasil dihitung). Putuskan di TASK-P013.

---

## 6. Log Sesi

| Tanggal | Ringkasan |
|---|---|
| 2026-12-06 | TASK-P025 **Done**: `pub get`, `analyze`, `test`, dan uji manual di emulator (font, tombol, kartu, `ErrorAlert`, `EmptyState`, Snack, layar galat konfigurasi) lulus (dikonfirmasi founder). |
| 2026-12-06 | TASK-P025: token `Rb*`, `RbTheme`, font, komponen dasar, pratinjau dev, dan tes ditulis; **belum dijalankan** (`analyze`, `test`, `run`). |
| 2026-12-06 | TASK-P004 **Done**: `pub get`, `analyze`, `test`, build debug flavor dev, dan uji jalan (dev, tanpa `API_BASE_URL`, prod http, prod https) lulus tanpa galat (dikonfirmasi founder). |
| 2026-12-06 | TASK-P004: kode fondasi ditulis (flavor, `AppConfig`, router, locale id, lint ketat, tes `AppConfig`); **belum dijalankan** (`pub get`, `analyze`, `test`, `build apk`, `run`). TASK-P025 (tema) ditambahkan ke board karena token desain belum punya task. |
| 2026-12-06 | Repo mobile dan docs dibuat (TASK-P001). Kuota AI diputuskan 10 per hari dan `GROQ_KEYS_TODO` dipilih (PRD 0.2, Architecture 0.2). `progress.md` disusun dari PRD dan Architecture; task berikutnya TASK-P004. |
