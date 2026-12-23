# Relaxplan Mobile - Progress
Version: 5.78 | Status: Living document | Last updated: 2026-12-21
Owner: Founder (solo developer)

Dibaca pertama setiap sesi (RULE-P001); prosedur kerja ada di `docs/Workflow.md`. Dokumen ini sengaja ringkas (target <= 12 KB): satu baris per task, hanya Pertanyaan Terbuka yang belum selesai, dan 5 entri log terakhir. Riwayat lengkap ada di `docs/archive/` (lihat bagian 7); baca hanya bila perlu menelusuri keputusan lama.

---

## 1. Status Proyek

| Hal | Status terbaru |
|---|---|
| Tahap | Fase 1 dibangun (TASK-P062 persiapan rilis tersisa, paling akhir). Fase 2 dibangun. Fase 3 (Catatan, Tracker belajar, Lampiran) dibangun; estimasi untuk Bagi dengan AI (P126 s.d. P129) selesai. **Fase 4 (Eisenhower dan Kanban) dimajukan sebelum rilis** (keputusan founder 2026-12-19; P105 dan P130 s.d. P135). **Pengingat acara dan pengulangan juga sebelum rilis** (2026-12-21; P156 s.d. P161). **Rilis satu kali setelah semua fitur** (OQ-P28). |
| Redesign UI | TASK-P083 (selaras mockup; mode di `Workflow.md` bagian 4) dikerjakan per kelompok. Semua kelompok yang diserahkan sampai 2026-12-18 selaras dan lolos uji founder; dibuka lagi bila mockup baru diserahkan. Rincian lama: `archive/task-board-2026-12-19.md`. |
| Berikutnya | TASK-P155 dan TASK-P153 `Doing`, menunggu uji founder. **P161b** `Done`. **P161c** (mode pengulangan bawaan) `Doing`, menunggu uji founder. `Next`: **TASK-P163** (UI pengulangan acara; `Blocked` sampai mockup diserahkan, tidak ada kandidat lain yang layak); P082 dan P062 tetap paling akhir. |
| Pemblokir | Tidak ada yang menunggu founder. OQ-P104 s.d. P106 dijawab bertahap oleh P131 s.d. P135 (bagian 4). |
| Keputusan terbaru | 2026-12-21: pengingat acara (tabel sendiri, notifikasi lokal, disinkron) dan pengulangan untuk acara dan tugas dikerjakan sebelum rilis (ADR-P19, ADR-P20; FR-P055, FR-P056); belum tampil di Jadwal, tampilan menyusul dari mockup. 2026-12-13: navigasi bawah mengikuti desain Stitch (Beranda, Jadwal, "+", Fokus, Catatan; OQ-DP2). 2026-12-12: rilis menunggu semua fitur, tanpa rilis bertahap (OQ-P28; Fase 3 dan 4 dikerjakan sebelum rilis); teks tugas tidak melewati `CrisisDetector` (OQ-P5; RULE-P047 tidak berlaku); kontak asli Healing119.id dipakai (OQ-P27; nomor dicoba ditelepon sebelum rilis); halaman web `/privasi` dan `/ketentuan` tidak diubah (OQ-P21); teks Privasi dan toko tidak boleh mengklaim enkripsi data tugas (OQ-P14 ditunda). |
| Identitas | Paket Dart `relaxplan`; ID aplikasi `id.my.relaxboss.relaxplan`; nama "Relaxplan" dipakai (OQ-P9); Android dulu. |
| Versi dokumen | PRD 0.102, Architecture 1.41, Schema 0.32, Design 0.79, Rules 0.14, Workflow 1.1, progress 5.79, TODO-LATER 0.27. Web: Architecture 1.98, Schema 1.29, progress 2.12. |

> Task yang butuh uji manual atau konfirmasi founder tidak dianggap terverifikasi hanya karena catatannya sudah ditulis.

---

## 2. Roadmap

Tanggal belum ditetapkan. Rilis hanya sekali, setelah semua fitur selesai.

| Milestone | Isi | Task |
|---|---|---|
| P0 s.d. P1f | Fase 1: persiapan, backend, akun, tugas, pengingat, Bagi dengan AI, Pengaturan, audit | P001 s.d. P061, P063 (Done) |
| P2 | Fase 2: Jadwal, Pomodoro, tidur, Notifikasi, pencarian, selaras mockup | P070 s.d. P083, P125 |
| P3 | Fase 3: Catatan, tracker belajar (lampiran menyusul) | P090 s.d. P095 |
| Fase 4 | Eisenhower (penilaian Penting dan Mendesak, pindah kuadran) dan Kanban; dimajukan sebelum rilis (2026-12-19) | P105, P130 s.d. P135 |
| Uji akhir | Uji semua fase sekali, ke beberapa penguji (tidak ada uji per fase) | P082 |
| Rilis | Persiapan rilis (satu kali, semua fitur) | P062 |

---

## 3. Task Board

Status: `Next`, `Todo`, `Doing`, `Done`, `Blocked`. Satu task `Doing` pada satu waktu (RULE-P002). Task backend (`TASK-P01x`, `TASK-P07x`, `TASK-P090`) dikerjakan di repo web dan mengikuti Rules web. Rincian task Done ada di `archive/task-board-2026-12-15.md` dan `archive/task-board-2026-12-19.md` (P070 s.d. P143 selain yang tercantum di bawah).

Fase 1: TASK-P001 s.d. P061 dan P063 **Done** (kecuali P062 di bawah).

| ID | Task | Status |
|---|---|---|
| TASK-P062 | Persiapan rilis: keystore di luar repo, formulir keamanan data, kebijakan toko, ukuran unduhan nyata, nama di Play Console, nomor kontak bantuan ditelepon, naik ke `1.0.0`; OQ-P14 dan OQ-P21c ditinjau di sini | Todo (paling akhir) |
| TASK-P083 | Selaraskan semua UI dengan mockup (RULE-P056), per kelompok saat mockup diserahkan; Done bila semua kelompok yang diserahkan selaras dan diuji | **Done** untuk semua kelompok yang diserahkan; terakhir kotak anotasi dihapus, Kebijakan privasi, dialog Keluar, dan Statistik Bulan ini lolos uji founder 2026-12-18. Dibuka lagi bila mockup baru diserahkan |
| TASK-P107 | Fitur Tema (FR-P036) | **Done** (P136 s.d. P143 selesai dan lolos uji, 2026-12-19) |
| TASK-P137 | Mobile token: `RbThemeId` dan `RbColors.of(id)` dengan tujuh peran per enam tema (Design 2, Tema warna); Lavender sama dengan nilai sekarang; tes kontras (putih di atas `primary` >= 5,8; `ink` di atas `soft` >= 11); belum dipakai layar. Tes: `test/core/theme` | **Done** (lolos uji; di-push founder 2026-12-19) |
| TASK-P140 | Mobile: provider tema aktif dari `user_settings`, `RbTheme.light(id)` dipasang di akar aplikasi; Lavender bila kosong, di Onboarding, Masuk, Daftar, dan setelah keluar akun; di perangkat baru tema berganti saat sinkron pertama selesai | **Done** (`analyze`, `test` lolos; di-push founder 2026-12-19) |
| TASK-P141 | Mobile UI: Tema (SCR-P48) terhubung: pilihan hanya mengubah kartu pratinjau, \"Terapkan tema\" menyimpan dan menyinkron lalu seluruh aplikasi berganti; baris Tema di Pengaturan menampilkan tema aktif; `RbThemeSwatch` diganti `RbColors.of`; tes `test/features/settings` | **Done** (lolos uji; di-push founder 2026-12-19) |
| TASK-P142a | Mobile UI: audit warna P142, area 1: komponen bersama (`AppChip`, `EmptyState`, `SettingsTile`, minggu dan bulan, bilah bawah), Beranda, Jadwal (Tampilan Jadwal), Fokus, Catatan; pemakaian peran `soft` pindah dari `softLavender`, `brandSoft` Lavender menjadi `#DED4FF`, latar Fokus memakai `tint`; tes `test/shared/widgets/theme_roles_test.dart` | **Done** (lolos uji; di-push founder 2026-12-19) |
| TASK-P142b | Mobile UI: audit warna area 2: Tugas, Bagi dengan AI (planner), Eisenhower, Kanban, Lampiran, Pencarian | **Done** (lolos uji; di-push founder 2026-12-19) |
| TASK-P142c | Mobile UI: audit warna area 3 (Pengaturan, Statistik dan Rekap, Tidur, Pengingat, Inbox, Masuk dan Daftar, Legal, Galat, Kategori, Sync) dan keputusan OQ-P138 di semua area: kartu info ke `tint`, pemisah baris ke `hairline`, titik tugas `primary`; tes `test/shared/widgets/theme_roles_area3_test.dart` | **Done** (lolos uji; di-push founder 2026-12-19) |
| TASK-P152 | Tindak lanjut OQ-P152 pada kartu berbagi (FR-P054): satu tombol \"Bagikan\" (sheet tujuan dihapus), gaya Ringkas, Kategori, Fokus mengubah kartu, izin `WRITE_EXTERNAL_STORAGE` (`maxSdkVersion` 28) hanya saat \"Simpan ke galeri\" dengan dialog Buka pengaturan atau Bagikan saja. Tes: `test/features/stats`, `node --test tool/` | **Done** (lolos uji; di-push founder 2026-12-19) |
| TASK-P153 | Logo aplikasi (founder 2026-12-19): ikon peluncur adaptif Android dari PNG founder (`mipmap-*`, `mipmap-anydpi-v26`), `assets/brand/logo.png`, widget `AppLogo` di Tentang dan Splash. Tes: `test/shared/widgets/app_logo_test.dart`, `test/features/settings/about_screen_test.dart` | **Doing** (menunggu uji founder) |
| TASK-P155 | Ilustrasi Onboarding digambar dengan kode sesuai mockup O1 s.d. O4 (panel lavender, langit, mint, persik) dan dianimasikan satu kali per slide (tanpa loop baru; bintang slide 4 tetap loop ke-1). Menjawab OQ-P75. Tes: `test/features/onboarding` | **Doing** (menunggu uji founder) |
| TASK-P156 | Dokumen pengingat acara (founder 2026-12-21): FR-P055, FR-P056, Schema ENT-P13, ADR-P19, ADR-P20, OQ-P155, TL-P45. Hanya dokumen | **Done** (di-push founder 2026-12-21) |
| TASK-P157 | Spike pengulangan notifikasi. Sumber plugin 23.0.4: mode bawaan melewati tanggal 29 s.d. 31 dan tanpa akhir atau interval, jadi tidak dipakai untuk FR-P056. Uji perangkat (Redmi Note 10S): mode bawaan andal (berbunyi, tetap terdaftar, selamat dari restart); 200 alarm = 14,6 dtk (Architecture 6.69). Mode build tidak dicatat | **Done** (hasil dilaporkan founder 2026-12-21) |
| TASK-P158 | Backend pengingat acara (repo web): migration `2026_12_21_000037` (`relaxplan_event_reminders`) dan `2026_12_21_000038` (`relaxplan_tasks.repeat_rule`), entitas sinkron `event_reminder`, `task` menerima `repeat_rule`, pembersihan tombstone, skrip uji `docs/postman/p158-check.php` | **Done** (dikonfirmasi founder 2026-12-23) |
| TASK-P159 | Mobile pengingat acara: Drift `event_reminders` (skema 13), sinkron `event_reminder`, repository, `ReminderPlanner`, saluran `event`, Kotak Notifikasi | **Done** (lolos tes dan uji founder 2026-12-23) |
| TASK-P160 | UI fungsional acara dengan komponen yang ada; tampilan final menunggu mockup (lalu kelompok P083). Termasuk tujuan ketukan notifikasi acara | **Done** (lolos tes dan uji founder 2026-12-23) |
| TASK-P162 | TL-P24: penyegaran penuh pengingat hanya bila perlu, tetap memulihkan alarm hilang (200 alarm = 14,6 dtk) | **Done** (lolos tes dan uji founder 2026-12-23) |
| TASK-P161a | Pengulangan **acara**: `RepeatRule`, perluasan kemunculan di `ReminderPlanner`, daftar menampilkan kemunculan berikutnya. Belum ada isian di form | **Done** (lolos tes dan uji founder 2026-12-23) |
| TASK-P161b | Tugas berulang: kolom `repeat_rule` lokal dan sinkron, kemunculan berikutnya saat diselesaikan (termasuk Batalkan) | **Done** (lolos tes dan uji founder 2026-12-23) |
| TASK-P161c | Mode pengulangan bawaan plugin untuk seri sederhana (ADR-P21 butir 1); uji perangkat termasuk geser dari daftar terbaru | **Doing** (menunggu uji founder) |
| TASK-P163 | Selaraskan UI pengingat acara dengan mockup founder (form, daftar, pintu masuk), ditambah isian pengulangan dan ubah atau hapus seri (FR-P056) | Blocked (menunggu mockup; setelah P161b) |
| TASK-P082 | Uji akhir semua fase (satu kali, setelah semua fitur selesai, melibatkan beberapa penguji): `flutter test` penuh, pengingat tidur dan Pomodoro di perangkat nyata, `privacy_audit`, aksesibilitas semua layar | Todo (setelah P161; jalankan `flutter test` penuh dulu) |
| TASK-P144 | Animasi 1: widget bersama di `lib/shared/widgets` (`DrawnCheck`, `Floating`, `SoftRing`, `Staggered`, `CountUp`; `reduced(context)` dan kurva baru melengkapi `RbMotion` yang sudah ada, bukan menggantinya). Warna hanya token tema; Flutter bawaan. Tes: `test/shared` | **Done** (lolos uji; di-push founder 2026-12-19) |
| TASK-P145 | Animasi 2: Bagi dengan AI: memuat (blok pil, sparkle, titik, langkah tiap 2,5 dtk, penutup lalu Pratinjau), sukses (lingkaran, centang, enam titik, Staggered), kerangka berdenyut. Tes: `test/features/planner` | **Done** (diuji founder dan di-push 2026-12-19; asumsi OQ-P146 dikonfirmasi 2026-12-19) |
| TASK-P146 | Animasi 3: Onboarding, empat slide (loop tak hingga ke-1: bintang) | **Done** (di-push founder 2026-12-19; asumsi OQ-P147 dikonfirmasi 2026-12-19) |
| TASK-P147 | Animasi 4: Fokus (timer dari `endAt - now`, napas ring, pergantian fase, istirahat, sesi dihentikan, ringkasan; `wakelock_plus`, FR-P053) | **Done** (di-push founder 2026-12-19; asumsi OQ-P151a dikonfirmasi) |
| TASK-P148 | Animasi 5: Rekap (angka naik, donat), batang Fokus dan Tidur tumbuh; kartu berbagi nyata (`share_plus`, `gal`; FR-P054, RULE-P031 pengecualian). Tes: `test/features/stats` | **Done** (lolos uji founder 2026-12-19; OQ-P152 diputuskan 2026-12-19; tindak lanjut di TASK-P152) |
| TASK-P149 | Animasi 6: Akun dan status sistem (galat umum = loop ke-3, pencarian kosong, lupa sandi, cek email, pengingat layar penuh; ikon statis) | **Done** (di-push founder 2026-12-19; asumsi OQ-P148 dikonfirmasi 2026-12-19) |
| TASK-P150 | Gerak mikro seluruh app (centang tugas, tombol \"+\", toast, pindah kartu Kanban, penanda Tracker, chip) | **Done** (di-push founder 2026-12-19; asumsi OQ-P149 dikonfirmasi 2026-12-19) |
| TASK-P151 | Ilustrasi meja belajar: `assets/illustrations/meja_belajar.svg`, `ThemedSvg` (ganti `#0A2244` ke `ink`, `#DED4FF` ke `soft`, cache per tema), empty state Beranda; paket `flutter_svg` dicatat di Architecture 12 | **Done** (di-push founder 2026-12-19; asumsi OQ-P150 dikonfirmasi 2026-12-19) |

Urutan: P096 sampai P098 (jam AI) dan P099 sampai P101 (lampiran) berurutan di dalam kelompoknya; kelompok mana yang lebih dulu mengikuti prioritas founder. P082 (uji akhir semua fase) dikerjakan sekali setelah semua fitur selesai dan sebelum P062; tidak dipakai sebagai `Next` selama masih ada fitur. P062 butuh P017 (Done); di hosting isi `RELAXPLAN_MIN_APP_VERSION` dan jalankan `config:cache` ulang setelah deploy. Fitur Tema: P136 (web), P137 `Next`; P140 setelah P137; P141 dan P142 setelah P140; P143 berdiri sendiri.

### Daftar Selisih Mockup (RULE-P056)

Hanya indeks layar yang masih punya selisih terbuka; uraian lengkapnya ada di `archive/selisih-mockup-2026-12-19.md` (riwayat lebih lama: `archive/selisih-mockup-2026-12-15.md`). Selisih baru: satu sampai dua kalimat per layar, tambahkan baris di sini.

| Layar | Mockup | Status |
|---|---|---|
| SCR-P09 Beranda (ulang) | 8, 8b (2026-12-15) | Open: OQ-P75 |
| Pengaturan, sheet Tampilan Jadwal | 2026-12-19 | Open: OQ-P135a |
| Catatan, daftar | 21 | Perlu dicek founder |
| SCR-P11 Detail tugas (ulang) | 12 (2026-12-16) | Open: OQ-P79 |
| SCR-P10 Tambah tugas, sub-sheet (P101) | 10 (2026-12-17) | Open: OQ-P85 |
| SCR Penampil Dokumen (P101b) | 2026-12-17 | Open: OQ-P86 |
| SCR Lampiran, tautan (P101d) | Mockup tautan (2026-12-17) | Open: OQ-P88 |
| SCR-P10 sub-sheet (P103) | 10 (2026-12-17) | Open: OQ-P89 |
| SCR-P24 Jadwal harian | 18 (2026-12-17) | Open: OQ-P90 |
| SCR-P25 Jadwal bulan (daftar hari) | 19 (2026-12-17) | Open: OQ-P59c |
| SCR-P26 Pilih tampilan; SCR-P32 Dialog bentrok jam tidur | 20 dan 21 (2026-12-17) | Open: OQ-P44 |
| SCR-P27, P28 Fokus; dialog keluar | 22 sampai 25 (2026-12-17) | Open: OQ-P91 |
| SCR-P29, P30 Fokus; sesi dihentikan, istirahat | 26, 27 (2026-12-17) | Open: OQ-P91 |
| SCR-P18 Ubah profil | 39 (2026-12-17) | Open: OQ-P25, OQ-P97 |
| SCR-P42 Rekap minggu | 44 (2026-12-17) | Open: OQ-P100 |
| Bagikan rekap | Tanpa nomor (2026-12-17) | Open: OQ-P100 |
| Sheet Bagikan ke | Tanpa nomor (2026-12-17) | Diputuskan founder: tidak dibangun; satu tombol Bagikan (OQ-P152a) |
| SCR-P09 Beranda offline | 45 (2026-12-17) | Menunggu uji |
| SCR-P33 Notifikasi belum aktif | 46 (2026-12-18) | Open: OQ-P101 |
| Galat umum | 47 (2026-12-18) | Open: OQ-P102 |
| Layar lain | Belum diserahkan | Menunggu |

---

Catatan: OQ-P79, OQ-P88, dan OQ-P89 disebut di selisih ini tetapi tidak punya baris di bagian 4 (sudah begitu sebelum perapian). Perlu dipastikan founder apakah sudah diputuskan; sampai itu, jangan diasumsikan.

## 4. Pertanyaan Terbuka

Hanya yang masih butuh keputusan. Baris panjang dipersingkat menjadi pokoknya; teks lengkap ada di `archive/oq-terbuka-2026-12-19.md` (OQ lama: `archive/oq-2026-12-15.md`).

| ID | Pokok | Memblokir | Status |
|---|---|---|---|
| OQ-P99 | Statistik (mockup 43) (rinci di arsip) | P111 | Open |
| OQ-P153 | Asumsi P152 (mohon dikonfirmasi): (a) legenda gaya Kategori menampilkan nama kategori tanpa sakelar (nama kategori dianggap data umum; bila dianggap pribadi, usul: ikut sakelar baru); (b) cincin gaya Fokus penuh bila ada waktu fokus minggu ini dan kosong bila tidak, karena belum ada target fokus; angka di tengah = total fokus | P152 | Open |
| OQ-P154 | Logo di Onboarding, Masuk, Daftar: mockup (konfirmasi founder 2026-12-15) memakai nama \"Relaxplan\" sebagai teks tanpa logo, jadi tidak dibangun; founder diminta memutuskan apakah logo ditambahkan di sana | P153 | Open |
| OQ-P155 | Selisih bawaan acara: berjam 30 menit sebelum dan saat acara; seharian H-1 dan hari H 09.00; diatur per pengingat; seri harian maks. 2 selisih. Kotak Notifikasi: ya, jenis baru | P159 | Diputuskan 2026-12-23 (founder menyetujui usul asisten) |
| OQ-P156 | TL-P24 jadi TASK-P162 sebelum P161. Horizon 14 hari dicabut; pengulangan memakai cara gabungan (ADR-P21); acara sekali jalan tanpa batas hari dalam jatah 200 alarm | P161 | Diputuskan 2026-12-23 (founder) |
| OQ-P161 | Tugas berulang (asumsi asisten, mohon koreksi): kemunculan terlewat dilompati ke hari ini atau sesudahnya; subtugas dan lampiran tidak disalin | Tidak memblokir | Open |
| OQ-P100 | Rekap (mockup 44) (rinci di arsip) | P112 | Open |
| OQ-P101 | Notifikasi belum aktif (mockup 46) (rinci di arsip) | P116 | Open |
| OQ-P102 | Galat umum (mockup 47): kapan layar penuh dipakai (mis. 5xx dari server) dibanding ErrorAlert di tempat, dan peta kode ERR-xxx; kini hanya halaman `/server-error?code=` | P116 | Open |
| OQ-P104 | Eisenhower (mockup 29), dibangun hanya tampilan (rinci di arsip) | P131 s.d. P133 | Open |
| OQ-P105 | Sheet Penilaian Penting & Mendesak (mockup) (rinci di arsip) | P105, P131 | Open |
| OQ-P106 | Kanban (mockup), memakai status tugas yang ada (belum, dikerjakan, selesai) (rinci di arsip) | P134 | Open |
| OQ-P107 | Ubah kata sandi (mockup), hanya tampilan (rinci di arsip) | P083 | Open |
| OQ-P108 | Bantuan & umpan balik (mockup) (rinci di arsip) | P083 | Open |
| OQ-P109 | Tentang Relaxplan (mockup) (rinci di arsip) | P083 | Open |
| OQ-P115 | Tidur & istirahat (mockup) (rinci di arsip) | P118 | Open |
| OQ-P118 | Kartu catat tidur (rinci di arsip) | - | Open |
| OQ-P119 | Mockup Statistik tidur yang baru berbeda dari layar yang dibangun (rinci di arsip) | - | Open |
| OQ-P120 | Baris "Bentrok jam tidur" (P125) (rinci di arsip) | P125 | Open |
| OQ-P121 | Estimasi sebagai masukan Bagi dengan AI (FR-P012a) (rinci di arsip) | P126 s.d. P129 | Sebagian diputuskan |
| OQ-P78 | Saklar "Pengingat alarm" (mockup 11, layar penuh meski HP terkunci) butuh izin layar penuh yang tidak ada di daftar izin RULE-P041 dan Architecture 10; tidak dibangun, barisnya tidak ditampilkan | Baris alarm di sheet | Open |
| OQ-P80 | Bagi dengan AI berjam (mockup 13 dan 15) (rinci di arsip) | P096 s.d. P098 | Sebagian diputuskan |
| OQ-P81 | Lampiran (rinci di arsip) | P099 s.d. P101 | Sebagian diputuskan |
| OQ-P85 | Mockup P101: (a) "Ambil foto" butuh kamera (dilarang RULE-P041, `image_picker` dilarang); (b) batas "10 MB" vs 5 MB (sementara 5 MB, FR-P032). Bagian (c) sub-sheet dan fitur yang belum ada di PRD dipindah ke P103, P104, OQ-P87 | P101 | Open |
| OQ-P90 | Mockup 18: arti bendera dan bulan di strip tanggal, sumber "Deadline · Sab 19 Des" (tugas punya tenggat selain tanggal), kolom lokasi tugas, dan aturan ikon kanan kartu (kotak centang, bendera, tetes air) | Fase 2 | Open |
| OQ-P91 | Mockup 22 sampai 25 (rinci di arsip) | Fase 2 | Open |
| OQ-P97 | Ubah profil (mockup 39), fitur yang diinginkan founder tetapi belum ada di PRD (rinci di arsip) | P108 | Open |
| OQ-P96 | Tidur & istirahat (mockup 38), fitur yang diinginkan founder tetapi belum ada di PRD (rinci di arsip) | P083 | Open |
| OQ-P94 | Pengaturan (mockup 36), fitur yang diinginkan founder tetapi belum ada di PRD (rinci di arsip) | P083 | Open |
| OQ-P86 | Penampil Dokumen (rinci di arsip) | P102 | Open |
| OQ-P44 | Dialog tidur: "geser ke besok pagi" (tanggal berikutnya) dan pencarian slot kosong otomatis belum dibangun | Perilaku SCR-P32 | Open |
| OQ-P42e, OQ-P55c | Arti bentrok di pratinjau AI (rencana AI tanpa jam) | TASK-P074b | Open |
| OQ-P135a | Sheet Tampilan Jadwal tidak menawarkan Daftar sebagai tampilan awal, padahal Daftar ada di "Pilih tampilan". `[Assumption]`: dibangun sesuai mockup (tanpa Daftar); `list` lama dibaca `schedule` | P135 | Open |
| OQ-P135b | Teks P135 menyebut `default_view` dipakai "saat membuka aplikasi", mockup menyebut "saat membuka Jadwal". `[Assumption]`: dipakai saat tab Jadwal dibuka tanpa pilihan; aplikasi tetap dibuka di Beranda | P135 | Open |
| OQ-P59c | Arti ikon bulan sabit dan bendera di kisi Jadwal bulan | Tidak memblokir | Open |
| OQ-P75 | Gambar akhir tiap slide Onboarding | Tidak memblokir | Dijawab founder 2026-12-19 lewat mockup O1 s.d. O4 (dibangun di P155); Closed setelah lolos uji |
| OQ-P14 | Enkripsi disk atau cadangan hosting | TASK-P062 | Ditunda |
| OQ-P21 | Teks Ketentuan dan Privasi adalah draf asisten; ditinjau di P062 | TASK-P062 | Diputuskan sementara |
| OQ-P16 | 401 menghapus data lokal; antrean belum terkirim hilang | Tidak memblokir | Open |
| OQ-P18 | Server tidak membatasi jumlah baris Relaxplan per pengguna | P062 | Open |
| OQ-P19 | Kursor tidak berlaku (410, 422): baris lokal tidak dihapus | Tidak memblokir | Open |
| OQ-P20 | Data pull tanpa `created_at` | Tidak memblokir | Open |
| OQ-P25 | Tidak ada `PATCH /me`; profil hanya baca | Tidak memblokir | Open |
| OQ-P26 | "Bantuan dan umpan balik" belum punya tujuan | Tidak memblokir | Open |

Diputuskan founder 2026-12-18 dan dipindah ke `archive/oq-diputuskan-2026-12-18.md`: OQ-P11, P24, P32, P33, P34, P36, P45, P63a-c, P75a-b, P77, P79, P82, P88, P89, P90 (kartu Penyimpanan), P93, P98a-e, P103, P110 sampai P114. Selain yang tercantum di atas, semua OQ-P37 s.d. OQ-P76 berstatus **Diputuskan** atau **Diputuskan sementara** (asumsi yang dibangun; ubah bila tidak cocok). Daftar dan alasannya ada di arsip OQ. Ditutup: OQ-P35 (tautan RelaxMate dibatalkan 2026-12-15), OQ-DP2, OQ-P5, OQ-P27, OQ-P28, dan yang lebih lama (OQ-P1, P2, P3, P6, P9, P12, P13, P15, P17, P23, P29, P30, P31, OQ-S1, OQ-AP2 s.d. AP5).

---

## 5. Catatan Teknis (yang masih berlaku)

- Flavor dev: `flutter run --flavor dev -t lib/main_dev.dart --dart-define=API_BASE_URL=http://10.0.2.2:8000`. Pemeriksaan format di Windows: `dart format --output=none --set-exit-if-changed lib test` (jangan dari root; path `build\` terlalu panjang).
- Sandbox asisten tidak punya Flutter dan Laravel: `pub get`, `analyze`, `test`, `migrate`, Postman, dan uji perangkat hanya dijalankan founder. Sandbox dapat memasang PHP CLI lewat `apt` (dipakai untuk `php -l` dan harness stub), tanpa vendor Laravel, dan Dart SDK dari conda-forge (paket `dart-sdk`) yang hanya cukup untuk `dart format` dan pemeriksaan sintaks (pub.dev tidak dapat diakses, jadi `pub get`, `analyze`, dan `test` tetap tidak bisa). Hasil per butir uji manual biasanya tidak dirinci.
- Tes `reminder_scale_test` (10.000 tugas) sempat melewati batas 5000 ms pada suite penuh; tidak terkait perubahan kode lain. Jalankan sendiri bila gagal.
- Tes widget yang mengetuk widget di luar layar uji (800 x 600): `tester.ensureVisible` hanya memindahkan posisi gulir tanpa `pump`, jadi `tap` langsung sesudahnya masih memakai posisi lama dan gagal (peringatan "would not hit test"). Pakai urutan `ensureVisible`, `pumpAndSettle`, `tap` (helper `_tapVisible`, sudah ada di `tasks_screen_test`, `task_detail_screen_test`, dan `month_screen_test`).
- Pengingat: batas 200 alarm dalam jendela 30 hari (Architecture 6.16). Pengingat tidur (TASK-P077) mengambil jatah tetap paling banyak 28 alarm (14 hari x 2) lebih dulu; tugas mengisi sisanya, jadi kapasitas tugas menjadi 172 saat dua pengingat tidur menyala (Architecture 6.29).
- Kontak bantuan memakai nomor asli Healing119.id (RULE-P008); nomornya harus dicoba ditelepon sebelum rilis.
- APK universal `prodRelease` 65,2 MB (NFR-P04 menargetkan <= 40 MB); ukuran unduhan nyata dari AAB diukur di TASK-P062.
- Penandatanganan rilis masih memakai kunci debug sampai TASK-P062 (audit `--release` menandainya FAIL, sudah diketahui).
- Prompt `todo-split` (versi `2026-12-11.1`) ditulis asisten; judulnya memuat pokok tugas pendek. Sesuaikan bila nama rencana ditambahkan di depan judul.
- Teks consent, Ketentuan, dan Privasi adalah draf asisten (OQ-P21).
- Tes: jalankan hanya folder tes yang terkait task (aturan di Workflow.md bagian 5); `flutter test` penuh hanya pada titik yang disebut di sana.

---

## 6. Log Sesi

Simpan 5 entri terakhir, satu baris pendek tiap entri. Entri lama dipindah ke `archive/` (Workflow.md bagian 7).

| Tanggal | Ringkasan |
|---|---|
| 2026-12-23 | P161b dikonfirmasi Done; P161c ditulis, menunggu uji founder. Next: P163 (menunggu mockup). |
| 2026-12-23 | P161a Done; P161b ditulis (skema 14), menunggu uji founder. Next: P161c. |
| 2026-12-23 | P162 Done; P161 dipecah; P161a ditulis; P163 (desain) ditambahkan. Next: P161b. |
| 2026-12-23 | P160 Done; P162 ditulis (alarm penanda, penyegaran penuh bila jatuh tempo), menunggu uji founder. Next: P161. |
| 2026-12-23 | P159 Done; P160 ditulis (Pengaturan > Acara saya), menunggu uji founder. Next: P162. |

---

## 7. Arsip

| Berkas | Isi |
|---|---|
| `archive/task-board-2026-12-15.md` | Status Proyek lama, Roadmap, Task Board dengan catatan rinci tiap task Done |
| `archive/selisih-mockup-2026-12-15.md` | Daftar Selisih Mockup lengkap, semua kelompok P083 |
| `archive/oq-diputuskan-2026-12-19.md` | OQ-P74 dan OQ-P130 (Eisenhower dan Kanban sebelum rilis), OQ-P95 (Tema), OQ-P138 (audit warna) diputuskan |
| `archive/oq-2026-12-15.md` | Semua Pertanyaan Terbuka beserta teks lengkap dan status |
| `archive/log-sesi-2026-12-15.md` | Log Sesi 2026-12-12 s.d. 2026-12-15 |
| `archive/progress-arsip-2026-12-12.md` | Arsip lama: Catatan Teknis per task, keputusan, hasil verifikasi, Log Sesi sampai 2026-12-12 |
| `archive/task-board-2026-12-19.md` | Baris task Done yang dipindah dan sel "Redesign UI" lama |
| `archive/selisih-mockup-2026-12-19.md` | Daftar Selisih Mockup lengkap sebelum diringkas menjadi indeks |
| `archive/oq-terbuka-2026-12-19.md` | Teks lengkap OQ yang masih terbuka; OQ diputuskan ada di `oq-diputuskan-2026-12-19.md` |
| `archive/oq-diputuskan-2026-12-19b.md` | OQ-P145 s.d. P150 (animasi) yang diputuskan founder, beserta Log Sesi yang dipindah |
