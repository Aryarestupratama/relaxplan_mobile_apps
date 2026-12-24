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
| 0.75 | 2026-12-14 | TASK-P083 kelompok A: bagian 6.39 (Bagi dengan AI, input, selaras mockup 9: kepala dengan penanda langkah, pil tanggal sebaris, stepper waktu per hari, lingkaran hari, tombol menempel di bawah). Belum diuji. |
| 0.76 | 2026-12-14 | TASK-P083 kelompok A dikonfirmasi founder (6.39 menjadi `[Verified]`). Tanpa perubahan perilaku. |
| 0.77 | 2026-12-14 | TASK-P083 kelompok A (mockup 10): bagian 6.40 (Bagi dengan AI, memuat: panel ilustrasi, kerangka tiga baris, tombol Batal dengan `SplitController.cancel`). Belum diuji. |
| 0.78 | 2026-12-14 | TASK-P083 kelompok A (mockup 11): bagian 6.41 (Bagi dengan AI, pratinjau: panel ringkasan, garis waktu dengan hari istirahat, kartu hari yang dapat dibuka, menit mengikuti porsi, bilah bawah). Belum diuji. |
| 0.79 | 2026-12-14 | TASK-P083 kelompok A3 dikonfirmasi founder (6.41 menjadi `[Verified]`); kelompok A4 (mockup 12): bagian 6.42 (Bagi dengan AI, sukses: penanda sukses, kartu ringkasan, "Lihat jadwal", "Batalkan" dengan keterangan hitung mundur; `AppliedPlan.parts`; OQ-P56). Belum dijalankan di perangkat. |
| 0.80 | 2026-12-14 | TASK-P083 kelompok A4 dikonfirmasi founder (6.42 menjadi `[Verified]`); kelompok J (mockup 13): bagian 6.43 (Jadwal minggu: kepala, strip, ringkasan bentrok, kartu timeline, blok berdampingan, Waktu tidur; OQ-P57, P58). Belum dijalankan di perangkat. |
| 0.81 | 2026-12-14 | TASK-P083 kelompok J dikonfirmasi founder (6.43 menjadi `[Verified]`); kelompok J2 (mockup 14): bagian 6.44 (Jadwal bulan: kepala, kartu kalender, sel bulan lain, jumlah tugas, daftar kartu, tombol tambah; OQ-P59). Belum dijalankan di perangkat. |
| 0.82 | 2026-12-14 | TASK-P083 kelompok J2 dan A2 dikonfirmasi founder (6.44 dan 6.40 menjadi `[Verified]`). |
| 0.83 | 2026-12-14 | TASK-P083 kelompok D (mockup 15): bagian 6.45 (Detail tugas: panel kepala, kartu Tanggal dan Waktu, menu status, bilah bawah; OQ-P60). Belum dijalankan di perangkat. |
| 0.84 | 2026-12-14 | TASK-P083 kelompok D dikonfirmasi founder (6.45 menjadi `[Verified]`); kelompok V (mockup 16): bagian 6.46 (Pilih tampilan: `ViewOption`, `ViewOptionCard`, pilih lalu "Terapkan tampilan"; OQ-P61). Belum dijalankan di perangkat. |
| 0.85 | 2026-12-14 | TASK-P083 kelompok V dikonfirmasi founder (6.46 menjadi `[Verified]`); kelompok F (mockup 17): bagian 6.47 (Fokus siap mulai: segmen, "+5 menit", istirahat langsung, gerigi, `FocusDurations`; OQ-P62). Belum dijalankan di perangkat. |
| 0.86 | 2026-12-14 | 6.47: perbaikan (juga `FocusTaskCard`: tombol di bawah teks pada teks sistem besar) setelah `flutter test` founder (cincin `FocusTimerDial`: chip di luar `FittedBox`; tes mengetuk dengan `_tapVisible`; peringatan Drift dimatikan di tes). Belum dijalankan. |
| 0.87 | 2026-12-14 | TASK-P083 kelompok F dikonfirmasi (6.47 `[Verified]`); kelompok G (mockup 18): bagian 6.48 (Fokus berjalan: pil sesi, cincin dengan titik, kartu tugas saat ini; OQ-P63). Belum dijalankan. |
| 0.88 | 2026-12-14 | TASK-P083 kelompok G dikonfirmasi (6.48 `[Verified]`); kelompok H (mockup 19): bagian 6.49 (Fokus istirahat: bar atas mint, panel dengan cincin menyusut, tata letak kartu dan tombol; OQ-P64). Belum dijalankan. |
| 0.89 | 2026-12-14 | TASK-P083 kelompok H dikonfirmasi founder (6.49 `[Verified]`). Hanya label. |
| 0.90 | 2026-12-14 | TASK-P083 kelompok S: bagian 6.50 (ringkasan sesi Fokus, mockup 20). Belum dijalankan. |
| 0.91 | 2026-12-14 | 6.50 dikonfirmasi founder. Hanya label. |
| 0.92 | 2026-12-14 | TASK-P091: Drift skema 6 (`notes`), entitas sinkron `note`, kursor direset saat naik skema. Belum dijalankan. |
| 0.93 | 2026-12-14 | TASK-P092: `features/notes` (repository, pengelompokan murni, daftar); "25 menit fokus" dari sesi tugas tertaut pada tanggal catatan. Belum dijalankan. |
| 0.94 | 2026-12-14 | TASK-P092 dikonfirmasi founder. Hanya label. |
| 0.95 | 2026-12-14 | TASK-P093: 6.51 (catatan baru dan ubah). Belum dijalankan. |
| 0.96 | 2026-12-14 | TASK-P093 dikonfirmasi founder. Hanya label. |
| 0.97 | 2026-12-14 | TASK-P095: 6.52 (tracker belajar). Belum dijalankan. |
| 0.98 | 2026-12-14 | TASK-P095 dikonfirmasi founder. Hanya label. |
| 0.99 | 2026-12-14 | TASK-P083 kelompok P: 6.53 (Pengaturan, mockup 25). Belum dijalankan. |
| 1.00 | 2026-12-14 | Kelompok P dikonfirmasi founder. Hanya label. |
| 1.01 | 2026-12-14 | TASK-P083 kelompok T: 6.54 (Tidur dan istirahat, mockup 26). Belum dijalankan. |
| 1.02 | 2026-12-14 | 6.54 dikonfirmasi founder (`test` dan uji manual lolos). Hanya label. |
| 1.03 | 2026-12-14 | TASK-P083 kelompok N: 6.55 (Notifikasi, mockup 27). Belum dijalankan. |
| 1.04 | 2026-12-15 | 6.55 dikonfirmasi founder (`analyze`, `test`, uji manual lolos). Hanya label. |
| 1.05 | 2026-12-15 | TASK-P083 kelompok K: 6.56 (dialog bentrok jam tidur, mockup 28). Belum dijalankan. |
| 1.06 | 2026-12-15 | 6.56 dikonfirmasi founder (`analyze`, `test`, uji manual lolos). Hanya label. |
| 1.07 | 2026-12-15 | Bagian 6.57: Onboarding didesain ulang (nama tanpa logo, panel lavender berikon sementara). Belum dijalankan. |
| 1.08 | 2026-12-15 | 6.57 dikonfirmasi founder (`analyze`, `test`, uji manual lolos). Hanya label. |
| 1.09 | 2026-12-15 | Bagian 6.58: Masuk dan Daftar selaras mockup 5 dan 6 (`AuthPage` `showBrand` dan `footer`, `PasswordRules`). Belum dijalankan. |
| 1.10 | 2026-12-15 | 6.58 dikonfirmasi founder (`analyze`, `test`, uji manual lolos). Hanya label. |
| 1.11 | 2026-12-15 | Bagian 6.59: Penyiapan selaras mockup 7 (dua kartu, kalimat di bawah kartu). Belum dijalankan. |
| 1.12 | 2026-12-15 | 6.59 dikonfirmasi founder (`analyze`, `test`, uji manual lolos). Hanya label. |
| 1.13 | 2026-12-15 | Penyebutan Relaxmate dihapus dari teks Pengaturan, Hapus akun, dan privasi; rencana "Hubungkan Relaxmate" dihapus. Belum dijalankan. |
| 1.14 | 2026-12-16 | TASK-P083 (pengingat per tugas): Drift skema 7 (`tasks.reminder_offsets`, kursor direset), `ReminderTask.reminderOffsets` dipakai `ReminderPlanner` sebelum selisih global, sheet Tenggat dan pengingat (`task_due_sheet.dart`). `[Verified: analyze, test, dan uji manual lolos, dikonfirmasi founder 2026-12-16]` |
| 1.15 | 2026-12-16 | TASK-P097: jam per bagian di Bagi dengan AI (`preferred_period`, `start_time`, `end_time`), pengingat hasil, `SplitConflicts` (6.25). Belum diuji. |
| 1.16 | 2026-12-16 | TASK-P098 (SCR-P13): jam belajar favorit dan Ingatkan saya di formulir Bagi dengan AI (6.23). Belum diuji. |
| 1.17 | 2026-12-17 | TASK-P099 (server): API-P004 sampai P006 dan P011, entitas sinkron `link` dan `attachment`, batas lampiran di `GET /config`. Klien menyusul di TASK-P100. Belum diuji. |
| 1.18 | 2026-12-17 | TASK-P100: Drift skema 8 (`attachments`, `attachment_links`), entitas sinkron `link` dan `attachment`, `AttachmentUploader`, repository lampiran dan tautan, dependency `path_provider` (6.60). Belum dijalankan. |
| 1.19 | 2026-12-18 | TASK-P122: Drift skema 9 (`sleep_logs`), entitas sinkron `sleep_log`, `SleepLogRepository`, `SleepStats` (6.61). Belum dijalankan. |
| 1.20 | 2026-12-18 | TASK-P123: statistik tidur, ringkasan, dan Rekap memakai `SleepStats` (6.62). Belum dijalankan. |
| 1.21 | 2026-12-18 | TASK-P124: kartu catat tidur (6.63) dan teks Privasi. Belum dijalankan. |
| 1.22 | 2026-12-19 | TASK-P125: Drift skema 10 (`sleep_conflicts`, lokal), `SleepConflictRepository`, baris Bentrok jam tidur nyata (6.64). Belum dijalankan. |
| 1.19 | 2026-12-17 | TASK-P101: dependency `file_picker` (pemilih sistem, tanpa izin; RULE-P041), `AttachmentPicker`, sheet Lampiran di formulir tugas; berkas ditampung lalu diantre setelah tugas tersimpan. Belum dijalankan. |
| 1.20 | 2026-12-17 | TASK-P101b: dependency `open_filex`, rute `/attachment/:id` (Penampil Dokumen), `AttachmentOpener`, manifest membuang izin penyimpanan ikutan. Belum dijalankan. |
| 1.21 | 2026-12-17 | TASK-P101c: `attachmentsOfOwnerProvider` (tugas dan catatan), `AttachmentsListSection`, `AttachmentFormActions`; formulir Catatan memakai sheet Lampiran. Belum dijalankan. |
| 1.22 | 2026-12-17 | TASK-P102: `AttachmentSaver` (dialog simpan sistem via `file_picker`), Unduh dan Mulai fokus di Penampil Dokumen. Belum dijalankan. |
| 1.23 | 2026-12-19 | TASK-P127: `split_minutes_suggestion.dart` (usulan waktu per hari dari estimasi, murni); `SplitPrefill`, `SplitDraft`, `SplitRequest`, `SplitResult` membawa estimasi dan kekurangan (FR-P012a). Tanpa paket, skema Drift, atau tampilan baru. Belum dijalankan. |
| 1.24 | 2026-12-19 | TASK-P131: Drift skema 11 (`tasks.is_important`, `is_urgent`), sinkron penilaian, `TaskRepository.setAssessment`, `quadrantOf` memakai penilaian (6.65). Belum dijalankan. |
| 1.25 | 2026-12-19 | TASK-P132: `SettingsActions.setPriorityMethod`, layar Cara menilai prioritas menyimpan `priority_method` (6.66). Belum dijalankan. |
| 1.26 | 2026-12-19 | TASK-P134: seret kartu Kanban ke chip kolom (6.67). Belum dijalankan. |
| 1.27 | 2026-12-19 | Bagian 6.68: rencana Tema warna (FR-P036). Belum ada kode. |
| 1.28 | 2026-12-19 | TASK-P139: tema di Drift skema 12, `setTheme`, sinkron (6.68). Belum dijalankan. |
| 1.29 | 2026-12-19 | TASK-P138: token pastel tetap dan bendera prioritas (6.68). Belum dijalankan. |
| 1.30 | 2026-12-19 | OQ-P136 dan OQ-P137 diputuskan; peta peran tema ke token dan perilaku tema sebelum masuk (6.68). Hanya dokumen. |
| 1.31 | 2026-12-19 | TASK-P137: `RbThemeId`, `RbColors.of`, token `ink`, `soft`, `tint`, `hairline`, `navHoverFor` (6.68). Belum dijalankan. |
| 1.32 | 2026-12-19 | TASK-P140: `activeThemeProvider`, `RbTheme.light(id)` di akar aplikasi (6.68). Belum dijalankan. |
| 1.33 | 2026-12-19 | TASK-P151: dependency `flutter_svg` dan `ThemedSvg` (bagian 12). Belum dijalankan. |
| 1.34 | 2026-12-19 | TASK-P147: dependency `wakelock_plus`, `focusWakelockProvider`, `FocusWakelockGuard`, widget `Breathing` (bagian 12). Belum dijalankan. |
| 1.35 | 2026-12-19 | TASK-P148: dependency `share_plus` dan `gal`, `RecapImageService` (bagian 12). Belum dijalankan. |
| 1.36 | 2026-12-19 | TASK-P152: izin `WRITE_EXTERNAL_STORAGE` `maxSdkVersion` 28 (bagian 10), `RecapSaveResult`, `openAppSettings`. Belum dijalankan. |
| 1.37 | 2026-12-19 | TASK-P153: aset `assets/brand/` dan widget `AppLogo` (`shared/widgets`); ikon peluncur adaptif (`mipmap-anydpi-v26`, `ic_launcher_foreground`, warna `ic_launcher_background`). Tanpa dependency baru. Belum dijalankan. |
| 1.38 | 2026-12-21 | ADR-P19 (pengingat acara lokal, tabel sendiri, disinkron; pengulangan menunggu spike TASK-P157) dan ADR-P20 (aturan pengulangan). Hanya dokumen. |
| 1.39 | 2026-12-21 | 6.69: temuan sumber plugin untuk pengulangan (mode bawaan tidak memenuhi ADR-P20); spike P157 untuk beban dan restart. Hanya dokumen. |
| 1.40 | 2026-12-21 | 6.69: hasil ukur beban penjadwalan (200 alarm = 14,6 dtk di Redmi Note 10S), hasil uji mode bawaan (andal), dan dampaknya. Hanya dokumen. |
| 1.41 | 2026-12-23 | 6.70 (TASK-P159) dan ADR-P21 (pengulangan gabungan). |
| 1.42 | 2026-12-23 | 6.74 (TASK-P161c). |
| 1.43 | 2026-12-23 | 6.75 (TASK-P163b). |
